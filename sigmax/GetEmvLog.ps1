# # get now

param (
    [Parameter(Mandatory = $true)]
    [ValidateSet("emv", "ovcl", "barcode")]
    [string]$LogType
)


$date = Get-Date -format "yyyyMMdd"

# directories
$localLogdir = "c:\temp\emv_logs"
$remoteLogdir = "/sdcard/EMV/Log/log" + $date + "/"

# create local logdir if not exists
if (-not (Test-Path -Path $localLogdir)) {
	New-Item -Path $localLogdir -ItemType Directory
}

# get files in remote folder
$filesInDir = adb shell ls $remoteLogdir


# regex to obtain timestamps from filenames
$regExTimestamps = "log(\d{14}).txt"

# all timestamps
$AllMatches = [regex]::Matches($filesInDir, $regExTimestamps)

# sorted timestamps
$SortedMatches = $AllMatches | Select-Object -ExpandProperty Value | Sort-Object -Descending

# most recent
$MostRecentFile = $SortedMatches[0]


$recentFileFullPath = $remoteLogdir + $MostRecentFile

Write-Output $recentFileFullPath

$adbFullPath = "C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe"

Start-Process -NoNewWindow -FilePath $adbFullPath -ArgumentList "pull " + $recentFileFullPath + " " + $localLogdir #>



# Get current date in yyyyMMdd format
$date = Get-Date -Format "yyyyMMdd"

# Define directories
$localLogdir = "C:\temp\emv_logs"
$remoteLogdir = "/sdcard/EMV/Log/log$date/"

Write-Output $remoteLogdir

Exit



# Ensure local directory exists
if (-not (Test-Path -Path $localLogdir)) {
    New-Item -Path $localLogdir -ItemType Directory | Out-Null
}

# Get list of files from remote directory
$adbPath = "C:\Program Files (x86)\Android\android-sdk\platform-tools\adb.exe"
$filesInDir = & $adbPath shell ls $remoteLogdir

# Extract timestamps using regex
$regExTimestamps = "log(\d{14})\.txt"
$AllMatches = [regex]::Matches($filesInDir, $regExTimestamps)

# Check if any matches were found
if ($AllMatches.Count -eq 0) {
    Write-Error "No log files found in $remoteLogdir"
    exit
}

# Sort matches by timestamp descending
$SortedMatches = $AllMatches | ForEach-Object { $_.Value } | Sort-Object -Descending

# Get most recent file
$MostRecentFile = $SortedMatches[0]
$recentFileFullPath = "$remoteLogdir$MostRecentFile"

Write-Output "Pulling file: $recentFileFullPath"

# Pull the file to local directory
& $adbPath pull $recentFileFullPath $localLogdir
