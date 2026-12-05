#!/usr/bin/env pwsh
<#
.SYNOPSIS
    拉取百川归海实时模型与价格快照。

.DESCRIPTION
    从公开的模型广场接口拉取当前全部模型、分组与价格，输出为 JSON 快照文件，
    并在终端打印一张按输入价排序的对比表。

.PARAMETER OutFile
    输出文件路径，默认 ./data/model-plaza-<yyyyMMdd-HHmmss>.json

.PARAMETER BaseUrl
    模型广场接口地址，默认生产端点。

.EXAMPLE
    ./fetch-models.ps1
    ./fetch-models.ps1 -OutFile ./data/snapshot.json
#>
[CmdletBinding()]
param(
    [string]$OutFile,
    [string]$BaseUrl = "https://api.xhspublish.me/api/v1/model-plaza"
)

$ErrorActionPreference = "Stop"

if (-not $OutFile) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $OutFile = Join-Path (Join-Path $PSScriptRoot "..\data") "model-plaza-$stamp.json"
}

$dir = Split-Path -Parent $OutFile
if ($dir -and -not (Test-Path $dir)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

Write-Host "拉取 $BaseUrl ..." -ForegroundColor Cyan
$resp = Invoke-WebRequest -Uri $BaseUrl -TimeoutSec 30 -UseBasicParsing
$json = $resp.Content | ConvertFrom-Json

if ($json.code -ne 0) {
    throw "接口返回异常: code=$($json.code) message=$($json.message)"
}

$resp.Content | Set-Content -Path $OutFile -Encoding utf8NoBOM
Write-Host "已写入 $OutFile ($([Math]::Round($resp.Content.Length/1KB,1)) KB)" -ForegroundColor Green

$seen = @{}
$rows = @()
foreach ($g in $json.data.groups) {
    foreach ($m in $g.models) {
        if ($seen.ContainsKey($m.name)) { continue }
        $seen[$m.name] = $true
        $p = $m.pricing
        $rows += [pscustomobject]@{
            Model    = $m.name
            Vendor   = $m.vendor
            Mode     = $p.billing_mode
            Input1M  = if ($p.billing_mode -eq 'token') { [Math]::Round([double]$p.input_price * 1e6, 4) } else { $null }
            Output1M = if ($p.billing_mode -eq 'token') { [Math]::Round([double]$p.output_price * 1e6, 4) } else { $null }
            CacheRead1M = if ($p.billing_mode -eq 'token') { [Math]::Round([double]$p.cache_read_price * 1e6, 4) } else { $null }
            PerImage = if ($p.billing_mode -eq 'image') { $p.per_request_price } else { $null }
            Groups   = $g.name
        }
    }
}

Write-Host ""
Write-Host "模型总数: $($rows.Count)" -ForegroundColor Cyan
$rows |
    Where-Object { $_.Mode -eq 'token' } |
    Sort-Object Input1M |
    Format-Table Model, Vendor, Input1M, Output1M, CacheRead1M -AutoSize |
    Out-String -Width 200 |
    Write-Host

$rows |
    Where-Object { $_.Mode -eq 'image' } |
    Sort-Object PerImage |
    Format-Table Model, PerImage -AutoSize |
    Out-String -Width 120 |
    Write-Host

Write-Host "分组:" -ForegroundColor Cyan
$json.data.groups | ForEach-Object {
    Write-Host ("  {0,-12} {1} 个模型  倍率 {2}" -f $_.name, $_.models.Count, $_.rate_multiplier)
}
