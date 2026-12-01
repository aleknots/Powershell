<#
.SYNOPSIS
    Cria segredos em lote no Azure Key Vault a partir de um arquivo texto separado por "|".
.DESCRIPTION
    Cada linha: KEYVAULT|NOME_DO_SEGREDO|CONTENT_TYPE|VALOR
    O separador é "|" porque as senhas podem ter ";". Linhas vazias e começadas com # são ignoradas.
    Exemplo de arquivo (keys.txt):
        # KEYVAULT|SEGREDO|CONTENT_TYPE|VALOR
        kv-cliente-prd|srv01-app-appuser|user:appuser|S3nh@Exemplo
        kv-cliente-prd|srv01-db-dbuser|user:dbuser|0utr@Senha
    O arquivo tem senhas em texto puro: guarde fora do Git e apague depois de usar.
.EXAMPLE
    .\az_create_secretvault_lote.ps1 -PathFile .\keys.txt
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [ValidateScript({ Test-Path $_ -PathType Leaf })] [string]$PathFile
)
$ErrorActionPreference = 'Stop'

$ok = 0
Get-Content -Path $PathFile | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') } | ForEach-Object {
    $col = $_.Split('|', 4)
    if ($col.Count -lt 4) { Write-Warning "Linha ignorada (esperado 4 colunas): $($col[0])|$($col[1])"; return }
    $secretValue = ConvertTo-SecureString $col[3] -AsPlainText -Force
    Set-AzKeyVaultSecret -VaultName $col[0] -Name $col[1] -SecretValue $secretValue -ContentType $col[2] | Out-Null
    Write-Host "OK  $($col[0]) / $($col[1])"
    $ok++
}
Write-Host "$ok segredo(s) gravado(s)." -ForegroundColor Green
