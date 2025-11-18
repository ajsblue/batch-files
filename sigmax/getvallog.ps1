param (
    [Parameter(Mandatory = $true)]
    [ValidateSet("emv", "ovcl", "barcode", "ovp")]
    [string]$LogType
)

$date = Get-Date -Format "yyyyMMdd"

# Directories
$localLogdir = "c:\temp\${LogType}_logs"

$remoteLogdir = switch ($LogType) {
    'emv'     { "/sdcard/EMV/Log/log$date/" }
    'ovcl'    { "/sdcard/OVCL/Log/log$date/" }
    'barcode' { "/sdcard/Barcode/Log/log$date/" }
    'ovp' { "/sdcard/Android/data/nl.sigmax.pt.ovpocket/files/logs/" }
}

Write-Host "Processing log type: $LogType" -ForegroundColor Cyan

# Ensure local directory exists
if (-not (Test-Path -Path $localLogdir)) {
    New-Item -Path $localLogdir -ItemType Directory | Out-Null
    Write-Host "Created directory: $localLogdir"
}

# Find ADB
$adbPath = Get-Command adb -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $adbPath) {
    $adbPath = "C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe"
    if (-not (Test-Path $adbPath)) {
        Write-Error "ADB not found. Please install Android SDK Platform Tools."
        exit 1
    }
}

# Get list of files from remote directory
try {
    $filesInDir = & $adbPath shell ls $remoteLogdir 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to list files in $remoteLogdir. Is the device connected?"
        exit 1
    }
} catch {
    Write-Error "Error executing ADB command: $_"
    exit 1
}


# Extract timestamps using regex
$regExTimestamps = "log(\d{14})\.txt"
if($LogType = "ovp") {
    $regExTimestamps = "sigmax-(\d{8})\.log"
}

$AllMatches = [regex]::Matches($filesInDir, $regExTimestamps)

# Check if any matches were found
if ($AllMatches.Count -eq 0) {
    Write-Error "No log files found in $remoteLogdir"
    exit 1
}

Write-Output "Found $($AllMatches.Count) log file(s)"

# Sort matches by timestamp descending
$SortedMatches = @($AllMatches | ForEach-Object { $_.Value } | Sort-Object -Descending)

# Get most recent file
$MostRecentFile = $SortedMatches[0]
$recentFileFullPath = $remoteLogdir + $MostRecentFile


Write-Host "Pulling most recent file: $MostRecentFile" -ForegroundColor Yellow

#filename with timestamp when logtype = "ovp"
$changedFilename = ""
if($LogType = "ovp") {
    #Get current timestamp in yyyyMMddHHmmss format
    $timestamp = Get-Date -Format "yyyyMMddHHmmss"
    $changedFilename = "sigmax-" + $timestamp + ".log"
}

# Pull the file to local directory
& $adbPath pull $recentFileFullPath $localLogdir\$changedFilename

if ($LASTEXITCODE -eq 0) {
    Write-Host "Successfully pulled to: $localLogdir\$MostRecentFile" -ForegroundColor Green
} else {
    Write-Error "Failed to pull file from device"
    exit 1
}
