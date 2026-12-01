<#
.SYNOPSIS
    Relatório de custo por Resource Group (com as tags Customer e class) num período, em CSV separado por ";".
.EXAMPLE
    .\az_report_cost_rg.ps1 -start_date 2026-11-01 -end_date 2026-11-30 -subscription_name 'Minha Sub' -path 'C:\Relatorios'
.NOTES
    subscription_name é uma expressão regular: 'Prod' pega todas as subscriptions com "Prod" no nome.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [datetime]$start_date,
    [Parameter(Mandatory)] [datetime]$end_date,
    [Parameter(Mandatory)] [string]$subscription_name,
    [string]$path = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
$path = $path.TrimEnd('\', '/')

# Criando uma matriz vazia
$Obj = @()

# Lista a subscriptions com o nome informado
Get-AzSubscription |Where-Object{$_.Name -match "$subscription_name"} |select-Object -Property Name, Id |foreach-Object{
    
  # Valores das subscriptions
  $data_sub = $_

  # Acessando a subscription
  Set-AzContext -Subscription $data_sub.id -WarningAction:SilentlyContinue | Out-Null

  # Listando Resource Groups da subscription
  Get-AzResourceGroup |Select-Object -Property ResourceGroupName, Location, ResourceId, Tags |ForEach-Object{
    
    # Valores dos RGs
    $data_rg = $_

    # Declando variável customer e class como "no_tags"
    $customer =  $class  = "no_tags"

    # Obtendo valor de tados
    $TagsRG = $_.Tags
    $ResourceGroupName = $data_rg.ResourceGroupName

    # Verificando se a Tag contém os valores esperados abaixo
    if ( $TagsRG ) {
      if ( $TagsRG.ContainsKey('Customer') ) {
          $customer = $TagsRG['Customer']
      }
      if ( $TagsRG.ContainsKey('customer') ) {
          $customer = $TagsRG['customer']
      }
      if ( $TagsRG.ContainsKey('class') ) {
          $class = $TagsRG['class']
      }
      if ( $TagsRG.ContainsKey('Class') ) {
          $class = $TagsRG['Class']
      }
    } 

    # Verificando custo de acordo com a data informada
    $cost = Get-AzConsumptionUsageDetail -StartDate $start_date -EndDate $end_date -ResourceGroup $ResourceGroupName |Select-Object -Property UsageStart, UsageEnd, PretaxCost

    # Criando soma dos custos de um determinado cliente
    $cost_rg = ((($cost).PretaxCost)|Measure-Object -Sum).Sum
    
    # Aguardar 3 segundos
    Start-Sleep -Seconds 3

    # Criando objeto para unir informações
    $ItemNew = New-Object -TypeName psobject -Property @{

      # Propriedados do objeto
      Subscription = $data_sub.Name
      Customer = $customer
      "Env Type" = $class
      ResourceGroup = $ResourceGroupName.ToLower()
      "Start period" = $start_date.ToString('yyyy-MM-dd')
      "End period" = $end_date.ToString('yyyy-MM-dd')
      Cost = [math]::round($cost_rg,2)

    }
    # Adicionando informações a matriz
    $obj +=$ItemNew
  }

}

# Variavel data
$Date = (Get-Date).ToString("dd-MM-yyyy HH'h'mm'm'")

# Nome do arquivo
$FileName = 'Azure - Report Cost - ' + $Date

# Gerando arquivo report
$csv = Join-Path $path "$FileName.csv"
$Obj |Select-Object -Property Subscription, Customer, "Env Type", ResourceGroup, "Start period", "End period", Cost |
  Export-Csv -Path $csv -Delimiter ";" -NoTypeInformation -Encoding UTF8
Write-Host "Relatório salvo em $csv" -ForegroundColor Green