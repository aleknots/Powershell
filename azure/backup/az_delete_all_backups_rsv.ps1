<#
.SYNOPSIS
    Para TODOS os backups de VM de um Recovery Services Vault, apaga os pontos de recuperação e remove o vault.
.DESCRIPTION
    Irreversível: desliga o Soft Delete e apaga os dados. Pede confirmação (use -Confirm:$false para pular).
    Teste antes com -WhatIf.
.EXAMPLE
    .\az_delete_all_backups_rsv.ps1 -RecoveryVaultName 'rsv-lab' -ResourceGroupName 'rg-backup'
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)] [string]$RecoveryVaultName,
    [Parameter(Mandatory)] [string]$ResourceGroupName
)
$ErrorActionPreference = 'Stop'

$vault = Get-AzRecoveryServicesVault -Name $RecoveryVaultName -ResourceGroupName $ResourceGroupName
$items = @(Get-AzRecoveryServicesBackupItem -BackupManagementType AzureVM -WorkloadType AzureVM -VaultId $vault.ID)

if ($PSCmdlet.ShouldProcess("vault $RecoveryVaultName ($($items.Count) VM(s))", 'Apagar todos os backups e remover o vault')) {
    Set-AzRecoveryServicesVaultProperty -VaultId $vault.ID -SoftDeleteFeatureState Disable | Out-Null
    foreach ($item in $items) {
        Disable-AzRecoveryServicesBackupProtection -VaultId $vault.ID -Item $item -RemoveRecoveryPoints -Force | Out-Null
        Write-Host "Backup removido: $($item.Name)" -ForegroundColor Yellow
    }
    # A remoção dos itens é assíncrona: espera o vault ficar sem itens antes de apagá-lo
    for ($i = 0; $i -lt 30; $i++) {
        $left = @(Get-AzRecoveryServicesBackupItem -BackupManagementType AzureVM -WorkloadType AzureVM -VaultId $vault.ID)
        if ($left.Count -eq 0) { break }
        Start-Sleep -Seconds 10
    }
    Remove-AzRecoveryServicesVault -Vault $vault
    Write-Host "Vault '$RecoveryVaultName' removido." -ForegroundColor Yellow
}
