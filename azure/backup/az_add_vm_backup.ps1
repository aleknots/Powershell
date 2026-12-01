<#
.SYNOPSIS
    Ativa o backup de uma VM num Recovery Services Vault, com a política informada.
.EXAMPLE
    .\az_add_vm_backup.ps1 -VMname 'srv-app-01' -RecoveryVaultName 'rsv-cliente-prd' -PolicyName 'policy-prod-default'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$VMname,
    [Parameter(Mandatory)] [string]$RecoveryVaultName,
    [Parameter(Mandatory)] [string]$PolicyName
)
$ErrorActionPreference = 'Stop'

$vm = Get-AzVM -Name $VMname
if (-not $vm) { throw "VM '$VMname' não encontrada na subscription atual." }
if (@($vm).Count -gt 1) { throw "Há mais de uma VM chamada '$VMname'. Selecione a subscription/RG certos." }

$vault = Get-AzRecoveryServicesVault -Name $RecoveryVaultName
$policy = Get-AzRecoveryServicesBackupProtectionPolicy -VaultId $vault.ID -Name $PolicyName

Enable-AzRecoveryServicesBackupProtection -VaultId $vault.ID -Policy $policy -Name $vm.Name -ResourceGroupName $vm.ResourceGroupName
Write-Host "Backup ativado para '$($vm.Name)' com a política '$PolicyName'." -ForegroundColor Green
