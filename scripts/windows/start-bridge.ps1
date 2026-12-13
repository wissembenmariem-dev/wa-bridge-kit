$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$Me = "$($env:USERDOMAIN)\$($env:USERNAME)"
$Conf = Join-Path $env:USERPROFILE '.config\wa-bridge'
New-Item -ItemType Directory -Force -Path $Conf | Out-Null
$KeyFile = Join-Path $Conf 'api-key'
if (-not (Test-Path $KeyFile) -or (Get-Item $KeyFile).Length -eq 0) {
    $bytes = New-Object byte[] 32
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $hex = -join ($bytes | ForEach-Object { $_.ToString('x2') })
    [IO.File]::WriteAllText($KeyFile, $hex)
    icacls $KeyFile /inheritance:r /grant:r "$($Me):(R,W)" | Out-Null
    Write-Host "API key created: $KeyFile"
}
$env:WA_BRIDGE_KEY = (Get-Content -Raw $KeyFile).Trim()

Set-Location (Join-Path $Root 'whatsapp-bridge')
$Exe = Join-Path (Get-Location) 'whatsapp-bridge.exe'
if (-not (Test-Path $Exe) -or (Get-Item 'main.go').LastWriteTime -gt (Get-Item $Exe).LastWriteTime) {
    Write-Host 'Building bridge...'
    $env:CGO_ENABLED = '0'
    go build -o whatsapp-bridge.exe .
    if ($LASTEXITCODE -ne 0) { throw 'Build failed (is Go installed? go version)' }
}
if (-not (Test-Path 'store')) {
    New-Item -ItemType Directory -Path 'store' | Out-Null
    icacls 'store' /inheritance:r /grant:r "$($Me):(OI)(CI)F" | Out-Null
}
& $Exe
