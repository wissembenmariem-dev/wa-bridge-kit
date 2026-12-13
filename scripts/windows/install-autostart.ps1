$ErrorActionPreference = 'Stop'
$Start = Join-Path $PSScriptRoot 'start-bridge.ps1'
$Logs = Join-Path $env:USERPROFILE '.config\wa-bridge\logs'
New-Item -ItemType Directory -Force -Path $Logs | Out-Null
$Lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'WA Bridge.lnk'
$Shell = New-Object -ComObject WScript.Shell
$S = $Shell.CreateShortcut($Lnk)
$S.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$S.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"& '$Start' *> '$Logs\bridge.log'`""
$S.WorkingDirectory = $PSScriptRoot
$S.WindowStyle = 7
$S.Save()
Write-Host "Installed: $Lnk"
Write-Host "Log: $Logs\bridge.log"
Write-Host 'Uninstall: delete this shortcut.'
