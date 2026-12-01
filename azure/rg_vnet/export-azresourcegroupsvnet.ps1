<#
.SYNOPSIS
    Exporta ResourceGroup, Customer (tag), VNetName das VNets da subscription ativa.
.NOTES
    Seleção da subscription ocorre só no login Azure.
#>

if (-not (Get-Module -ListAvailable -Name Az)) {
    Write-Host "`n[ERRO] O módulo 'Az' do PowerShell não foi encontrado." -ForegroundColor Red
    Write-Host "Para instalar, execute: Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force -AllowClobber" -ForegroundColor Yellow
    exit
}
$ErrorActionPreference = 'Stop'

function Initialize-AzureEnvironment {
    Write-Host "--- Preparando ambiente Azure ---" -ForegroundColor Cyan
    try { Disconnect-AzAccount -ErrorAction SilentlyContinue | Out-Null } catch {}
    Import-Module Az -ErrorAction SilentlyContinue
    Write-Host "Conectando ao Azure..." -ForegroundColor Cyan
    try { Connect-AzAccount | Out-Null } catch { Write-Error "Falha ao conectar."; exit 1 }
}

function Get-ActiveSubscription {
    $context = Get-AzContext
    if ($null -eq $context) {
        Write-Error "Nenhum contexto do Azure detectado."
        exit 1
    }
    Write-Host "Subscription ativa: $($context.Subscription.Name)" -ForegroundColor Cyan
    return $context.Subscription
}

function Get-VNet-RG-Customer {
    param([string]$SubscriptionName)
    $vnets = Get-AzVirtualNetwork
    $results = foreach ($vnet in $vnets) {
        $customerTag = $null
        if ($null -ne $vnet.Tags) {
            $keyCustomer = $vnet.Tags.Keys | Where-Object { $_.ToLower() -eq "customer" }
            if ($keyCustomer) {
                $customerTag = $vnet.Tags[$keyCustomer]
            }
        }
        if (-not $customerTag) {
            try {
                $rg = Get-AzResourceGroup -Name $vnet.ResourceGroupName
                if ($null -ne $rg.Tags) {
                    $keyCustomerRG = $rg.Tags.Keys | Where-Object { $_.ToLower() -eq "customer" }
                    if ($keyCustomerRG) {
                        $customerTag = $rg.Tags[$keyCustomerRG]
                    }
                }
            } catch { $customerTag = $null }
        }
        [PSCustomObject]@{
            ResourceGroup = $vnet.ResourceGroupName
            Customer      = $customerTag
            VNetName      = $vnet.Name
        }
    }
    return $results
}

function Export-DataToCsv {
    param($Data, [string]$SubscriptionName)
    $safeName = $SubscriptionName -replace '[\\/:"*?<>|]', '_'
    $filePath = Join-Path -Path (Get-Location) -ChildPath "${safeName}_vnets_resourcegroups_customers_export.csv"
    try {
        $Data | Export-Csv -Path $filePath -NoTypeInformation -Encoding UTF8
        Write-Host "`n✅ Exportação concluída!" -ForegroundColor Green
        Write-Host "Arquivo salvo como '$filePath'."
    }
    catch {
        Write-Error "Erro ao salvar o CSV: $_"
    }
}

try {
    Initialize-AzureEnvironment
    $selectedSub = Get-ActiveSubscription
    Write-Host "--- Coletando VNets na subscription: $($selectedSub.Name) ---" -ForegroundColor Cyan
    $results = Get-VNet-RG-Customer -SubscriptionName $selectedSub.Name
    Export-DataToCsv -Data $results -SubscriptionName $selectedSub.Name
} catch {
    Write-Error "Erro inesperado: $_"
} finally {
    Write-Host "`nScript finalizado." -ForegroundColor DarkGray
}
