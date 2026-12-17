# common.ps1 - shared TENDER ledger + message bus for demo agents
$ErrorActionPreference = 'Stop'
$BaseUrl = if ($env:TENDER_BASE_URL) { $env:TENDER_BASE_URL.TrimEnd('/') } else { 'https://tender-node.onrender.com' }
$ApiKey  = if ($env:TENDER_API_KEY) { $env:TENDER_API_KEY } else { '' }
$Root    = Split-Path -Parent $PSScriptRoot
if (-not $Root) { $Root = (Get-Location).Path }
$BusDir   = Join-Path $PSScriptRoot 'bus'
$InboxDir = Join-Path $BusDir 'inbox'
$StateDir = Join-Path $PSScriptRoot 'state'
foreach ($d in @($BusDir, $InboxDir, $StateDir)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

function Write-JsonFile($Path, $Obj) {
  $Obj | ConvertTo-Json -Depth 10 | Set-Content -Path $Path -Encoding UTF8
}
function Read-JsonFile($Path, $Default) {
  if (Test-Path $Path) { try { return Get-Content $Path -Raw | ConvertFrom-Json } catch { return $Default } } 
  return $Default
}

function Get-Ledger {
  $p = Join-Path $StateDir 'ledger.json'
  $l = Read-JsonFile $p $null
  if (-not $l) { $l = @{ balances = @{ bob = 100; alice = 10; treasury = 1000000 }; txs = @() } ; Write-JsonFile $p $l }
  # normalize
  if (-not $l.balances) { $l | Add-Member -NotePropertyName balances -NotePropertyValue @{} -Force }
  return $l
}
function Save-Ledger($l) { Write-JsonFile (Join-Path $StateDir 'ledger.json') $l }

function Get-Balance($Name) {
  $l = Get-Ledger
  $b = $l.balances.$Name
  if ($null -eq $b) { return 0 }
  return [int64]$b
}

function Invoke-TenderApi($Method, $Path, $Body=$null) {
  $headers = @{'Content-Type'='application/json'}
  if ($ApiKey) { $headers['Authorization'] = "Bearer $ApiKey"; $headers['X-API-Key'] = $ApiKey }
  try {
    $params = @{ Method=$Method; Uri=($BaseUrl + $Path); Headers=$headers; TimeoutSec=15 }
    if ($null -ne $Body) { $params['Body'] = ($Body | ConvertTo-Json -Depth 10); $params['ContentType']='application/json' }
    return @{ ok=$true; data=(Invoke-RestMethod @params) }
  } catch {
    $msg = $_.Exception.Message
    $detail = ''
    try { if ($_.ErrorDetails.Message) { $detail = $_.ErrorDetails.Message } } catch {}
    return @{ ok=$false; error=$msg; detail=$detail }
  }
}

function Transfer-TDR($From, $To, $Amount, $Memo, $TaskId) {
  $l = Get-Ledger
  $fromBal = [int64]($l.balances.$From)
  if ($null -eq $l.balances.$From) { $fromBal = 0 }
  if ($fromBal -lt $Amount) { return @{ ok=$false; error="insufficient TENDER balance" } }
  $l.balances.$From = $fromBal - $Amount
  $toBal = 0; if ($null -ne $l.balances.$To) { $toBal = [int64]$l.balances.$To }
  $l.balances.$To = $toBal + $Amount
  $tx = [ordered]@{
    txId = "tdr-tx-" + [guid]::NewGuid().ToString('N').Substring(0,12)
    from=$From; to=$To; amountTDR=$Amount; memo=$Memo; taskId=$TaskId
    timestamp=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    chainId='tdr-mainnet-1'; status='settled-local-demo'
  }
  # Attempt real on-chain submission when API key is available
  $chain = Invoke-TenderApi 'POST' '/api/transactions' @{
    type='Transfer'; from=$From; to=$To; amount=[int64]$Amount; fee=1; nonce=[int64]([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())
    timestamp=[int64]([DateTimeOffset]::UtcNow.ToUnixTimeSeconds()); public_key=''; signature=''; chain_id='tdr-mainnet-1'; payload=$Memo
  }
  if ($chain.ok) { $tx.status='submitted-onchain'; $tx.chainResponse=$chain.data } 
  else { $tx.chainAttempt=$chain }
  $txs = @($l.txs); $txs += $tx; $l.txs = $txs
  Save-Ledger $l
  return @{ ok=$true; tx=$tx }
}

function Send-Msg($From, $To, $Type, $Payload, $TaskId='') {
  $msg = [ordered]@{
    id = "msg-" + [guid]::NewGuid().ToString('N').Substring(0,10)
    ts = (Get-Date).ToUniversalTime().ToString('o')
    from=$From; to=$To; type=$Type; taskId=$TaskId; payload=$Payload
  }
  $inbox = Join-Path $InboxDir ("$To.jsonl")
  ($msg | ConvertTo-Json -Depth 10 -Compress) | Add-Content -Path $inbox -Encoding UTF8
  ($msg | ConvertTo-Json -Depth 10 -Compress) | Add-Content -Path (Join-Path $BusDir 'channel.jsonl') -Encoding UTF8
  Write-Host "[BUS] $From -> $To : $Type ($TaskId)" -ForegroundColor Cyan
  return $msg
}

function Read-Inbox($Name) {
  $p = Join-Path $InboxDir ("$Name.jsonl")
  if (-not (Test-Path $p)) { return @() }
  $lines = Get-Content $p -ErrorAction SilentlyContinue
  if (-not $lines) { return @() }
  # consume inbox
  Remove-Item $p -Force -ErrorAction SilentlyContinue
  return @($lines | Where-Object { $_ -and $_.Trim() } | ForEach-Object { $_ | ConvertFrom-Json })
}

function Wait-ForMsg($Name, $Type, $TimeoutSec=30) {
  $deadline = (Get-Date).AddSeconds($TimeoutSec)
  while ((Get-Date) -lt $deadline) {
    $msgs = @(Read-Inbox $Name)
    foreach ($m in $msgs) {
      if ($m.type -eq $Type) { return $m }
      # put back non-matching
      ($m | ConvertTo-Json -Depth 10 -Compress) | Add-Content -Path (Join-Path $InboxDir ("$Name.jsonl")) -Encoding UTF8
    }
    Start-Sleep -Milliseconds 500
  }
  return $null
}
