<#
.SYNOPSIS
  Construit les images Docker de Chantier et les teste en local avant la production (ADR 0022).
.DESCRIPTION
  Sans option : construit les images (API, migrations, web), demarre la pile de pre-production
  (base SQL Server 2022 vierge, migrations, API en mode Production, web) et verifie qu'elle repond.
  -BuildOnly  construit les images sans rien demarrer.
  -Status     etat des conteneurs.
  -Down       arrete la pile (donnees conservees).
  -Reset      arrete la pile et supprime ses volumes (confirmation demandee).
  -Tag        etiquette des images (defaut : preprod).
  Secrets : .env.preprod (ignore par git), cree avec des valeurs aleatoires, jamais affiche.
  Le developpement quotidien se fait sans Docker : scripts/dev.ps1.
.EXAMPLE
  powershell -File scripts/preprod.ps1
.EXAMPLE
  powershell -File scripts/preprod.ps1 -BuildOnly -Tag 1.0.0
#>
[CmdletBinding()]
param(
    [switch]$BuildOnly,
    [switch]$Status,
    [switch]$Down,
    [switch]$Reset,
    [ValidatePattern('^[A-Za-z0-9_.-]+$')]
    [string]$Tag = 'preprod'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$compose = Join-Path $root 'docker-compose.preprod.yml'
$envFile = Join-Path $root '.env.preprod'

function Invoke-Compose {
    param([string[]]$ComposeArgs)
    & docker compose -f $compose --project-directory $root --env-file $envFile @ComposeArgs
    if ($LASTEXITCODE -ne 0) { throw "docker compose a echoue (code $LASTEXITCODE)." }
}

function New-Secret {
    param([int]$Bytes)
    $buffer = New-Object byte[] $Bytes
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($buffer)
    # Lettres et chiffres seulement : sans effet sur la chaine de connexion ni sur compose.
    return ([Convert]::ToBase64String($buffer) -replace '[+/=]', 'x')
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker est introuvable : installer et demarrer Docker Desktop.'
}

if (-not (Test-Path $envFile)) {
    # Prefixe : majuscule, minuscule, chiffre et symbole (regles SQL Server et Identity).
    $lines = @(
        "PREPROD_SA_PASSWORD=Aa1!$(New-Secret 24)",
        "PREPROD_JWT_KEY=$(New-Secret 48)",
        "PREPROD_ADMIN_PASSWORD=Aa1!$(New-Secret 18)"
    )
    [System.IO.File]::WriteAllLines($envFile, [string[]]$lines, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host '.env.preprod cree avec des secrets aleatoires (non affiches).'
}

$env:CHANTIER_TAG = $Tag

if ($Reset) {
    $answer = Read-Host 'Supprimer la pre-production locale et ses donnees ? (oui/non)'
    if ($answer -ne 'oui') { Write-Host 'Annule.'; return }
    Invoke-Compose @('down', '-v')
    return
}
if ($Down)   { Invoke-Compose @('down'); return }
if ($Status) { Invoke-Compose @('ps', '-a'); return }

Invoke-Compose @('build')
if ($BuildOnly) {
    Write-Host "Images construites : chantier-api:$Tag, chantier-migrations:$Tag, chantier-web:$Tag"
    return
}

Invoke-Compose @('up', '-d')

$port = if ($env:PREPROD_PORT) { $env:PREPROD_PORT } else { 8080 }
$url = "http://localhost:$port"

# 401 sur une route protegee : le web relaie bien vers l'API, qui repond.
$deadline = (Get-Date).AddMinutes(2)
$ready = $false
while (-not $ready -and (Get-Date) -lt $deadline) {
    try {
        Invoke-WebRequest -Uri "$url/api/v1/sites" -UseBasicParsing -TimeoutSec 5 | Out-Null
    } catch {
        if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 401) { $ready = $true }
    }
    if (-not $ready) { Start-Sleep -Seconds 3 }
}
if (-not $ready) {
    throw "L'API ne repond pas via $url. Journaux : docker compose -f docker-compose.preprod.yml --env-file .env.preprod logs api migrations"
}
Write-Host "Pre-production prete : $url"
Write-Host 'Compte : admin (mot de passe provisoire : PREPROD_ADMIN_PASSWORD dans .env.preprod).'
Write-Host 'Arreter : powershell -File scripts/preprod.ps1 -Down'
