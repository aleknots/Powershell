<#
.SYNOPSIS
    Cria um Azure Key Vault com tags de cliente/ambiente e dá acesso a dois grupos do Entra ID por RBAC.
.DESCRIPTION
    - AdminsObjectId recebe "Key Vault Administrator" (tudo).
    - ReadersObjectId (opcional) recebe "Key Vault Secrets User" (lê segredos), por exemplo o time de suporte N2.
    Key Vaults novos usam o modelo de permissão RBAC por padrão; por isso o script atribui roles
    em vez das antigas access policies.
.EXAMPLE
    .\az_create_keyvault.ps1 -SubscriptionName 'Minha Sub' -KeyvaultName 'kv-cliente-prd' -ResourceGroupName 'rg-cliente' `
        -Customer 'cliente' -Environment prod -Location brazilsouth `
        -AdminsObjectId '3f2a9c1e-7b4d-4e8a-9c6f-1a2b3c4d5e6f' -ReadersObjectId '8d7e6f5a-4b3c-4d2e-8f1a-9b8c7d6e5f4a'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$SubscriptionName,
    [Parameter(Mandatory)] [string]$KeyvaultName,
    [Parameter(Mandatory)] [string]$ResourceGroupName,
    [Parameter(Mandatory)] [string]$Customer,
    [ValidateSet('prod', 'nonprod')] [string]$Environment = 'nonprod',
    [string]$Location = 'eastus',
    [Parameter(Mandatory)] [string]$AdminsObjectId,
    [string]$ReadersObjectId
)
$ErrorActionPreference = 'Stop'

Select-AzSubscription -SubscriptionName $SubscriptionName | Out-Null

$kv = New-AzKeyVault -VaultName $KeyvaultName -ResourceGroupName $ResourceGroupName -Location $Location `
    -Tag @{ Customer = $Customer; class = $Environment }
Write-Host "Key Vault criado: $($kv.VaultName)" -ForegroundColor Green

New-AzRoleAssignment -ObjectId $AdminsObjectId -RoleDefinitionName 'Key Vault Administrator' -Scope $kv.ResourceId | Out-Null
Write-Host "Key Vault Administrator -> $AdminsObjectId"

if ($ReadersObjectId) {
    New-AzRoleAssignment -ObjectId $ReadersObjectId -RoleDefinitionName 'Key Vault Secrets User' -Scope $kv.ResourceId | Out-Null
    Write-Host "Key Vault Secrets User -> $ReadersObjectId"
}
