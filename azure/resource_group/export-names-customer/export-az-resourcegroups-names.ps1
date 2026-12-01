<#
.SYNOPSIS
    Exporta Resource Groups do Azure para CSV com colunas: Subscription, Customer, VNetLocation, ResourceGroup.
.NOTES
    Saída padronizada conforme modelo enviado.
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

function Select-AzureSubscription {
    $context = Get-AzContext
    if ($null -eq $context) {
        Write-Error "Nenhum contexto do Azure detectado."
        exit 1
    }
    Write-Host "Usando subscription ativa: $($context.Subscription.Name)" -ForegroundColor Cyan
    return $context.Subscription
}


function Get-ResourceGroups-CustomPattern {
    param([string]$SubscriptionName)

    Write-Host "--- Obtendo Resource Groups ---" -ForegroundColor Cyan
    $rgs = Get-AzResourceGroup
    Write-Host "Total RGs: $($rgs.Count)" -ForegroundColor Green

    $results = foreach ($rg in $rgs) {
        $customer = ""
        # Busca de tag 'Customer' no RG, ignorando case
        try {
            $rgFromAzure = Get-AzResourceGroup -Name $rg.ResourceGroupName
            if ($null -ne $rgFromAzure.Tags) {
                $customerTag = $rgFromAzure.Tags.Keys | Where-Object { $_.ToLower() -eq "customer" }
                if ($customerTag) {
                    $customer = $rgFromAzure.Tags[$customerTag]
                }
            }
        } catch { $customer = "" }

        [PSCustomObject]@{
            Subscription  = $SubscriptionName
            Customer      = $customer
            Location      = $rg.Location
            ResourceGroup = $rg.ResourceGroupName
        }
    }

    return $results
}

function Export-DataToCsv {
    param($Data, [string]$SubscriptionName)
    Write-Host "--- Exportando para CSV ---" -ForegroundColor Cyan
    if ($Data.Count -eq 0) {
        Write-Warning "Nenhum Resource Group encontrado."
        return
    }
    $safeName = $SubscriptionName -replace '[\\/:"*?<>|]', '_'
    $filePath = Join-Path -Path (Get-Location) -ChildPath "${safeName}_resourcegroups_export.csv"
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
    $selectedSub = Select-AzureSubscription
    $rgData = Get-ResourceGroups-CustomPattern -SubscriptionName $selectedSub.Name
    Export-DataToCsv -Data $rgData -SubscriptionName $selectedSub.Name
}
catch {
    Write-Error "Erro inesperado: $_"
}
finally {
    Write-Host "`nScript finalizado." -ForegroundColor DarkGray
}
# Fim do script