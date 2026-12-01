<#
.SYNOPSIS
    Para o backup de UMA VM e apaga os pontos de recuperação dela.
.DESCRIPTION
    Atenção: desliga o Soft Delete do vault para que os dados sejam apagados de vez.
    Pede confirmação (use -Confirm:$false para pular). Teste antes com -WhatIf.
.EXAMPLE
    .\az_delete_backup_rsv.ps1 -RecoveryVaultName 'rsv-cliente-dev' -ResourceGroupName 'rg-backup' -VMname 'srv-app-01'
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)] [string]$RecoveryVaultName,
    [Parameter(Mandatory)] [string]$ResourceGroupName,
    [Parameter(Mandatory)] [string]$VMname
)
$ErrorActionPreference = 'Stop'

$vault = Get-AzRecoveryServicesVault -Name $RecoveryVaultName -ResourceGroupName $ResourceGroupName

# O nome do item é "VM;iaasvmcontainerv2;<rg>;<vm>": compara o fim exato (antes, -match apagava também srv-app-010)
$items = Get-AzRecoveryServicesBackupItem -BackupManagementType AzureVM -WorkloadType AzureVM -VaultId $vault.ID |
    Where-Object { $_.Name.Split(';')[-1] -eq $VMname }
if (-not $items) { Write-Warning "Nenhum item de backup para a VM '$VMname'."; return }

if ($PSCmdlet.ShouldProcess("$VMname no vault $RecoveryVaultName", 'Desligar soft delete e apagar todos os pontos de recuperação')) {
    Set-AzRecoveryServicesVaultProperty -VaultId $vault.ID -SoftDeleteFeatureState Disable | Out-Null
    foreach ($item in $items) {
        Disable-AzRecoveryServicesBackupProtection -VaultId $vault.ID -Item $item -RemoveRecoveryPoints -Force | Out-Null
        Write-Host "Backup removido: $($item.Name)" -ForegroundColor Yellow
    }
}
