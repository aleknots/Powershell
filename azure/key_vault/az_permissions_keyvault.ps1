<#
.SYNOPSIS
    Dá acesso a um Key Vault existente por RBAC (pessoa por UPN ou grupo/identidade por Object ID).
.EXAMPLE
    # Administrador completo (um usuário)
    .\az_permissions_keyvault.ps1 -SubscriptionName 'Minha Sub' -KeyvaultName 'kv-cliente-prd' -UserPrincipalName 'aleon@contoso.com'
.EXAMPLE
    # Só leitura de segredos para um grupo
    .\az_permissions_keyvault.ps1 -SubscriptionName 'Minha Sub' -KeyvaultName 'kv-cliente-prd' -ObjectId '5c4b3a29-1817-4615-9d14-0a1b2c3d4e5f' -Role 'Key Vault Secrets User'
#>
[CmdletBinding(DefaultParameterSetName = 'ByObjectId')]
param(
    [Parameter(Mandatory)] [string]$SubscriptionName,
    [Parameter(Mandatory)] [string]$KeyvaultName,
    [Parameter(Mandatory, ParameterSetName = 'ByUpn')] [string]$UserPrincipalName,
    [Parameter(Mandatory, ParameterSetName = 'ByObjectId')] [string]$ObjectId,
    [ValidateSet('Key Vault Administrator', 'Key Vault Secrets Officer', 'Key Vault Secrets User', 'Key Vault Reader')]
    [string]$Role = 'Key Vault Administrator'
)
$ErrorActionPreference = 'Stop'

Select-AzSubscription -SubscriptionName $SubscriptionName | Out-Null
$kv = Get-AzKeyVault -VaultName $KeyvaultName
if (-not $kv) { throw "Key Vault '$KeyvaultName' não encontrado na subscription '$SubscriptionName'." }

if ($PSCmdlet.ParameterSetName -eq 'ByUpn') {
    New-AzRoleAssignment -SignInName $UserPrincipalName -RoleDefinitionName $Role -Scope $kv.ResourceId | Out-Null
    Write-Host "$Role -> $UserPrincipalName" -ForegroundColor Green
} else {
    New-AzRoleAssignment -ObjectId $ObjectId -RoleDefinitionName $Role -Scope $kv.ResourceId | Out-Null
    Write-Host "$Role -> $ObjectId" -ForegroundColor Green
}
