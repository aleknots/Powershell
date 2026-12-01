<#
.SYNOPSIS
    Exporta informacoes detalhadas sobre Redes Virtuais (VNets) e suas sub-redes
    de uma subscricao do Azure para um arquivo CSV.

.DESCRIPTION
    Este script verifica a presenca do modulo Az, conecta-se a uma conta do Azure,
    permite ao usuario selecionar uma subscricao e, em seguida, varre todas as VNets.
    Ele coleta dados como localizacao, grupo de recursos, espacos de enderecamento e a tag 'Customer'.

    O resultado e salvo em um arquivo CSV nomeado dinamicamente com o nome da subscricao.

.EXAMPLE
    .\export-az-vnet.ps1
    Inicia o script em modo interativo.

.NOTES
    Autor: Seu Nome
    Versao: 1.5
    Compatibilidade: PowerShell 5.1 e PowerShell 7+.
#>

# --- VERIFICACAO DE PRE-REQUISITOS ---
# Esta verificacao e feita antes de qualquer outra logica para garantir que o ambiente esta correto.
if (-not (Get-Module -ListAvailable -Name Az)) {
    Write-Host "`n[ERRO] O modulo 'Az' do PowerShell nao foi encontrado." -ForegroundColor Red
    Write-Host "Este script requer o modulo Az para interagir com o Azure." -ForegroundColor Yellow
    Write-Host "Para instala-lo na sua sessao do PowerShell, execute o seguinte comando:" -ForegroundColor Yellow
    Write-Host "Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force -AllowClobber" -ForegroundColor Cyan
    # Termina o script de forma limpa se o modulo estiver ausente.
    exit
}

# Ativa o tratamento de erros rigoroso para o resto do script.
$ErrorActionPreference = 'Stop'

# --- FUNCOES AUXILIARES ---

function Initialize-AzureEnvironment {
    <#
    .SYNOPSIS
        Limpa sessoes antigas, importa o modulo Az e conecta ao Azure.
    #>
    Write-Host "--- Etapa 1: Preparando o ambiente Azure ---" -ForegroundColor Cyan
    
    # Limpa qualquer sessao de login antiga para forcar uma nova autenticacao
    try {
        Write-Host "Limpando sessoes de login antigas do Azure..." -ForegroundColor DarkCyan
        Disconnect-AzAccount -ErrorAction SilentlyContinue | Out-Null
    }
    catch {}

    Write-Host "Importando o modulo Az. Isto pode demorar um momento..." -ForegroundColor DarkCyan
    Import-Module -Name Az -ErrorAction SilentlyContinue

    # Conexao com o Azure
    Write-Host "`n--- Etapa 2: Conectando ao Azure ---" -ForegroundColor Cyan
    try {
        Connect-AzAccount | Out-Null
    }
    catch {
        Write-Error "Falha ao conectar. Verifique sua conexao ou credenciais."
        # Encerra o script se a conexao falhar
        exit 1
    }
}

function Select-AzureSubscription {
    <#
    .SYNOPSIS
        Lista as subscricoes disponiveis e permite ao usuario selecionar uma.
    #>
    Write-Host "`n--- Etapa 3: Selecionando a Subscricao ---" -ForegroundColor Cyan
    $currentContext = Get-AzContext
    $subscriptions = Get-AzSubscription | Sort-Object Name

    if (-not $subscriptions) {
        Write-Error "Nenhuma subscricao encontrada. Verifique suas permissoes."
        exit 1
    }

    Write-Host "`nPor favor, escolha a subscricao para analisar:" -ForegroundColor Yellow
    $i = 1
    $defaultChoice = 0
    foreach ($sub in $subscriptions) {
        $isCurrentMarker = ""
        if ($sub.Id -eq $currentContext.Subscription.Id) {
            $isCurrentMarker = "<-- (ativa)"
            $defaultChoice = $i
        }
        Write-Host ("[{0}] {1} {2}" -f $i, $sub.Name, $isCurrentMarker)
        $i++
    }

    # Logica para obter a escolha do usuario
    $choice = 0
    while ($true) {
        $prompt = "`nDigite o numero da subscricao (ou pressione Enter para usar a ativa: $($currentContext.Subscription.Name))"
        $input = Read-Host -Prompt $prompt
        
        if ([string]::IsNullOrWhiteSpace($input)) {
            $choice = $defaultChoice
            break
        }
        
        if (([int]::TryParse($input, [ref]$choice)) -and ($choice -ge 1) -and ($choice -le $subscriptions.Count)) {
            break
        }
        
        Write-Warning "Entrada invalida. Por favor, digite um numero da lista."
    }

    $selectedSubscription = $subscriptions[$choice - 1]
    
    if ($selectedSubscription.Id -ne $currentContext.Subscription.Id) {
        Set-AzContext -SubscriptionObject $selectedSubscription | Out-Null
    }

    # Retorna o objeto da subscricao selecionada
    return $selectedSubscription
}

function Get-VNetDetails {
    <#
    .SYNOPSIS
        Coleta os detalhes das VNets e sub-redes da subscricao atual.
    #>
    param (
        [Parameter(Mandatory=$true)]
        [string]$SubscriptionName
    )

    Write-Host "`n--- Etapa 4: Coletando dados das VNets ---" -ForegroundColor Cyan
    Write-Host "Buscando recursos na subscricao selecionada: '$SubscriptionName'..." -ForegroundColor Green
    
    $vnets = Get-AzVirtualNetwork
    
    # --- BLOCO DE DIAGNOSTICO ---
    Write-Host "`n-------------------- INFORMACAO DE DIAGNOSTICO --------------------" -ForegroundColor Magenta
    Write-Host "Subscricao Analisada: $SubscriptionName"
    Write-Host "Total de VNets Encontradas: $($vnets.Count)"
    if ($vnets.Count -gt 0) {
        Write-Host "Lista de VNets encontradas:"
        $vnets.Name | ForEach-Object { Write-Host "- $_" }
    }
    Write-Host "-----------------------------------------------------------------`n"
    # --- FIM DO BLOCO DE DIAGNOSTICO ---

    $results = [System.Collections.Generic.List[object]]::new()
    $totalVnets = $vnets.Count
    $processedCount = 0

    if ($totalVnets -eq 0) {
        return $results # Retorna a lista vazia se nenhuma VNet for encontrada
    }

    # Itera sobre cada VNet para extrair os detalhes
    foreach ($vnet in $vnets) {
        $processedCount++
        Write-Progress -Activity "Coletando dados de VNets" -Status "Processando $($vnet.Name)" -PercentComplete (($processedCount / $totalVnets) * 100)

        # Logica para obter a tag 'Customer' de forma segura
        $customerTag = $null
        if ($null -ne $vnet.Tags) {
            $customerTag = $vnet.Tags['Customer']
        }

        if ([string]::IsNullOrEmpty($customerTag)) {
            try {
                $rg = Get-AzResourceGroup -Name $vnet.ResourceGroupName
                if ($null -ne $rg.Tags) {
                    $customerTag = $rg.Tags['Customer']
                }
            } 
            catch {
                $customerTag = $null
            }
        }

        foreach ($subnet in $vnet.Subnets) {
            $results.Add([PSCustomObject]@{
                Subscription      = $SubscriptionName
                Customer          = $customerTag
                VNetLocation      = $vnet.Location
                ResourceGroup     = $vnet.ResourceGroupName
                VNetName          = $vnet.Name
                VNetAddressSpaces = $vnet.AddressSpace.AddressPrefixes -join ";"
                SubnetName        = $subnet.Name
                SubnetAddress     = $subnet.AddressPrefix -join ";"
            })
        }
    }

    return $results
}

function Export-DataToCsv {
    <#
    .SYNOPSIS
        Exporta os dados coletados para um arquivo CSV.
    #>
    param (
        [Parameter(Mandatory=$true)]
        $Data,
        [Parameter(Mandatory=$true)]
        [string]$SubscriptionName
    )

    Write-Host "`n--- Etapa 5: Exportando Resultados ---" -ForegroundColor Cyan

    if ($Data.Count -eq 0) {
        Write-Warning "Nenhuma rede virtual encontrada na subscricao '$SubscriptionName'."
        return
    }

    # Remove caracteres invalidos do nome do arquivo
    $safeSubscriptionName = $SubscriptionName -replace '[\\/:"*?<>|]', '_'
    $filePath = Join-Path -Path (Get-Location) -ChildPath "${safeSubscriptionName}_vnet_subnets_export.csv"

    try {
        $Data | Export-Csv -Path $filePath -NoTypeInformation -Encoding UTF8
        Write-Host "`n`u{2705} Exportacao concluida!" -ForegroundColor Green
        Write-Host "O arquivo foi salvo como '$filePath'."
    }
    catch {
        Write-Error "Ocorreu um erro ao salvar o arquivo CSV: $_"
    }
}

# --- EXECUCAO PRINCIPAL DO SCRIPT ---

try {
    Initialize-AzureEnvironment
    $selectedSubscription = Select-AzureSubscription
    $vnetData = Get-VNetDetails -SubscriptionName $selectedSubscription.Name
    Export-DataToCsv -Data $vnetData -SubscriptionName $selectedSubscription.Name
}
catch {
    # Este bloco agora so sera acionado por erros inesperados apos a verificacao do modulo.
    Write-Error "Ocorreu um erro inesperado durante a execucao do script: $_"
}
finally {
    Write-Host "`nScript finalizado." -ForegroundColor DarkGray
}
