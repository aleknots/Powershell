<#
.SYNOPSIS
    Cria um Recovery Services Vault (com tags de backup) e a política de backup de VM escolhida.
.EXAMPLE
    .\az_create_new_rsv.ps1 -SubscriptionName 'Minha Sub' -ResourceGroupName 'rg-backup' `
        -RecoveryVaultName 'rsv-cliente-prd' -PolicyName 'policy-prod-default' -Region 'brazilsouth'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$SubscriptionName,
    [Parameter(Mandatory)] [string]$RecoveryVaultName,
    [Parameter(Mandatory)] [string]$ResourceGroupName,
    [Parameter(Mandatory)] [ValidateSet('policy-prod-default', 'policy-non-prod-default', 'policy-e-non-prod-default')]
    [string]$PolicyName,
    [Parameter(Mandatory)] [string]$Region
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\az_backup_policies.ps1"

Select-AzSubscription -SubscriptionName $SubscriptionName | Out-Null

$vault = New-AzRecoveryServicesVault -Name $RecoveryVaultName -ResourceGroupName $ResourceGroupName -Location $Region `
    -Tag @{ 'business unit' = 'backup'; 'type' = 'backup' }
Write-Host "Recovery Services Vault criado: $($vault.Name)" -ForegroundColor Green

New-DefaultVmBackupPolicy -VaultId $vault.ID -PolicyName $PolicyName | Out-Null
Write-Host "Política criada: $PolicyName" -ForegroundColor Green
