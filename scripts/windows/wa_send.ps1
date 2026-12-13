param(
    [Parameter(Mandatory = $true)][string]$Number,
    [Parameter(Mandatory = $true)][string]$File,
    [switch]$Yes
)
$ErrorActionPreference = 'Stop'
if ($Number -notmatch '^\d{8,15}$') {
    Write-Host "Invalid number: $Number (international format, no + or spaces)" -ForegroundColor Red; exit 2
}
if (-not (Test-Path $File) -or (Get-Item $File).Length -eq 0) {
    Write-Host "Empty or missing file: $File" -ForegroundColor Red; exit 2
}
$KeyFile = Join-Path $env:USERPROFILE '.config\wa-bridge\api-key'
if ($env:WA_BRIDGE_KEY) { $Key = $env:WA_BRIDGE_KEY } else { $Key = (Get-Content -Raw $KeyFile).Trim() }
$Headers = @{ 'X-API-KEY' = $Key }

$State = $null
try { $State = Invoke-RestMethod -Uri 'http://127.0.0.1:8080/api/health' -Headers $Headers -TimeoutSec 5 } catch { }
if (-not $State -or -not $State.logged_in) {
    Write-Host 'Bridge unavailable or not logged in: run start-bridge.ps1' -ForegroundColor Red; exit 3
}

$Text = (Get-Content -Raw -Encoding UTF8 $File).Trim()
if (-not $Yes) {
    Write-Host "----- To +$Number -----"
    Write-Host $Text
    Write-Host '----------------------'
    $Answer = Read-Host 'Send? [y/N]'
    if ($Answer -notmatch '^[yY]$') { Write-Host 'Cancelled.'; exit 1 }
}

$Json = @{ recipient = $Number; message = $Text } | ConvertTo-Json -Compress
$Body = [Text.Encoding]::UTF8.GetBytes($Json)
try {
    $Res = Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:8080/api/send' -Headers $Headers `
        -ContentType 'application/json; charset=utf-8' -Body $Body -TimeoutSec 60
    $Res | ConvertTo-Json -Compress
} catch {
    if ($_.Exception.Response) {
        Write-Host "Send failed: $($_.Exception.Message) $($_.ErrorDetails.Message)" -ForegroundColor Red; exit 4
    }
    Write-Host "Outcome unknown, check WhatsApp before resending: $($_.Exception.Message)" -ForegroundColor Yellow; exit 5
}
