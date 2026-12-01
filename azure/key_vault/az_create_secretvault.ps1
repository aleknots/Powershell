<#
.SYNOPSIS
    Cria (ou atualiza, gerando nova versão) um segredo no Key Vault.
.DESCRIPTION
    Sem -Pass, a senha é pedida sem aparecer na tela (recomendado: não fica no histórico do PowerShell).
.EXAMPLE
    .\az_create_secretvault.ps1 -KeyVaultName 'kv-cliente-prd' -SecretName 'srv01-app' -ContentType 'user:appuser'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$KeyVaultName,
    [Parameter(Mandatory)] [string]$SecretName,
    [string]$ContentType,
    [string]$Pass
)
$ErrorActionPreference = 'Stop'

if ($Pass) {
    $secretValue = ConvertTo-SecureString $Pass -AsPlainText -Force
} else {
    $secretValue = Read-Host -AsSecureString "Valor do segredo '$SecretName'"
}

$secret = Set-AzKeyVaultSecret -VaultName $KeyVaultName -Name $SecretName -SecretValue $secretValue -ContentType $ContentType
Write-Host "Segredo '$($secret.Name)' gravado (versão $($secret.Version))." -ForegroundColor Green
