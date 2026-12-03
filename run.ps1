<#
.SYNOPSIS
  Lance l'application Chantier en local, sans Docker : SQL Server du poste + API + back-office web (+ mobile en option).
.DESCRIPTION
  Raccourci vers scripts/dev.ps1 (la logique reste la-bas).
  Sans option : base + API + web + application mobile Flutter (emulateur), puis ouvre le navigateur sur http://localhost:3600.
  -Phone   telephone reel branche en USB (au lieu de l'emulateur). Detecte automatiquement si un telephone est branche.
  -ApiUrl  URL de l'API pour le mobile, ex. http://192.168.1.6:8195/api/v1 (telephone en Wi-Fi ; l'API ecoute alors sur
           toutes les interfaces, port 8195 a autoriser dans le pare-feu Windows). Sans cette option : USB (adb reverse).
  -NoMobile  ne lance pas l'application mobile (base + API + web seulement).
  -Mobile  conserve pour compatibilite (le mobile est lance par defaut).
  -Stop    arrete web et API (SQL Server reste actif, donnees conservees).
  -Status  affiche l'etat sans rien demarrer.
  -NoBrowser  n'ouvre pas le navigateur.
  Prerequis : SQL Server installe sur le poste, .NET SDK, Node.js, et Flutter pour -Mobile.
  Docker sert uniquement aux images de pre-production : scripts/preprod.ps1.
  Comptes de demonstration : admin.dev, conducteur.dev, chef.dev, equipe.dev (mot de passe :
  chantier-backend/WebApi/Chantier.WebApi/appsettings.Development.json).
.EXAMPLE
  .\run.ps1
.EXAMPLE
  .\run.ps1 -Mobile -Phone
.EXAMPLE
  .\run.ps1 -ApiUrl http://192.168.1.6:8195/api/v1
.EXAMPLE
  .\run.ps1 -Stop
#>
[CmdletBinding()]
param(
    [switch]$Mobile,
    [switch]$Phone,
    [switch]$NoMobile,
    [switch]$Stop,
    [switch]$Status,
    [switch]$NoBrowser,
    [string]$ApiUrl
)

$ErrorActionPreference = 'Stop'
$dev = Join-Path $PSScriptRoot 'scripts\dev.ps1'

if ($Stop)   { & $dev -Down;   return }
if ($Status) { & $dev -Status; return }

# URL de l'API pour le mobile (ex. http://192.168.1.6:8195/api/v1) : transmise aussi au demarrage de l'API.
$urlArgs = @{}
if ($ApiUrl) { $urlArgs.ApiUrl = $ApiUrl }

& $dev -All @urlArgs

Write-Host ''
Write-Host 'Web  : http://localhost:3600'
Write-Host 'API  : http://localhost:8195'
Write-Host 'Comptes : admin.dev, conducteur.dev, chef.dev, equipe.dev'
Write-Host 'Arreter : .\run.ps1 -Stop'

if (-not $NoBrowser) { Start-Process 'http://localhost:3600' }

if (-not $NoMobile) {
    # Au premier plan : Ctrl+C pour quitter Flutter (web et API restent actifs).
    if ($Phone) { & $dev -Mobile -Phone @urlArgs } else { & $dev -Mobile @urlArgs }
}
