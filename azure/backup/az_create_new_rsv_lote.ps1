<#
.SYNOPSIS
    Cria vários Recovery Services Vaults a partir de um CSV separado por ";".
.DESCRIPTION
    Cada linha: SUBSCRIPTION;NOME_DO_VAULT;RESOURCE_GROUP;POLITICA;REGIAO
    Linhas vazias e começadas com # são ignoradas. Exemplo (rsv.csv):
        # subscription;vault;resource_group;politica;regiao
        Minha Sub;rsv-cliente-prd;rg-backup;policy-prod-default;brazilsouth
        Minha Sub;rsv-cliente-dev;rg-backup;policy-non-prod-default;brazilsouth
.EXAMPLE
    .\az_create_new_rsv_lote.ps1 -PathFile .\rsv.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [ValidateScript({ Test-Path $_ -PathType Leaf })] [string]$PathFile
)
$ErrorActionPreference = 'Stop'

Get-Content -Path $PathFile | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') } | ForEach-Object {
    $c = $_.Split(';') | ForEach-Object { $_.Trim() }
    Write-Host "==> $($c[1]) ($($c[2]), $($c[4]))" -ForegroundColor Cyan
    & "$PSScriptRoot\az_create_new_rsv.ps1" -SubscriptionName $c[0] -RecoveryVaultName $c[1] -ResourceGroupName $c[2] `
        -PolicyName $c[3] -Region $c[4]
}
