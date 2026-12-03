<#
.SYNOPSIS
  Demarrage local de Chantier SANS Docker : SQL Server installe sur le poste + API + back-office web + mobile.
.DESCRIPTION
  Docker n'est pas utilise ici : il sert uniquement a construire et tester les images avant la production
  (scripts/preprod.ps1, docs/exploitation/images-preprod.md, ADR 0022).
  Sans option : verifie le serveur SQL local et cree la base si elle manque.
  -Api     base + API (http://localhost:8195, Seed:Demo=true : comptes de demonstration *.dev).
  -Web     base + API + back-office web (http://localhost:3600).
  -All     equivalent de -Web.
  -Mobile  base + API, puis lance l'application Flutter au premier plan sur l'emulateur ou le telephone.
  -Phone   avec -Mobile : telephone reel (adb reverse tcp:8195, API_BASE_URL=http://localhost:8195/api/v1).
  -Status  affiche l'etat de la base, de l'API et du web, sans rien demarrer.
  -Down    arrete le web et l'API lances par ce script (le service SQL Server reste actif, donnees conservees).
  -Reset   supprime la base locale (perte des donnees locales) : demande une confirmation.
  Connexion SQL : authentification Windows (aucun mot de passe). La chaine est passee a l'API par variable
  d'environnement et enregistree dans les user-secrets (pour `dotnet run`, l'IDE et `dotnet ef`).
  Cle JWT de developpement : creee dans les user-secrets si absente (jamais affichee). Journaux et PID : .dev/.
.PARAMETER ApiUrl
  URL de l'API vue par l'application mobile (--dart-define=API_BASE_URL), par exemple http://192.168.1.6:8195/api/v1
  pour un telephone en Wi-Fi. Si l'hote n'est ni localhost ni 10.0.2.2, l'API ecoute sur toutes les interfaces
  (0.0.0.0) quand ce script la demarre : autoriser le port 8195 dans le pare-feu Windows. Sans cette option : emulateur
  (10.0.2.2), ou telephone USB detecte automatiquement (adb reverse + localhost).
.PARAMETER SqlServer
  Instance SQL Server. Defaut : variable CHANTIER_SQL_SERVER, sinon localhost.
  Exemples : localhost, .\SQLEXPRESS, (localdb)\MSSQLLocalDB
.PARAMETER Database
  Nom de la base (defaut : ChantierDev).
.PARAMETER DeviceId
  Identifiant de l'appareil pour `flutter run -d` (liste : `flutter devices`). Sans valeur : Flutter choisit.
.EXAMPLE
  powershell -File scripts/dev.ps1 -All
.EXAMPLE
  powershell -File scripts/dev.ps1 -Mobile -Phone
#>
[CmdletBinding()]
param(
    [switch]$Api,
    [switch]$Web,
    [switch]$All,
    [switch]$Mobile,
    [switch]$Phone,
    [switch]$Status,
    [switch]$Down,
    [switch]$Reset,
    [string]$SqlServer = $(if ($env:CHANTIER_SQL_SERVER) { $env:CHANTIER_SQL_SERVER } else { 'localhost' }),
    [ValidatePattern('^[A-Za-z0-9_]+$')]
    [string]$Database = 'ChantierDev',
    [string]$DeviceId,
    [string]$ApiUrl
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$devDir = Join-Path $root '.dev'
$apiProject = Join-Path $root 'chantier-backend\WebApi\Chantier.WebApi'
$webDir = Join-Path $root 'chantier-frontend'
$mobileDir = Join-Path $root 'chantier-mobile'
$apiPort = 8195
$webPort = 3600
$connectionString = "Server=$SqlServer;Database=$Database;Integrated Security=True;TrustServerCertificate=True"

function Open-Sql {
    param([string]$Catalog = 'master')
    $c = New-Object System.Data.SqlClient.SqlConnection("Server=$SqlServer;Database=$Catalog;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=15")
    $c.Open()
    return $c
}

function Invoke-Sql {
    param([System.Data.SqlClient.SqlConnection]$Connection, [string]$Query)
    $cmd = $Connection.CreateCommand()
    $cmd.CommandText = $Query
    $cmd.CommandTimeout = 120
    return $cmd.ExecuteScalar()
}

function Test-Url {
    param([string]$Url)
    try {
        $r = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 3
        return ($r.StatusCode -ge 200 -and $r.StatusCode -lt 500)
    } catch {
        # Un 4xx/5xx prouve que le serveur repond ; seule l'absence de reponse compte.
        if ($_.Exception.Response) { return $true }
        return $false
    }
}

function Wait-Url {
    param([string]$Url, [int]$TimeoutSeconds, [string]$Label, [string]$LogFile)
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-Url $Url) { return }
        Start-Sleep -Seconds 2
    }
    throw "$Label ne repond pas apres $TimeoutSeconds s ($Url). Journal : $LogFile"
}

function Stop-Tracked {
    param([string]$Name)
    $pidFile = Join-Path $devDir "$Name.pid"
    if (-not (Test-Path $pidFile)) { return }
    $procId = (Get-Content $pidFile -Raw).Trim()
    if ($procId -match '^\d+$' -and (Get-Process -Id ([int]$procId) -ErrorAction SilentlyContinue)) {
        # /T : arrete aussi les processus enfants (dotnet run, npx -> node).
        & taskkill /PID $procId /T /F | Out-Null
        Write-Host "$Name arrete (PID $procId)."
    }
    Remove-Item $pidFile -Force
}

function Get-Adb {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($base in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA 'Android\Sdk'))) {
        if ($base) {
            $candidate = Join-Path $base 'platform-tools\adb.exe'
            if (Test-Path $candidate) { return $candidate }
        }
    }
    return $null
}

# Vrai telephone branche (adb liste "device" et pas "emulator-...") : l'emulateur garde 10.0.2.2.
function Test-RealDevice {
    $adb = Get-Adb
    if (-not $adb) { return $false }
    $lines = & $adb devices 2>$null | Select-Object -Skip 1
    return [bool]($lines | Where-Object { $_ -match '\sdevice$' -and $_ -notmatch '^emulator-' })
}

# --- Arret, remise a zero, etat -----------------------------------------------------------------------------

if ($Reset) {
    $answer = Read-Host "Supprimer la base locale $Database sur $SqlServer ? (oui/non)"
    if ($answer -ne 'oui') { Write-Host 'Annule.'; return }
    Stop-Tracked 'web'
    Stop-Tracked 'api'
    $sql = Open-Sql
    try {
        Invoke-Sql $sql "IF DB_ID(N'$Database') IS NOT NULL BEGIN ALTER DATABASE [$Database] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$Database]; END" | Out-Null
    } finally { $sql.Close() }
    Write-Host "Base $Database supprimee."
    return
}

if ($Down) {
    Stop-Tracked 'web'
    Stop-Tracked 'api'
    return
}

if ($Status) {
    try {
        $sql = Open-Sql
        try { $exists = Invoke-Sql $sql "SELECT COUNT(*) FROM sys.databases WHERE name = N'$Database'" } finally { $sql.Close() }
        $db = if ($exists -eq 1) { "prete ($SqlServer, $Database)" } else { "serveur $SqlServer en ligne, base $Database absente" }
    } catch { $db = "serveur $SqlServer injoignable" }
    Write-Host "Base  : $db"
    Write-Host ("API   : " + $(if (Test-Url "http://localhost:$apiPort/health/live") { "en ligne (http://localhost:$apiPort)" } else { 'arretee' }))
    Write-Host ("Web   : " + $(if (Test-Url "http://localhost:$webPort") { "en ligne (http://localhost:$webPort)" } else { 'arrete' }))
    return
}

# --- Base de donnees (SQL Server du poste) ------------------------------------------------------------------

try {
    $sql = Open-Sql
} catch {
    throw "SQL Server injoignable ($SqlServer). Demarrer le service (PowerShell administrateur : Start-Service MSSQLSERVER) ou choisir une autre instance avec -SqlServer. Detail : $($_.Exception.Message)"
}
try {
    if ((Invoke-Sql $sql "SELECT COUNT(*) FROM sys.databases WHERE name = N'$Database'") -eq 0) {
        # Meme interclassement et meme niveau de compatibilite que SQL Server 2022 en production (ADR 0022).
        # READ_COMMITTED_SNAPSHOT : ce qu'EF Core active quand il cree lui-meme la base.
        Invoke-Sql $sql "CREATE DATABASE [$Database] COLLATE SQL_Latin1_General_CP1_CI_AS" | Out-Null
        if ([int](Invoke-Sql $sql "SELECT CAST(SERVERPROPERTY('ProductMajorVersion') AS int)") -ge 16) {
            Invoke-Sql $sql "ALTER DATABASE [$Database] SET COMPATIBILITY_LEVEL = 160" | Out-Null
        }
        Invoke-Sql $sql "ALTER DATABASE [$Database] SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE" | Out-Null
        Write-Host "Base $Database creee sur $SqlServer."
    }
} finally { $sql.Close() }
Write-Host "Base prete : $SqlServer, $Database (authentification Windows)."

$startApi = $Api -or $Web -or $All -or $Mobile
$startWeb = $Web -or $All

# La chaine est aussi enregistree dans les user-secrets (aucun mot de passe) pour `dotnet run`, l'IDE et `dotnet ef`.
# Remplacee seulement si absente ou si elle vise encore l'ancienne base Docker (port 14335).
$secrets = (& dotnet user-secrets list --project $apiProject 2>$null) -join "`n"
if ($secrets -notmatch '(?m)^ConnectionStrings:ChantierDb\s*=' -or $secrets -match '(?m)^ConnectionStrings:ChantierDb\s*=.*14335') {
    & dotnet user-secrets set 'ConnectionStrings:ChantierDb' $connectionString --project $apiProject | Out-Null
    Write-Host 'Chaine de connexion locale enregistree dans les user-secrets.'
}

if (-not $startApi) {
    Write-Host 'Pour tout demarrer : scripts/dev.ps1 -All (base, API, web) ou -Mobile.'
    return
}

New-Item -ItemType Directory -Force -Path $devDir | Out-Null

# --- API (Seed:Demo=true) -----------------------------------------------------------------------------------

if (Test-Url "http://localhost:$apiPort/health/live") {
    Write-Host "API deja en ligne sur http://localhost:$apiPort (non relancee). -Down puis relancer pour la redemarrer."
} else {
    # Cle JWT de developpement : creee une fois dans les user-secrets (jamais affichee), sauf si deja fournie.
    if (-not $env:JwtSettings__Key -and $secrets -notmatch '(?m)^JwtSettings:Key\s*=') {
        $bytes = New-Object byte[] 48
        [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
        & dotnet user-secrets set 'JwtSettings:Key' ([Convert]::ToBase64String($bytes)) --project $apiProject | Out-Null
        Write-Host 'Cle JWT de developpement creee dans les user-secrets (non affichee).'
    }

    $previousConnection = $env:ConnectionStrings__ChantierDb
    $env:ASPNETCORE_ENVIRONMENT = 'Development'
    $env:Seed__Demo = 'true'
    $env:ConnectionStrings__ChantierDb = $connectionString

    # Ecoute sur toutes les interfaces seulement si le mobile vise une adresse du reseau local (-ApiUrl).
    $listenHost = 'localhost'
    if ($ApiUrl -and (([uri]$ApiUrl).Host -notin @('localhost', '127.0.0.1', '10.0.2.2'))) {
        $listenHost = '0.0.0.0'
        Write-Host "API a l'ecoute sur toutes les interfaces ($ApiUrl) : autoriser le port $apiPort dans le pare-feu Windows."
    }

    Write-Host 'Compilation et demarrage de l API...'
    $apiLog = Join-Path $devDir 'api.log'
    $apiProc = Start-Process -FilePath 'dotnet' -PassThru -WindowStyle Hidden `
        -ArgumentList @('run', '--project', "`"$apiProject`"", '--no-launch-profile', '--urls', "http://${listenHost}:$apiPort") `
        -RedirectStandardOutput $apiLog -RedirectStandardError (Join-Path $devDir 'api.err.log')
    Set-Content -Path (Join-Path $devDir 'api.pid') -Value $apiProc.Id

    # Variables retirees de ce processus : elles ne servaient qu'a l'enfant.
    Remove-Item Env:\Seed__Demo -ErrorAction SilentlyContinue
    $env:ConnectionStrings__ChantierDb = $previousConnection

    Wait-Url "http://localhost:$apiPort/health/ready" 180 'API' $apiLog
    Write-Host "API prete : http://localhost:$apiPort (Scalar : /scalar/v1). Journaux : .dev/api.log"
}

# --- Web ----------------------------------------------------------------------------------------------------

if ($startWeb) {
    if (Test-Url "http://localhost:$webPort") {
        Write-Host "Web deja en ligne sur http://localhost:$webPort (non relance)."
    } else {
        if (-not (Test-Path (Join-Path $webDir 'node_modules'))) {
            Write-Host 'Installation des dependances web (npm ci)...'
            Push-Location $webDir
            try { & npm ci; if ($LASTEXITCODE -ne 0) { throw "npm ci a echoue (code $LASTEXITCODE)." } } finally { Pop-Location }
        }
        $webLog = Join-Path $devDir 'web.log'
        $webProc = Start-Process -FilePath 'cmd.exe' -PassThru -WindowStyle Hidden -WorkingDirectory $webDir `
            -ArgumentList @('/c', 'npx nx serve chantier-back-office') `
            -RedirectStandardOutput $webLog -RedirectStandardError (Join-Path $devDir 'web.err.log')
        Set-Content -Path (Join-Path $devDir 'web.pid') -Value $webProc.Id
        Wait-Url "http://localhost:$webPort" 120 'Web' $webLog
        Write-Host "Web pret : http://localhost:$webPort. Journaux : .dev/web.log"
    }
}

# --- Mobile (au premier plan) -------------------------------------------------------------------------------

if ($Mobile) {
    $baseUrl = 'http://10.0.2.2:8195/api/v1'
    if ($ApiUrl) {
        $baseUrl = $ApiUrl
    } elseif ($Phone -or (-not $DeviceId -and (Test-RealDevice))) {
        $adb = Get-Adb
        if (-not $adb) { throw 'adb introuvable (installer les outils de plateforme Android ou definir ANDROID_HOME).' }
        & $adb reverse "tcp:$apiPort" "tcp:$apiPort"
        if ($LASTEXITCODE -ne 0) { throw 'adb reverse a echoue : telephone branche, debogage USB active et autorise ?' }
        $baseUrl = "http://localhost:$apiPort/api/v1"
    }
    $flutterArgs = @('run', "--dart-define=API_BASE_URL=$baseUrl")
    if ($DeviceId) { $flutterArgs += @('-d', $DeviceId) }
    Write-Host "Lancement de l'application : flutter $($flutterArgs -join ' ')"
    Push-Location $mobileDir
    try { & flutter @flutterArgs } finally { Pop-Location }
}

Write-Host ''
Write-Host 'Comptes de demonstration : voir docs/exploitation/demarrage-local.md (mot de passe : Seed:DemoPassword).'
