# Cree la cle de signature de l'APK de production. A lancer UNE SEULE FOIS, par le responsable :
#   powershell -File scripts/creer-cle-apk.ps1
# Cle : %USERPROFILE%\.chantier\chantier-release.jks ; reglages : chantier-mobile\android\key.properties
# (les deux hors depot). Cle perdue = plus aucune mise a jour possible sur les telephones.
$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot
$properties = Join-Path $root 'chantier-mobile\android\key.properties'
$dir = Join-Path $HOME '.chantier'
$keystore = Join-Path $dir 'chantier-release.jks'

if ((Test-Path $keystore) -or (Test-Path $properties)) {
    throw "Une cle existe deja ($keystore ou key.properties) : ne pas la remplacer."
}

$secure = Read-Host 'Mot de passe de la cle (8 caracteres minimum, sans accent ni espace)' -AsSecureString
$again = Read-Host 'Confirmer' -AsSecureString
$password = [System.Net.NetworkCredential]::new('', $secure).Password
if ($password -cne [System.Net.NetworkCredential]::new('', $again).Password) { throw 'Les deux saisies different.' }
if ($password -notmatch '^[\x21-\x7E]{8,}$') { throw 'Mot de passe refuse : 8 caracteres minimum, sans accent ni espace.' }

New-Item -ItemType Directory -Force $dir | Out-Null
$env:CHANTIER_KS_PASS = $password
try {
    keytool -genkeypair -keystore $keystore -storetype PKCS12 -alias chantier -keyalg RSA -keysize 4096 `
        -validity 10000 -dname 'CN=Chantier, C=DZ' -storepass:env CHANTIER_KS_PASS -keypass:env CHANTIER_KS_PASS
    if ($LASTEXITCODE -ne 0) { throw 'keytool a echoue.' }
}
finally {
    Remove-Item Env:CHANTIER_KS_PASS
}

# Format Java .properties : la barre oblique inverse se double.
$escaped = $password.Replace('\', '\\')
[IO.File]::WriteAllLines($properties, [string[]]@(
        "storeFile=$($keystore.Replace('\', '/'))",
        "storePassword=$escaped",
        'keyAlias=chantier',
        "keyPassword=$escaped"
    ), [Text.Encoding]::ASCII)

Write-Host "Cle creee : $keystore"
Write-Host 'Sauvegardez ce fichier ET le mot de passe hors de ce PC (cle USB, coffre de mots de passe).'
