# PowerShell para Azure

![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE?logo=powershell&logoColor=white)
![Az](https://img.shields.io/badge/M%C3%B3dulo-Az-0078D4?logo=microsoftazure&logoColor=white)

Scripts PowerShell (módulo **Az**) para tarefas do dia a dia no Azure: backup de VMs, Key Vault, custos e inventário de resource groups e redes.

## Pré-requisitos

```powershell
Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force
Connect-AzAccount
Set-AzContext -Subscription '<nome ou id>'
```

## Scripts

| Pasta | Script | O que faz |
| --- | --- | --- |
| [`azure/backup`](azure/backup/README.md) | `az_create_new_rsv.ps1` | Cria um Recovery Services Vault e a política escolhida |
| | `az_create_new_policys.ps1` | Cria uma política padrão num vault existente |
| | `az_create_new_rsv_lote.ps1` | Cria vários vaults a partir de um CSV |
| | `az_add_vm_backup.ps1` | Ativa o backup de uma VM |
| | `az_delete_backup_rsv.ps1` | Para o backup de uma VM e apaga os pontos de recuperação |
| | `az_delete_all_backups_rsv.ps1` | Apaga todos os backups e o vault |
| | `az_backup_policies.ps1` | Funções compartilhadas (políticas prod, non-prod e enhanced) |
| [`azure/key_vault`](azure/key_vault/README.md) | `az_create_keyvault.ps1` | Cria o Key Vault e dá acesso por RBAC a admins e leitores |
| | `az_permissions_keyvault.ps1` | Dá uma role do Key Vault a um usuário ou grupo |
| | `az_create_secretvault.ps1` | Cria ou atualiza um segredo (pede o valor sem mostrar) |
| | `az_create_secretvault_lote.ps1` | Cria segredos em lote a partir de um arquivo |
| [`azure/cost`](azure/cost/README.md) | `az_report_cost_rg.ps1` | Custo por resource group num período, em CSV |
| `azure/resource_group` | `export-*.ps1` | Inventário de RGs, VMs, VNets e storage accounts em CSV |
| `azure/rg_vnet` | `export-azresourcegroupsvnet.ps1` | VNets por resource group |
| [`azure/vnet`](azure/vnet/export-az-vnet/README.md) | `export-az-vnet.ps1`, `scan-az-range-avaiable.ps1` | Exporta VNets e procura blocos CIDR livres numa super-rede |

Os scripts que apagam dados (`az_delete_*`) pedem confirmação e aceitam `-WhatIf` para simular.

## Correções desta revisão (01/12/2026)

- **Dados reais removidos:** um e-mail pessoal, Object IDs de grupos do Entra ID e caminhos locais com nome de empresa. Agora os grupos e usuários entram por parâmetro.
- **Key Vault:** as permissões passaram de *access policies* para **RBAC** (`Key Vault Administrator`, `Key Vault Secrets User`...), o modelo padrão dos Key Vaults novos. O lote de segredos recebe o arquivo por parâmetro (antes apontava para uma pasta de outro computador).
- **Backup:** o `az_create_new_rsv_lote.ps1` importava um arquivo de outro computador e chamava uma função que não existe; o `az_delete_backup_rsv.ps1` comparava o nome com `-match` e apagava também VMs de nome parecido (`srv-app-01` pegava `srv-app-010`); as políticas ficaram num arquivo só, com nome validado (antes um nome desconhecido não fazia nada, sem erro). Os exemplos do README de backup chamavam o script errado.
- **Horário do backup:** as políticas rodam às 00:00 de Brasília (03:00 UTC); antes o cálculo dava 21:00 de Brasília.

## Validação

- Todos os 19 scripts passam no parser do PowerShell 5.1.
- As 85 chamadas de cmdlets Az foram conferidas contra os módulos atuais (Az.Accounts 5.5, Az.RecoveryServices 7.17, Az.KeyVault, Az.Resources, Az.Billing, Az.Compute, Az.Network e Az.Storage): todos os cmdlets e parâmetros existem.
- Não foram executados contra uma assinatura real.

## Licença

Este repositório ainda não tem um arquivo de licença.
