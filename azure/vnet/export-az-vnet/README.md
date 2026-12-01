
**Exportador de Redes Virtuais e Subnets do Azure**

Este script PowerShell automatiza a exportação das redes virtuais (VNets) e suas subnets de uma assinatura do Azure para um arquivo CSV, incluindo informações relevantes como nome da assinatura, grupo de recursos, localização, espaços de endereçamento e tag "Customer".

---

## O que o script faz

- Conecta à sua conta do Azure.
- Lista todas as assinaturas disponíveis, destacando a que está ativa.
- Permite ao usuário escolher a assinatura a ser analisada.
- Busca todas as VNets e suas subnets da assinatura selecionada.
- Tenta identificar a tag "Customer" na VNet ou, caso não exista, no grupo de recursos.
- Exporta todas as informações para um arquivo CSV nomeado de acordo com a assinatura.

---

## Pré-requisitos

- **PowerShell 5.1 ou 7+**
- **Permissões de leitura nas VNets da subscrição Azure**
- **Módulo Az instalado**
Caso não tenha, instale com:

```powershell
Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force -AllowClobber
```

---

## Como executar

1. **Clone ou baixe o script**

Salve o arquivo `export-az-vnet.ps1` em uma pasta local.
2. **Abra o PowerShell**

Execute como usuário com permissões adequadas.
3. **Execute o script**

Navegue até a pasta onde está o script e execute:

```powershell
.\export-az-vnet.ps1
```

4. **Login no Azure**

O script solicitará o login na sua conta do Azure, caso ainda não esteja autenticado.
5. **Selecione a assinatura**

Será exibida uma lista das assinaturas disponíveis. Digite o número correspondente à assinatura desejada ou pressione Enter para usar a ativa.
6. **Aguarde a exportação**

O script buscará todas as VNets e subnets, coletará as informações e exportará para um arquivo CSV no mesmo diretório do script. O nome do arquivo seguirá o padrão:

```
<nome_da_assinatura>_vnet_subnets_export.csv
```

7. **Verifique o resultado**

O arquivo CSV conterá colunas como:
    - Subscription
    - Customer
    - VNetLocation
    - ResourceGroup
    - VNetName
    - VNetAddressSpaces
    - SubnetName
    - SubnetAddress


---

## Exemplo de uso

```powershell
PS C:\scripts> .\export-az-vnet.ps1
Conectando à sua conta do Azure...

Por favor, escolha a subscrição para analisar:
[^1] MinhaAssinatura1 <-- (ativa)
[^2] MinhaAssinatura2

Digite o número da subscrição (ou pressione Enter para usar a ativa: MinhaAssinatura1)
2

Buscando recursos na subscrição selecionada: 'MinhaAssinatura2'...

-------------------- INFORMACAO DE DIAGNOSTICO --------------------
Subscricao Analisada: Example-NonProd
Total de VNets Encontradas: 2
Lista de VNets encontradas:
- vnet-dev-eastus
- vnet-qa-brazilsouth
-----------------------------------------------------------------

✅ Exportação concluída!
O arquivo foi salvo como './MinhaAssinatura2_vnet_subnets_export.csv'.
```

---

## Observações

- Se nenhuma VNet for encontrada na assinatura, o script exibirá um aviso e não criará o CSV.
- O script tenta buscar a tag "Customer" primeiro na VNet e, se não existir, no grupo de recursos associado.
- O nome do arquivo CSV é sanitizado para evitar caracteres inválidos.
- Compatível com PowerShell 5.1 e 7+.

---

## Autor

Aleon Chagas

Versão: 1.5

---

## Licença

Uso livre para fins pessoais e profissionais. Contribuições são bem-vindas!

---

<div style="text-align: center">⁂</div>
