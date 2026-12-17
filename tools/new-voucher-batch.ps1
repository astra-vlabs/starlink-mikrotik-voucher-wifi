<#
.SYNOPSIS
    Generate a batch of voucher codes for the MikroTik hotspot.

.DESCRIPTION
    Writes two files:
      *.rsc  -- import on the router to create the hotspot users
      *.csv  -- the printable/sellable list, and your record of what was issued

    The router remains the source of truth for what a voucher is worth. This script only
    proposes codes; nothing exists until the .rsc is imported.

.EXAMPLE
    .\new-voucher-batch.ps1 -Count 50 -Tier v-1hour
    .\new-voucher-batch.ps1 -Count 100 -Tier v-day -Prefix ASTRA
#>

[CmdletBinding()]
param(
    [int]$Count = 25,

    [ValidateSet('v-1hour', 'v-3hour', 'v-day', 'v-week')]
    [string]$Tier = 'v-1hour',

    # CHANGE once a brand exists. Appears at the front of every code.
    [ValidatePattern('^[A-Z]{2,8}$')]
    [string]$Prefix = 'WIFI',

    # Override the tier defaults if a promo needs it.
    [string]$Uptime,
    [string]$Data,

    [string]$OutDir = (Join-Path $PSScriptRoot '..\vouchers')
)

# Tier defaults mirror routeros/03-voucher-profiles.rsc. The blueprint's prices are
# illustrative, so no money appears here -- the CSV has a Price column to fill in.
$tierDefaults = @{
    'v-1hour' = @{ Uptime = '1h'; Data = '2G'  }
    'v-3hour' = @{ Uptime = '3h'; Data = '5G'  }
    'v-day'   = @{ Uptime = '1d'; Data = '10G' }
    'v-week'  = @{ Uptime = '7d'; Data = '30G' }
}

if (-not $Uptime) { $Uptime = $tierDefaults[$Tier].Uptime }
if (-not $Data)   { $Data   = $tierDefaults[$Tier].Data }

# No 0/O/1/I/L: those are what turn a mistyped code into a support conversation.
$alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'.ToCharArray()

function New-Chunk {
    param([int]$Length = 4)
    -join (1..$Length | ForEach-Object { $alphabet | Get-Random })
}

$codes = New-Object System.Collections.Generic.HashSet[string]
$guard = 0
while ($codes.Count -lt $Count) {
    $null = $codes.Add(('{0}-{1}-{2}' -f $Prefix, (New-Chunk), (New-Chunk)))
    $guard++
    if ($guard -gt ($Count * 50)) {
        throw "Could not generate $Count unique codes -- widen the code space or lower -Count."
    }
}

if (-not (Test-Path $OutDir)) { $null = New-Item -ItemType Directory -Path $OutDir -Force }
$OutDir = (Resolve-Path $OutDir).Path

$stamp    = Get-Date -Format 'yyyyMMdd-HHmmss'
$batchId  = "$Tier-$stamp"
$rscPath  = Join-Path $OutDir "vouchers-$batchId.rsc"
$csvPath  = Join-Path $OutDir "vouchers-$batchId.csv"

$rsc = New-Object System.Collections.Generic.List[string]
$rsc.Add("# Voucher batch $batchId")
$rsc.Add("# $Count x $Tier  |  uptime $Uptime  |  data $Data")
$rsc.Add("# Generated $(Get-Date -Format 'yyyy-MM-dd HH:mm')")
$rsc.Add("# Upload to the router's Files, then: /import file-name=vouchers-$batchId.rsc")
$rsc.Add('')
$rsc.Add('/ip hotspot user')
foreach ($code in $codes) {
    $rsc.Add(('add name={0} password="" profile={1} limit-uptime={2} limit-bytes-total={3} comment="batch {4}"' -f $code, $Tier, $Uptime, $Data, $batchId))
}
$rsc.Add('')
$rsc.Add("# Revoke this entire batch:")
$rsc.Add("# /ip hotspot user remove [find comment=""batch $batchId""]")

# No BOM: RouterOS /import treats a leading byte-order mark as a syntax error on
# the first line, and the failure message does not mention encoding.
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($rscPath, $rsc, $utf8NoBom)

$codes | ForEach-Object {
    [pscustomobject]@{
        Code    = $_
        Tier    = $Tier
        Uptime  = $Uptime
        Data    = $Data
        Batch   = $batchId
        Price   = ''
        SoldOn  = ''
        SoldBy  = ''
    }
} | Export-Csv -Path $csvPath -NoTypeInformation -Encoding utf8

Write-Host ""
Write-Host "  $Count vouchers  |  $Tier  |  $Uptime  |  $Data"
Write-Host "  router import : $rscPath"
Write-Host "  sales record  : $csvPath"
Write-Host ""
Write-Host "  Next: upload the .rsc via Winbox > Files, then on the router run"
Write-Host "        /import file-name=vouchers-$batchId.rsc"
Write-Host "        /ip hotspot user print where comment~`"$batchId`""
Write-Host ""
