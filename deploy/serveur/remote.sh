#!/usr/bin/env bash
# Execute SUR le serveur par scripts/deploy-serveur.sh. Seul mdp-admin affiche un mot de passe (le nouveau).
#   remote.sh deploy <tag> <ip> | retour <tag> | etat | logs [service] | sauvegarde | mdp-admin
set -euo pipefail

BASE=/opt/chantier
ENV_FILE=$BASE/.env
# Ports publies : doivent rester egaux a ceux de docker-compose.serveur.yml.
WEB_PORT=3805
API_PORT=8295
ACTION=${1:?action manquante}

current() { cat "$BASE/current" 2>/dev/null || true; }

compose() { # compose <tag> <args...>
  local tag=$1; shift
  CHANTIER_TAG=$tag docker compose -f "$BASE/releases/$tag/docker-compose.serveur.yml" \
    --project-directory "$BASE/releases/$tag" --env-file "$ENV_FILE" "$@"
}

init_secrets() { # init_secrets <ip>
  umask 077
  if [ ! -f "$ENV_FILE" ]; then
    # Prefixe Aa1! : regles de complexite SQL Server et Identity.
    {
      echo "SA_PASSWORD=Aa1!$(openssl rand -hex 16)"
      echo "JWT_KEY=$(openssl rand -hex 48)"
      echo "ADMIN_PASSWORD=Aa1!$(openssl rand -hex 8)"
      echo "DP_PASSWORD=$(openssl rand -hex 24)"
      echo "ALLOWED_HOSTS=$1;localhost"
      echo "CASH_ALLOW_OPENING=false"
    } > "$ENV_FILE"
    echo ".env cree sur le serveur (secrets aleatoires)."
  fi
  local certs=$BASE/certs
  mkdir -p "$certs"; chmod 700 "$certs"
  if [ ! -f "$certs/tls.crt" ]; then
    openssl req -x509 -newkey rsa:3072 -nodes -days 825 -subj "/CN=$1" \
      -addext "subjectAltName=IP:$1" -addext "extendedKeyUsage=serverAuth" \
      -keyout "$certs/tls.key" -out "$certs/tls.crt" 2>/dev/null
    chmod 644 "$certs/tls.crt"
    echo "Certificat HTTPS auto-signe cree pour $1."
  fi
  if [ ! -f "$certs/dp.pfx" ]; then
    local pass; pass=$(grep '^DP_PASSWORD=' "$ENV_FILE" | cut -d= -f2-)
    openssl req -x509 -newkey rsa:3072 -nodes -days 3650 -subj "/CN=chantier-dataprotection" \
      -keyout "$certs/dp.key" -out "$certs/dp.crt" 2>/dev/null
    DP_PASS=$pass openssl pkcs12 -export -inkey "$certs/dp.key" -in "$certs/dp.crt" -out "$certs/dp.pfx" -passout env:DP_PASS
    rm -f "$certs/dp.key" "$certs/dp.crt"
    # Lu par l'utilisateur non root du conteneur ; le dossier parent reste en 700.
    chmod 644 "$certs/dp.pfx"
    echo "Certificat des cles de protection cree."
  fi
}

backup() { # backup <tag du compose> <nom>
  compose "$1" up -d --wait db >/dev/null
  mkdir -p "$BASE/backups"; chmod 700 "$BASE/backups"
  local file=chantier-$2.bak
  compose "$1" exec -T db bash -c 'mkdir -p /var/opt/mssql/backup && /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -b -Q "IF DB_ID(N'\''Chantier'\'') IS NOT NULL BEGIN BACKUP DATABASE [Chantier] TO DISK=N'\''/var/opt/mssql/backup/'"$file"\'' WITH CHECKSUM, INIT; RESTORE VERIFYONLY FROM DISK=N'\''/var/opt/mssql/backup/'"$file"\'' WITH CHECKSUM; END"'
  if compose "$1" exec -T db test -f "/var/opt/mssql/backup/$file"; then
    compose "$1" cp "db:/var/opt/mssql/backup/$file" "$BASE/backups/$file" >/dev/null
    compose "$1" exec -T db rm -f "/var/opt/mssql/backup/$file"
    echo "Sauvegarde : $BASE/backups/$file"
    ls -1t "$BASE"/backups/*.bak | tail -n +11 | xargs -r rm -f
  fi
}

check() { # check <tag>
  local code=000
  for _ in $(seq 1 40); do
    # 401 sur une route protegee : le web relaie vers l'API, qui repond.
    code=$(curl -ks -o /dev/null -w '%{http_code}' "https://localhost:$WEB_PORT/api/v1/sites" || true)
    [ "$code" = 401 ] && break
    sleep 3
  done
  local web api
  web=$(curl -ks -o /dev/null -w '%{http_code}' "https://localhost:$WEB_PORT/" || true)
  api=$(curl -ks -o /dev/null -w '%{http_code}' "https://localhost:$API_PORT/api/v1/sites" || true)
  echo "Controle : web=$web api(via web)=$code api(directe)=$api (attendu 200, 401, 401)"
  if [ "$code" != 401 ] || [ "$web" != 200 ] || [ "$api" != 401 ]; then
    compose "$1" logs --tail 40 api web
    return 1
  fi
}

case $ACTION in
  deploy)
    TAG=${2:?tag}; IP=${3:?ip}
    PREVIOUS=$(current)
    init_secrets "$IP"
    echo "== Construction des images ($TAG)"
    # Une version jamais construite ne doit pas rester parmi les versions de retour.
    compose "$TAG" build --quiet || { rm -rf "${BASE:?}/releases/$TAG"; exit 1; }
    echo "== Base et sauvegarde"
    compose "$TAG" up -d --wait db >/dev/null
    [ -n "$PREVIOUS" ] && backup "$TAG" "avant-$TAG"
    echo "== Migrations"
    compose "$TAG" run --rm migrations
    echo "== Demarrage"
    compose "$TAG" up -d --no-build api web
    if ! check "$TAG"; then
      [ -n "$PREVIOUS" ] && echo "ECHEC. Revenir en arriere : bash scripts/deploy-serveur.sh retour $PREVIOUS"
      exit 1
    fi
    [ -n "$PREVIOUS" ] && echo "$PREVIOUS" > "$BASE/previous"
    echo "$TAG" > "$BASE/current"
    # Garde les 3 dernieres versions (sources et images).
    ls -1 "$BASE/releases" | sort -r | tail -n +4 | while read -r old; do
      rm -rf "${BASE:?}/releases/$old"
      docker image rm "chantier-api:$old" "chantier-web:$old" "chantier-migrations:$old" >/dev/null 2>&1 || true
    done
    docker builder prune -f --filter until=168h >/dev/null 2>&1 || true
    echo "Version $TAG en ligne : web https://$IP:$WEB_PORT  API https://$IP:$API_PORT"
    ;;
  retour)
    TAG=${2:?tag}
    [ -d "$BASE/releases/$TAG" ] || { echo "Version inconnue : $TAG"; ls -1 "$BASE/releases"; exit 1; }
    # La base n'est pas redescendue : si le schema est incompatible, restaurer la sauvegarde avant-<version>.
    compose "$TAG" up -d --no-build api web
    check "$TAG"
    echo "$TAG" > "$BASE/current"
    echo "Retour sur $TAG effectue."
    ;;
  etat)
    echo "Version en ligne : $(current)"
    echo "Versions disponibles : $(ls -1 "$BASE/releases" 2>/dev/null | tr '\n' ' ')"
    [ -n "$(current)" ] && compose "$(current)" ps -a
    ls -1t "$BASE"/backups 2>/dev/null | head -5
    df -h "$BASE" | tail -1
    ;;
  logs)
    compose "$(current)" logs --tail 80 ${2:-api web}
    ;;
  sauvegarde)
    backup "$(current)" "manuelle-$(date +%Y%m%d-%H%M)"
    ;;
  mdp-admin)
    # Mot de passe oublie : nouveau mot de passe provisoire pour admin, a changer a la connexion.
    backup "$(current)" "avant-mdp-$(date +%Y%m%d-%H%M%S)"
    NEW="Chantier-$(shuf -i 100000-999999 -n 1 --random-source=/dev/urandom)"
    # Format de hachage ASP.NET Identity v3 (PBKDF2-HMAC-SHA512, 100000 iterations).
    HASH=$(NEW="$NEW" python3 -c '
import os,struct,hashlib,base64
salt=os.urandom(16)
key=hashlib.pbkdf2_hmac("sha512",os.environ["NEW"].encode(),salt,100000,32)
print(base64.b64encode(b"\x01"+struct.pack(">III",2,100000,16)+salt+key).decode())')
    STAMP=$(openssl rand -hex 16 | tr a-f A-F)
    docker exec -i chantier-db-1 bash -c '/opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -d Chantier -b -i /dev/stdin' >/dev/null <<SQL
SET QUOTED_IDENTIFIER ON;
UPDATE dbo.Users SET PasswordHash=N'$HASH', SecurityStamp=N'$STAMP', ConcurrencyStamp=CONVERT(nvarchar(36),NEWID()), MustChangePassword=1, AccessFailedCount=0, LockoutEnd=NULL WHERE UserName=N'admin';
IF @@ROWCOUNT <> 1 THROW 50000, 'Compte admin introuvable', 1;
SQL
    sed -i "s|^ADMIN_PASSWORD=.*|ADMIN_PASSWORD=$NEW|" "$ENV_FILE"
    echo "Utilisateur : admin"
    echo "Mot de passe provisoire : $NEW"
    ;;
  *)
    echo "Action inconnue : $ACTION"; exit 2
    ;;
esac
