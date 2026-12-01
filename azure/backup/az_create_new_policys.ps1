<#
.SYNOPSIS
    Cria uma das políticas de backup padrão num Recovery Services Vault que já existe.
.EXAMPLE
    .\az_create_new_policys.ps1 -SubscriptionName 'Minha Sub' -ResourceGroupName 'rg-backup' `
        -RecoveryVaultName 'rsv-cliente-prd' -PolicyName 'policy-non-prod-default'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$SubscriptionName,
    [Parameter(Mandatory)] [string]$RecoveryVaultName,
    [Parameter(Mandatory)] [string]$ResourceGroupName,
    [Parameter(Mandatory)] [ValidateSet('policy-prod-default', 'policy-non-prod-default', 'policy-e-non-prod-default')]
    [string]$PolicyName
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\az_backup_policies.ps1"

Select-AzSubscription -SubscriptionName $SubscriptionName | Out-Null
$vault = Get-AzRecoveryServicesVault -Name $RecoveryVaultName -ResourceGroupName $ResourceGroupName

New-DefaultVmBackupPolicy -VaultId $vault.ID -PolicyName $PolicyName | Out-Null
Write-Host "Política '$PolicyName' criada no vault '$RecoveryVaultName'." -ForegroundColor Green
