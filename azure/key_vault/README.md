# Azure Key Vault

Pré-requisito: módulo Az e `Connect-AzAccount` (veja o [README principal](../../README.md)). As permissões usam **RBAC do Azure** (roles `Key Vault ...`), o padrão dos Key Vaults novos.

## Criar um Key Vault

```powershell
.\az_create_keyvault.ps1 -SubscriptionName 'Minha Sub' -KeyvaultName 'kv-cliente-prd' -ResourceGroupName 'rg-cliente' `
    -Customer 'cliente' -Environment prod -Location brazilsouth `
    -AdminsObjectId '3f2a9c1e-7b4d-4e8a-9c6f-1a2b3c4d5e6f' -ReadersObjectId '8d7e6f5a-4b3c-4d2e-8f1a-9b8c7d6e5f4a'
```

O grupo de admins recebe **Key Vault Administrator**; o de leitores (opcional), **Key Vault Secrets User**. O Object ID de um grupo sai de `Get-AzADGroup -DisplayName 'Nome do grupo' | Select-Object Id`.

## Dar acesso a mais alguém

```powershell
.\az_permissions_keyvault.ps1 -SubscriptionName 'Minha Sub' -KeyvaultName 'kv-cliente-prd' -UserPrincipalName 'aleon@contoso.com'
.\az_permissions_keyvault.ps1 -SubscriptionName 'Minha Sub' -KeyvaultName 'kv-cliente-prd' -ObjectId '5c4b3a29-1817-4615-9d14-0a1b2c3d4e5f' -Role 'Key Vault Secrets User'
```

Roles aceitas: `Key Vault Administrator` (padrão), `Key Vault Secrets Officer`, `Key Vault Secrets User` e `Key Vault Reader`.

## Criar ou atualizar um segredo

```powershell
.\az_create_secretvault.ps1 -KeyVaultName 'kv-cliente-prd' -SecretName 'srv01-app' -ContentType 'user:appuser'
```

Sem `-Pass`, o valor é pedido sem aparecer na tela e não fica no histórico. Rodar de novo com o mesmo nome cria uma nova versão.

## Segredos em lote

Arquivo texto, uma linha por segredo, separado por `|` (as senhas podem ter `;`):

```text
# KEYVAULT|SEGREDO|CONTENT_TYPE|VALOR
kv-cliente-prd|srv01-app-appuser|user:appuser|S3nh@Exemplo
kv-cliente-prd|srv01-db-dbuser|user:dbuser|0utr@Senha
```

```powershell
.\az_create_secretvault_lote.ps1 -PathFile .\keys.txt
```

Guarde o arquivo fora do Git e apague depois de usar.

## Apagar um segredo

```powershell
Remove-AzKeyVaultSecret -VaultName 'kv-cliente-prd' -Name 'srv01-app' -Force
```
