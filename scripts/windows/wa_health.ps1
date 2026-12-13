$ErrorActionPreference = 'Stop'
$KeyFile = Join-Path $env:USERPROFILE '.config\wa-bridge\api-key'
if ($env:WA_BRIDGE_KEY) { $Key = $env:WA_BRIDGE_KEY } else { $Key = (Get-Content -Raw $KeyFile).Trim() }
Invoke-RestMethod -Uri 'http://127.0.0.1:8080/api/health' -Headers @{ 'X-API-KEY' = $Key } -TimeoutSec 5
