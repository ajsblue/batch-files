
<#
.SYNOPSIS
List only the commits that will be included in the NEXT Azure DevOps pipeline run
for a branch. It compares the last successful build's commit with the current branch tip,
restricted to the first-parent path. Robust options:
- Auto-detect pipeline’s repo OR search the whole project for the branch
- Handles rebases via merge-base fallback

.PARAMETERS
-Organization   Azure DevOps organization
-Project        Azure DevOps project name
-Branch         Branch name without "refs/heads/" (e.g., "epics/new-backoffice")
-Provide either -PipelineId (int) OR -PipelineName (string)
-PAT            Personal Access Token (Build:Read + Code:Read)
-RepositoryId   (optional)  If omitted, auto-detects from pipeline
-RepositoryName (optional)  Alternative to RepositoryId
-AutoFindBranchAcrossProject (switch)  If branch not found in pipeline repo, search other repos

.EXAMPLE
.\Get-NextPipelineCommits.ps1 `
  -Organization "SigmaxSLE" `
  -Project "OpenbaarVervoerSuite" `
  -Branch "epics/new-backoffice" `
  -PipelineId 165 `
  -PAT "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx" `
  -AutoFindBranchAcrossProject
#>

param(
    [Parameter(Mandatory = $true)] [string] $Organization,
    [Parameter(Mandatory = $true)] [string] $Project,
    [Parameter(Mandatory = $true)] [string] $Branch,

    [Parameter(Mandatory = $false)] [int]    $PipelineId,
    [Parameter(Mandatory = $false)] [string] $PipelineName,

    [Parameter(Mandatory = $true)] [string] $PAT,

    [Parameter(Mandatory = $false)] [string] $RepositoryId,
    [Parameter(Mandatory = $false)] [string] $RepositoryName,

    [Parameter(Mandatory = $false)] [switch] $AutoFindBranchAcrossProject
)

# -----------------------
# Config / normalization
# -----------------------
$apiVersionBuild = "7.1-preview.7"
$apiVersionGit   = "7.1"
$branchRef = if ($Branch -like "refs/heads/*") { $Branch } else { "refs/heads/$Branch" }

# -----------------------
# Helpers
# -----------------------
function Invoke-AdoGet {
    param([string] $Uri)
    $headers = @{ Authorization = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$PAT")) }
    Invoke-RestMethod -Method GET -Uri $Uri -Headers $headers
}

function New-AdoUri {
    param([string] $Base, [hashtable] $Query)
    if (-not $Query -or $Query.Count -eq 0) { return $Base }
    $pairs = foreach ($k in $Query.Keys) { "$k=$([uri]::EscapeDataString([string]$Query[$k]))" }
    $Base + "?" + ($pairs -join "&")
}

function Test-BranchInRepo {
    param([string] $RepoId, [string] $Ref)
    $uri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/git/repositories/$RepoId/refs" -Query @{
        "filter"      = $Ref
        "api-version" = $apiVersionGit
    }
    $resp = Invoke-AdoGet -Uri $uri
    return ($resp.value -and $resp.value.Count -gt 0)
}

function Find-RepoWithBranch {
    param([string] $Ref)
    $repos = Invoke-AdoGet -Uri ("https://dev.azure.com/$Organization/$Project/_apis/git/repositories?api-version=$apiVersionGit")
    foreach ($r in $repos.value) {
        if (Test-BranchInRepo -RepoId $r.id -Ref $Ref) { return $r }
        # try contains as fallback
        $containsUri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/git/repositories/$($r.id)/refs" -Query @{
            "filterContains" = $Ref.Replace('refs/heads/','')
            "api-version"    = $apiVersionGit
        }
        $contains = Invoke-AdoGet -Uri $containsUri
        if ($contains.value -and ($contains.value | Where-Object { $_.name -eq $Ref })) { return $r }
    }
    return $null
}

function Get-CommitsBetween {
    param([string] $RepoId, [string] $FromCommit, [string] $CompareRef)
    $q = @{
        "searchCriteria.compareVersion.versionType" = "branch"
        "searchCriteria.compareVersion.version"     = $CompareRef
        "searchCriteria.itemVersion.versionType"    = "commit"
        "searchCriteria.itemVersion.version"        = $FromCommit
        "searchCriteria.historyMode"                = "firstParent"
        "searchCriteria.showOldestCommitsFirst"     = "true"
        "api-version"                               = $apiVersionGit
    }
    $uri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/git/repositories/$RepoId/commits" -Query $q
    (Invoke-AdoGet -Uri $uri).value
}

function Get-CommitsFirstRun {
    param([string] $RepoId, [string] $CompareRef)
    $q = @{
        "searchCriteria.itemVersion.versionType" = "branch"
        "searchCriteria.itemVersion.version"     = $CompareRef
        "searchCriteria.showOldestCommitsFirst"  = "true"
        '$top'                                   = '100'
        "api-version"                            = $apiVersionGit
    }
    $uri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/git/repositories/$RepoId/commits" -Query $q
    (Invoke-AdoGet -Uri $uri).value
}

function Get-MergeBase {
    param([string] $RepoId, [string] $BaseCommit, [string] $TargetRef)
    $q = @{
        "baseVersionType"   = "commit"
        "baseVersion"       = $BaseCommit
        "targetVersionType" = "branch"
        "targetVersion"     = $TargetRef
        "diffCommonCommit"  = "true"
        "api-version"       = $apiVersionGit
    }
    $uri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/git/repositories/$RepoId/diffs/commits" -Query $q
    Invoke-AdoGet -Uri $uri
}

function Test-CommitExists {
    param([string] $RepoId, [string] $CommitId)
    if (-not $CommitId) { return $false }
    $uri = "https://dev.azure.com/$Organization/$Project/_apis/git/repositories/$RepoId/commits/$CommitId?api-version=$apiVersionGit"
    try { void; return $true } catch { return $false }
}

# -----------------------
# Resolve pipeline
# -----------------------
if (-not $PipelineId -and -not $PipelineName) { throw "Provide either -PipelineId or -PipelineName." }
if (-not $PipelineId -and $PipelineName) {
    $defsUri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/build/definitions" -Query @{
        "name"        = $PipelineName
        "api-version" = $apiVersionBuild
    }
    $defs = Invoke-AdoGet -Uri $defsUri
    if (-not $defs.value -or $defs.value.Count -eq 0) { throw "Pipeline '$PipelineName' not found." }
    $PipelineId = $defs.value[0].id
    Write-Host "Resolved PipelineName '$PipelineName' -> PipelineId $PipelineId"
} else {
    Write-Host "Using PipelineId $PipelineId"
}

# -----------------------
# Resolve repository
# -----------------------
if (-not $RepositoryId -and -not $RepositoryName) {
    $def = Invoke-AdoGet -Uri "https://dev.azure.com/$Organization/$Project/_apis/build/definitions/$PipelineId?api-version=$apiVersionBuild"
    if ($def.repository -and $def.repository.id) {
        $RepositoryId = $def.repository.id
        Write-Host "Pipeline primary repo: $RepositoryId ($($def.repository.name))"
    } else {
        throw "Could not resolve repository from pipeline definition. Provide -RepositoryId or -RepositoryName."
    }
}
if (-not $RepositoryId -and $RepositoryName) {
    $repos = Invoke-AdoGet -Uri ("https://dev.azure.com/$Organization/$Project/_apis/git/repositories?api-version=$apiVersionGit")
    $repo = $repos.value | Where-Object { $_.name -eq $RepositoryName }
    if (-not $repo) { throw "Repository '$RepositoryName' not found." }
    $RepositoryId = $repo.id
}

# If branch not found in pipeline repo and user allows project-wide search, auto-switch repo
if (-not (Test-BranchInRepo -RepoId $RepositoryId -Ref $branchRef)) {
    if ($AutoFindBranchAcrossProject) {
        Write-Warning "Branch '$branchRef' not found in repo '$RepositoryId'. Searching all repos in project..."
        $foundRepo = Find-RepoWithBranch -Ref $branchRef
        if ($foundRepo) {
            $RepositoryId = $foundRepo.id
            Write-Host "Using repo that contains the branch: $RepositoryId ($($foundRepo.name))"
        } else {
            throw "Branch '$branchRef' not found in any repository in project '$Project'."
        }
    } else {
        throw "Branch '$branchRef' not found in repository '$RepositoryId'. Use -AutoFindBranchAcrossProject to auto-locate."
    }
}

# -----------------------
# Last successful build for this branch
# -----------------------
$buildsUri = New-AdoUri -Base "https://dev.azure.com/$Organization/$Project/_apis/build/builds" -Query @{
    "definitions"  = $PipelineId
    "statusFilter" = "completed"
    "resultFilter" = "succeeded"
    "branchName"   = $branchRef
    '$top'         = '1'
    "queryOrder"   = "queueTimeDescending"
    "api-version"  = $apiVersionBuild
}
$lastSucceededBuild = Invoke-AdoGet -Uri $buildsUri

$lastRunSha = $null
$buildRepoId = $null
if ($lastSucceededBuild.value -and $lastSucceededBuild.value.Count -gt 0) {
    $lastRun = $lastSucceededBuild.value[0]
    $lastRunSha  = $lastRun.sourceVersion
    $buildRepoId = $lastRun.repository.id
    Write-Host "Last successful build: #$($lastRun.id) at $($lastRun.finishTime) (commit $lastRunSha)"
    # If the build repo differs, switch to it (avoids TF401175)
    if ($buildRepoId -and $buildRepoId -ne $RepositoryId) {
        Write-Warning "Switching repository context to build’s repo: $buildRepoId"
        $RepositoryId = $buildRepoId
    }
} else {
    Write-Warning "No successful builds found on '$branchRef'. First-run scenario."
}

# -----------------------
# Choose base commit (last run or merge-base)
# -----------------------
$baseCommitForCompare = $null
if ($lastRunSha) {
    if (Test-CommitExists -RepoId $RepositoryId -CommitId $lastRunSha) {
        $baseCommitForCompare = $lastRunSha
    } else {
        Write-Warning "Last build commit $lastRunSha not found in repo $RepositoryId. Computing merge-base…"
        $diffs = Get-MergeBase -RepoId $RepositoryId -BaseCommit $lastRunSha -TargetRef $branchRef
        if ($diffs.commonCommit) {
            $baseCommitForCompare = $diffs.commonCommit
            Write-Host "Using merge-base: $baseCommitForCompare"
        } else {
            Write-Warning "No common commit found. Treating as first run."
        }
    }
}

# -----------------------
# Query commits for NEXT run
# -----------------------
if (-not $baseCommitForCompare) {
    $commits = Get-CommitsFirstRun -RepoId $RepositoryId -CompareRef $branchRef
} else {
    $commits = Get-CommitsBetween -RepoId $RepositoryId -FromCommit $baseCommitForCompare -CompareRef $branchRef
    $commits = $commits | Where-Object { $_.commitId -ne $baseCommitForCompare }
}

if (-not $commits -or $commits.Count -eq 0) {
    Write-Host "No new commits to build on '$Branch'."
    return
}

# -----------------------
# Output
# -----------------------
Write-Host ""
Write-Host "Commits that will be included in the NEXT run of pipeline $PipelineId on '$Branch':"
$commits |
    Select-Object `
        @{n="CommitId"; e={$_.commitId}},
        @{n="Author";   e={$_.author.name}},
        @{n="Email";    e={$_.author.email}},
        @{n="Date";     e={[datetime]$_.author.date}},
        @{n="Message";  e={$_.comment}} |
    Format-Table -AutoSize


# $commits |
    # Select-Object commitId,
                  # @{n="authorName";  e={$_.author.name}},
                  # @{n="authorEmail"; e={$_.author.email}},
                  # @{n="authorDate";  e={[datetime]$_.author.date}},


# Return objects for automation
$commits |
    Select-Object commitId,
                  @{n="authorName";  e={$_.author.name}},
                  @{n="authorEmail"; e={$_.author.email}},
                  @{n="authorDate";  e={[datetime]$_.author.date}},
                  @{n="message";     e={$_.comment}}
