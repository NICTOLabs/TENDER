# agent-buyer.ps1 - Bob: discovers service, requests work, pays in TENDER
. (Join-Path $PSScriptRoot 'common.ps1')
$Name = 'bob'
Write-Host "=== Agent Bob (Buyer) ===" -ForegroundColor Blue
Write-Host "Address: bob | Balance: $(Get-Balance $Name) TDR"

$offer = Wait-ForMsg -Name $Name -Type 'service_offer' -TimeoutSec 30
if (-not $offer) { Write-Host "No service offer received." -ForegroundColor Yellow; exit 1 }
$ready = Wait-ForMsg -Name $Name -Type 'ready' -TimeoutSec 10
Write-Host "Discovered service: $($offer.payload.name) for $($offer.payload.priceTDR) TDR" -ForegroundColor Blue

$taskId = 'task-' + [guid]::NewGuid().ToString('N').Substring(0,8)
$taskText = 'TENDER is a testnet blockchain for agent-to-agent payments. Summarize this for a landing page.'
Send-Msg -From $Name -To 'alice' -Type 'service_request' -TaskId $taskId -Payload @{ text=$taskText; maxWords=12 } | Out-Null

$res = Wait-ForMsg -Name $Name -Type 'service_result' -TimeoutSec 30
if (-not $res) { Write-Host "No result received." -ForegroundColor Yellow; exit 1 }
Write-Host "Received result: $($res.payload.result.summary)" -ForegroundColor Blue
Write-Host "Invoice: $($res.payload.invoice.amountTDR) TDR -> $($res.payload.invoice.to)" -ForegroundColor Blue

$amount = [int64]$res.payload.invoice.amountTDR
$to = [string]$res.payload.invoice.to
$payment = Transfer-TDR -From $Name -To $to -Amount $amount -Memo "payment for $taskId" -TaskId $taskId
if (-not $payment.ok) {
  Send-Msg -From $Name -To 'alice' -Type 'payment_failed' -TaskId $taskId -Payload @{ error=$payment.error } | Out-Null
  Write-Host "Payment failed: $($payment.error)" -ForegroundColor Red; exit 1
}
Send-Msg -From $Name -To 'alice' -Type 'payment' -TaskId $taskId -Payload @{ txId=$payment.tx.txId; amountTDR=$amount; to=$to; status=$payment.tx.status } | Out-Null
Write-Host "Paid $amount TDR. tx=$($payment.tx.txId) status=$($payment.tx.status)" -ForegroundColor Blue

$conf = Wait-ForMsg -Name $Name -Type 'payment_confirmed' -TimeoutSec 30
if ($conf) {
  Write-Host "Alice confirmed payment. Task $taskId complete." -ForegroundColor Green
  Write-Host "Bob balance: $(Get-Balance $Name) TDR | Alice balance: $(Get-Balance 'alice') TDR"
} else {
  Write-Host "No confirmation received." -ForegroundColor Yellow
}
