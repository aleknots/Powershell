# PowerShell para Azure cloud

Este repositório contém scripts PowerShell para automação de tarefas Azure Cloud

## Índice

- Instalação do módulo Az
- Utilização dos scripts

## Instalação

1. Instalação do módulo powershell Azure:
    ```sh
    Install-Module -Name Az -Repository PSGallery -Force
    ```
2. Teste para validar comandos ativos:
    ```sh
    Get-Module -Name az* |Select-Object -ExpandProperty Name

    Resultado:
      Az.Accounts
      Az.Advisor
      Az.Aks
      Az.AnalysisServices
      Az.ApiManagement
      Az.AppConfiguration
      Az.ApplicationInsights
      Az.ArcResourceBridge
      Az.Attestation
      Az.Automanage
      Az.Automation
      Az.Batch
      Az.Billing
      Az.Cdn
      Az.CloudService
      Az.CognitiveServices
      Az.Compute
      Az.ConfidentialLedger
      Az.ContainerInstance
      Az.ContainerRegistry
      Az.CosmosDB
      Az.DataBoxEdge
      Az.Databricks
      Az.DataFactory
      Az.DataLakeAnalytics
      Az.DataLakeStore
      Az.DataProtection
    ```

## Utilização scripts

### Costs

###### Gerar report de custos de uma subscription por determinado período
```
.\az_report_cost_rg.ps1 -start_date "YYYY-MM-DD" -end_date "YYYY-MM-DD" -subscription_name "SUBSCRIPTION_NAME" -path "DESTINATION_PATH"
```