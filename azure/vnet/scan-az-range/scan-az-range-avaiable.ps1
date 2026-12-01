<#
.SYNOPSIS
    A universal and robust version that analyzes an Azure subscription to find available CIDR blocks
    of a specific size and exports the result to a CSV file. Includes a diagnostic step.
.PARAMETER SupernetCidr
    The main IP block (supernet) to be analyzed. Example: "10.100.0.0/16".
.PARAMETER DesiredPrefix
    The desired CIDR prefix size for new clients. Example: 24 (for a /24).

.NOTES
    Autor: Aleon Chagas
    Versao: 1.5
    Compatibilidade: PowerShell 5.1 e PowerShell 7+.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$SupernetCidr,

    [Parameter(Mandatory=$true)]
    [int]$DesiredPrefix
)

# --- Etapa 1: Preparação do Ambiente ---
Write-Host "--- Etapa 1: Verificando o ambiente PowerShell ---" -ForegroundColor Cyan
if (-not (Get-Module -ListAvailable -Name Az)) {
    Write-Error "O módulo 'Az' do PowerShell não foi encontrado."
    Write-Host "Execute: Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force" -ForegroundColor Cyan
    return
}

# Limpa qualquer sessão de login antiga para forçar uma nova autenticação
try {
    Write-Host "A limpar sessões de login antigas do Azure..."
    Disconnect-AzAccount -ErrorAction SilentlyContinue
} catch {}

Write-Host "A importar o módulo Az. Isto pode demorar um momento..."
Import-Module -Name Az -ErrorAction SilentlyContinue

# --- Etapa 2: Funções Auxiliares Universais ---
function Convert-ToUInt32 {
    param($ip)
    try {
        $bytes = ([System.Net.IPAddress]$ip).GetAddressBytes()
        if ([System.BitConverter]::IsLittleEndian) { [System.Array]::Reverse($bytes) }
        return [System.BitConverter]::ToUInt32($bytes, 0)
    } catch { return $null }
}
function Convert-ToIpAddress {
    param([UInt32]$number)
    $bytes = [System.BitConverter]::GetBytes($number)
    if ([System.BitConverter]::IsLittleEndian) { [System.Array]::Reverse($bytes) }
    return ([System.Net.IPAddress]$bytes).IPAddressToString
}
function Test-CidrOverlap {
    param($cidr1, $cidr2)
    try {
        $ip1, $mask1 = $cidr1.Split('/'); [void][System.Net.IPAddress]::Parse($ip1)
        $ip2, $mask2 = $cidr2.Split('/'); [void][System.Net.IPAddress]::Parse($ip2)
        $start1 = (Convert-ToUInt32 $ip1) -band (-1L -shl (32 - $mask1)); $end1 = $start1 + ([math]::Pow(2, (32 - $mask1))) - 1
        $start2 = (Convert-ToUInt32 $ip2) -band (-1L -shl (32 - $mask2)); $end2 = $start2 + ([math]::Pow(2, (32 - $mask2))) - 1
        return ($start1 -le $end2) -and ($start2 -le $end1)
    } catch { return $false }
}

# --- Etapa 3: Conexão e Definição de Contexto ---
Write-Host "`n--- Etapa 2: A ligar ao Azure ---" -ForegroundColor Cyan
Connect-AzAccount

$currentContext = Get-AzContext
if (-not $currentContext) {
    Write-Error "Não foi possível obter um contexto de login do Azure. Tente novamente."; return
}
$subscriptionName = $currentContext.Subscription.Name
Write-Host "`nA analisar a subscrição '$subscriptionName'..." -ForegroundColor Green

# --- Etapa 4: Lógica de Análise ---
Write-Host "`n--- Etapa 3: Análise dos IPs ---" -ForegroundColor Cyan
$allUsedRanges = Get-AzVirtualNetwork -DefaultProfile $currentContext | Where-Object { $_.AddressSpace -and $_.AddressSpace.AddressPrefixes } | ForEach-Object { $_.AddressSpace.AddressPrefixes } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }

# --- BLOCO DE DIAGNÓSTICO ---
Write-Host "`n-------------------- INFORMAÇÃO DE DIAGNÓSTICO --------------------" -ForegroundColor Magenta
Write-Host "A analisar a Super-rede: $SupernetCidr"
Write-Host "Foram encontrados $($allUsedRanges.Count) ranges de VNet na subscrição '$subscriptionName'."
if ($allUsedRanges.Count -gt 0) {
    Write-Host "A listar todos os ranges encontrados:"
    $allUsedRanges | ForEach-Object { Write-Host "- $_" }
}
Write-Host "-----------------------------------------------------------------`n"
# --- FIM DO BLOCO DE DIAGNÓSTICO ---

# Filtra os ranges em uso para incluir apenas aqueles que estão dentro da Super-rede especificada
$usedRangesWithinSupernet = $allUsedRanges | Where-Object { Test-CidrOverlap -cidr1 $_ -cidr2 $SupernetCidr }

Write-Host "Foram encontradas $($usedRangesWithinSupernet.Count) VNet(s) com ranges dentro de '$SupernetCidr'."
Write-Host "A gerar e testar todos os blocos '/$DesiredPrefix' possíveis. Isto pode demorar um momento..."

$ipSuper, $maskSuper = $SupernetCidr.Split('/')
$supernetStart = (Convert-ToUInt32 $ipSuper) -band (-1L -shl (32-$maskSuper))
$supernetEnd = $supernetStart + [math]::Pow(2, (32-$maskSuper)) - 1
$blockSize = [math]::Pow(2, (32 - $DesiredPrefix))
$potentialBlocks = @()
for ($i = $supernetStart; $i -lt $supernetEnd; $i += $blockSize) {
    $potentialBlocks += "$(Convert-ToIpAddress $i)/$DesiredPrefix"
}

$availableClientBlocks = [System.Collections.Generic.List[object]]::new()
foreach ($potentialCidr in $potentialBlocks) {
    $isOverlapping = $false
    foreach ($usedCidr in $usedRangesWithinSupernet) {
        if (Test-CidrOverlap -cidr1 $potentialCidr -cidr2 $usedCidr) {
            $isOverlapping = $true; break
        }
    }
    if (-not $isOverlapping) {
        $availableClientBlocks.Add([PSCustomObject]@{"Available Block" = $potentialCidr; "Total Hosts" = $blockSize})
    }
}

# --- Etapa 5: Exibição e Exportação dos Resultados ---
Write-Host "`n--- Etapa 4: Resultados ---" -ForegroundColor Cyan
if ($availableClientBlocks.Count -eq 0) {
    Write-Host "`nNenhum bloco '/$DesiredPrefix' livre foi encontrado dentro de '$SupernetCidr'." -ForegroundColor Yellow
} else {
    $safeSupernet = $SupernetCidr.Replace('/', '_')
    $csvPath = "./available_ips_${safeSupernet}_for_prefix_${DesiredPrefix}.csv"
    
    Write-Host "`n✅ Sucesso! Foram encontrados $($availableClientBlocks.Count) blocos '/$DesiredPrefix' disponíveis." -ForegroundColor Green
    
    $availableClientBlocks | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
    Write-Host "`nOs resultados foram salvos no ficheiro CSV:" -ForegroundColor Green
    Write-Host $csvPath -ForegroundColor Cyan

    Write-Host "`nAmostra dos resultados:"
    $availableClientBlocks | Select-Object -First 15 | Format-Table -AutoSize
}
