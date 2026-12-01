# Backup de VMs no Azure (Recovery Services Vault)

Pré-requisito: módulo Az e `Connect-AzAccount` (veja o [README principal](../../README.md)).

## Políticas padrão

| Nome | Tipo | Frequência | Retenção |
| --- | --- | --- | --- |
| `policy-prod-default` | Standard | Diária, 00:00 (Brasília) | 7 dias |
| `policy-non-prod-default` | Standard | Semanal, segunda 00:00 | 2 semanas |
| `policy-e-non-prod-default` | Enhanced | Semanal, segunda 00:00 | 2 semanas |

## Uso

Criar um vault com uma política:

```powershell
.\az_create_new_rsv.ps1 -SubscriptionName 'Minha Sub' -ResourceGroupName 'rg-backup' -RecoveryVaultName 'rsv-cliente-prd' -PolicyName 'policy-prod-default' -Region 'brazilsouth'
```

Criar outra política num vault existente:

```powershell
.\az_create_new_policys.ps1 -SubscriptionName 'Minha Sub' -ResourceGroupName 'rg-backup' -RecoveryVaultName 'rsv-cliente-prd' -PolicyName 'policy-non-prod-default'
```

Criar vários vaults a partir de um CSV (`subscription;vault;resource_group;politica;regiao`):

```powershell
.\az_create_new_rsv_lote.ps1 -PathFile .\rsv.csv
```

Ativar o backup de uma VM:

```powershell
.\az_add_vm_backup.ps1 -VMname 'srv-app-01' -RecoveryVaultName 'rsv-cliente-prd' -PolicyName 'policy-prod-default'
```

Parar o backup de uma VM e apagar os pontos de recuperação (pede confirmação; `-WhatIf` só simula):

```powershell
.\az_delete_backup_rsv.ps1 -RecoveryVaultName 'rsv-cliente-dev' -ResourceGroupName 'rg-backup' -VMname 'srv-app-01'
```

Apagar todos os backups e o próprio vault:

```powershell
.\az_delete_all_backups_rsv.ps1 -RecoveryVaultName 'rsv-lab' -ResourceGroupName 'rg-backup'
```

> Os dois scripts de remoção **desligam o Soft Delete** do vault: os dados apagados não podem ser recuperados.
