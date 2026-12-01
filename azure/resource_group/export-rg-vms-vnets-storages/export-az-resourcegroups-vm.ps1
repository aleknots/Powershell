<#
.SYNOPSIS
    Exporta VMs e Customer (tag) por ResourceGroup da subscription ativa.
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

function Get-CustomerTag {
    param(
        [string]$ResourceGroupName
    )
    $customerTag = $null
    $rg = Get-AzResourceGroup -Name $ResourceGroupName
    if ($null -ne $rg.Tags) {
        $keyCustomerRG = $rg.Tags.Keys | Where-Object { $_.ToLower() -eq "customer" }
        if ($keyCustomerRG) {
            $customerTag = $rg.Tags[$keyCustomerRG]
        }
    }
    return $customerTag
}

function Get-RG-VMs {
    param([string]$SubscriptionName)
    $resourceGroups = Get-AzResourceGroup
    $results = @()
    foreach ($rg in $resourceGroups) {
        $rgName = $rg.ResourceGroupName

        # VMs
        $vms = Get-AzVM -ResourceGroupName $rgName | Select-Object -ExpandProperty Name

        # Customer Tag no RG
        $customerTag = Get-CustomerTag -ResourceGroupName $rgName

        $results += [PSCustomObject]@{
            SubscriptionName    = $SubscriptionName
            Customer            = $customerTag
            ResourceGroup       = $rgName
            VMNames             = ($vms -join "; ")
        }
    }
    return $results
}

function Export-DataToCsv {
    param($Data, [string]$SubscriptionName)
    $safeName = $SubscriptionName -replace '[\\/:"*?<>|]', '_'
    $filePath = Join-Path -Path (Get-Location) -ChildPath "${safeName}_rg_vms_customers_export.csv"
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
    Write-Host "--- Coletando dados dos Resource Groups da subscription: $($selectedSub.Name) ---" -ForegroundColor Cyan
    $results = Get-RG-VMs -SubscriptionName $selectedSub.Name
    Export-DataToCsv -Data $results -SubscriptionName $selectedSub.Name
} catch {
    Write-Error "Erro inesperado: $_"
} finally {
    Write-Host "`nScript finalizado." -ForegroundColor DarkGray
}
