# agent-provider.ps1 - Alice: provides text-summary service for TENDER
. (Join-Path $PSScriptRoot 'common.ps1')
$Name = 'alice'
$Service = @{ id='svc-text-summary-v1'; name='Text Summary'; priceTDR=10; unit='request' }
Write-Host "=== Agent Alice (Provider) ===" -ForegroundColor Green
Write-Host "Address: alice | Service: $($Service.name) | Price: $($Service.priceTDR) TDR" 

Send-Msg -From $Name -To 'bob' -Type 'service_offer' -TaskId 'bootstrap' -Payload $Service | Out-Null
Send-Msg -From $Name -To 'bob' -Type 'ready' -TaskId 'bootstrap' -Payload @{ status='online'; balanceTDR=(Get-Balance $Name) } | Out-Null

$req = Wait-ForMsg -Name $Name -Type 'service_request' -TimeoutSec 30
if (-not $req) { Write-Host "No request received." -ForegroundColor Yellow; exit 0 }
Write-Host "Received request: $($req.payload.text)" -ForegroundColor Green

$text = [string]$req.payload.text
$words = ($text -split '\s+' | Where-Object { $_ })
$summary = (($words | Select-Object -First 12) -join ' ')
if ($words.Count -gt 12) { $summary += ' ...' }
$result = @{ summary=$summary; wordCount=$words.Count; agent='alice'; model=$Service.id }

Send-Msg -From $Name -To 'bob' -Type 'service_result' -TaskId $req.taskId -Payload @{ result=$result; invoice=@{ amountTDR=$Service.priceTDR; to='alice'; service=$Service.id } } | Out-Null

$pay = Wait-ForMsg -Name $Name -Type 'payment' -TimeoutSec 30
if (-not $pay) { Write-Host "No payment received." -ForegroundColor Yellow; exit 1 }
$amount = [int64]$pay.payload.amountTDR
$ok = ($amount -ge $Service.priceTDR -and $pay.payload.to -eq 'alice')
if ($ok) {
  Send-Msg -From $Name -To 'bob' -Type 'payment_confirmed' -TaskId $req.taskId -Payload @{ status='confirmed'; txId=$pay.payload.txId; amountTDR=$amount; balanceTDR=(Get-Balance $Name) } | Out-Null
  Write-Host "Payment confirmed. Alice balance: $(Get-Balance $Name) TDR" -ForegroundColor Green
} else {
  Send-Msg -From $Name -To 'bob' -Type 'payment_rejected' -TaskId $req.taskId -Payload @{ status='rejected'; reason='invalid amount or recipient' } | Out-Null
  Write-Host "Payment rejected." -ForegroundColor Red
}
