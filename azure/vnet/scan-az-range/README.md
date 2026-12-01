**Scan-Az-Range-Available: Scanner de Blocos CIDR Livres em Subscrições Azure**

Script PowerShell universal para analisar uma subscrição do Azure, identificar blocos CIDR disponíveis de um tamanho específico dentro de uma super-rede (supernet) e exportar os resultados para um arquivo CSV. Inclui diagnóstico detalhado dos ranges em uso.

---

## O que o script faz

- Verifica se o módulo Az está instalado e orienta sobre a instalação, se necessário.
- Solicita autenticação no Azure, limpando sessões antigas.
- Analisa todas as VNets da subscrição para identificar ranges de IP já utilizados.
- Gera todos os possíveis blocos CIDR do tamanho desejado dentro da super-rede especificada.
- Identifica quais blocos estão livres, sem sobreposição com ranges já usados.
- Exporta os blocos disponíveis para um arquivo CSV, incluindo o total de hosts por bloco.
- Exibe informações diagnósticas para facilitar auditoria e troubleshooting.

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

## Parâmetros

- **SupernetCidr** (obrigatório):
Bloco IP principal a ser analisado. Exemplo: `"10.100.0.0/16"`
- **DesiredPrefix** (obrigatório):
Tamanho do prefixo CIDR desejado para novos blocos. Exemplo: `24` (para blocos /24)

---

## Como executar

1. **Clone ou baixe o script**

Salve o arquivo `scan-az-range-avaiable.ps1` em uma pasta local.
2. **Abra o PowerShell**

Execute como usuário com permissões adequadas.
3. **Execute o script informando os parâmetros obrigatórios**

```powershell
.\scan-az-range-avaiable.ps1 -SupernetCidr "10.100.0.0/16" -DesiredPrefix 24
```

4. **Faça login no Azure**

O script solicitará o login na sua conta do Azure, caso ainda não esteja autenticado.
5. **Selecione a assinatura**

Será exibida uma lista das assinaturas disponíveis. Digite o número correspondente à assinatura desejada ou pressione Enter para usar a ativa.
6. **Acompanhe o diagnóstico**

O script exibirá informações sobre ranges já utilizados, blocos testados e blocos livres encontrados.
7. **Verifique o arquivo CSV gerado**

O arquivo será salvo no mesmo diretório do script, com nome no padrão:

```
available_ips_10.100.0.0_16_for_prefix_24.csv
```


---

## Estrutura do CSV

O arquivo gerado conterá as seguintes colunas:

- Available Block
- Total Hosts

---

## Exemplo de uso

```powershell
PS C:\scripts> .\scan-az-range-avaiable.ps1 -SupernetCidr "10.100.0.0/16" -DesiredPrefix 24

--- Etapa 1: Verificando o ambiente PowerShell ---
A limpar sessões de login antigas do Azure...
A importar o módulo Az. Isto pode demorar um momento...

--- Etapa 2: A ligar ao Azure ---

A analisar a subscrição 'MinhaAssinatura'...

--- Etapa 3: Análise dos IPs ---

-------------------- INFORMAÇÃO DE DIAGNÓSTICO --------------------
A analisar a Super-rede: 10.100.0.0/16
Foram encontrados 5 ranges de VNet na subscrição 'MinhaAssinatura'.
A listar todos os ranges encontrados:
- 10.100.0.0/20
- 10.100.16.0/20
- ...
-----------------------------------------------------------------

Foram encontradas 3 VNet(s) com ranges dentro de '10.100.0.0/16'.
A gerar e testar todos os blocos '/24' possíveis. Isto pode demorar um momento...

--- Etapa 4: Resultados ---

✅ Sucesso! Foram encontrados 10 blocos '/24' disponíveis.

Os resultados foram salvos no ficheiro CSV:
./available_ips_10.100.0.0_16_for_prefix_24.csv

Amostra dos resultados:
Available Block   Total Hosts
---------------   -----------
10.100.32.0/24    256
10.100.33.0/24    256
...
```

---

## Observações

- Caso nenhum bloco livre seja encontrado, o script exibirá um aviso.
- O nome do arquivo CSV é sanitizado para evitar caracteres inválidos.
- O diagnóstico exibido facilita auditoria e troubleshooting.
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

