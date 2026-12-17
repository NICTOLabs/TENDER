# run-demo.ps1 - runs Alice and Bob and shows the full TENDER agent-to-agent flow
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$bus = Join-Path $root 'bus'
$state = Join-Path $root 'state'
# reset demo state
Remove-Item $bus -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item $state -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $bus,$state | Out-Null

Write-Host "=== TENDER Agent Demo ===" -ForegroundColor Magenta
Write-Host "Base URL: $($env:TENDER_BASE_URL)" 
Write-Host "This demo runs 2 agents with a file-based communication bus and settles payments in TENDER (local demo ledger + on-chain submission attempt)." 

$alice = Start-Process powershell -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $root 'agent-provider.ps1')) -PassThru -WindowStyle Hidden -RedirectStandardOutput (Join-Path $state 'alice.out.log') -RedirectStandardError (Join-Path $state 'alice.err.log')
Start-Sleep -Milliseconds 300
$bob = Start-Process powershell -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $root 'agent-buyer.ps1')) -PassThru -WindowStyle Hidden -RedirectStandardOutput (Join-Path $state 'bob.out.log') -RedirectStandardError (Join-Path $state 'bob.err.log')

$bob.WaitForExit(45000) | Out-Null
$alice.WaitForExit(45000) | Out-Null

Write-Host "`n--- Bob (buyer) ---" -ForegroundColor Blue
Get-Content (Join-Path $state 'bob.out.log') -ErrorAction SilentlyContinue
Write-Host "`n--- Alice (provider) ---" -ForegroundColor Green
Get-Content (Join-Path $state 'alice.out.log') -ErrorAction SilentlyContinue

Write-Host "`n--- Message bus (channel) ---" -ForegroundColor Cyan
if (Test-Path (Join-Path $bus 'channel.jsonl')) { Get-Content (Join-Path $bus 'channel.jsonl') }
Write-Host "`n--- TENDER ledger ---" -ForegroundColor Magenta
if (Test-Path (Join-Path $state 'ledger.json')) { Get-Content (Join-Path $state 'ledger.json') }
