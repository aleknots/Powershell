<#
.SYNOPSIS
    Lista todos os Resource Groups da subscription ativa, mostra a quantidade de recursos em cada RG e exporta para CSV.
.NOTES
    RGs sem recursos aparecerão com quantidade 0 (vazios).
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

function Get-ResourceGroups-WithResourceCount {
    param([string]$SubscriptionName)

    Write-Host "--- Obtendo Resource Groups ---" -ForegroundColor Cyan
    $rgs = Get-AzResourceGroup
    Write-Host "Total RGs: $($rgs.Count)" -ForegroundColor Green

    $results = foreach ($rg in $rgs) {
        # Busca todos os recursos daquele RG
        $resources = Get-AzResource -ResourceGroupName $rg.ResourceGroupName
        $resourceCount = if ($resources) { $resources.Count } else { 0 }
        [PSCustomObject]@{
            Subscription      = $SubscriptionName
            ResourceGroup     = $rg.ResourceGroupName
            ResourceCount     = $resourceCount
            Location          = $rg.Location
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
    $filePath = Join-Path -Path (Get-Location) -ChildPath "${safeName}_rg_resourcecount_export.csv"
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
    $rgData = Get-ResourceGroups-WithResourceCount -SubscriptionName $selectedSub.Name
    Export-DataToCsv -Data $rgData -SubscriptionName $selectedSub.Name
}
catch {
    Write-Error "Erro inesperado: $_"
}
finally {
    Write-Host "`nScript finalizado." -ForegroundColor DarkGray
}
# Fim do script
