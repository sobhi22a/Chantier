#!/usr/bin/env bash
# Deploie Chantier sur le serveur du reseau local, depuis le poste (Git Bash).
#   bash scripts/deploy-serveur.sh [deploy|etat|logs [service]|sauvegarde|retour <version>|mdp-admin]
# Connexion par cle SSH uniquement : aucun mot de passe dans ce depot.
# Deploie le dossier de travail (modifications non committees comprises), jamais les fichiers .env.
set -euo pipefail

HOST_IP=${CHANTIER_HOST:-192.168.1.6}
SERVER=${CHANTIER_USER:-home}@$HOST_IP
KEY=${CHANTIER_SSH_KEY:-$HOME/.ssh/chantier_deploy}
SSH=(ssh -i "$KEY" -o BatchMode=yes -o ConnectTimeout=10 "$SERVER")
ACTION=${1:-deploy}

cd "$(dirname "$0")/.."

case $ACTION in
  deploy)
    TAG=$(date +%Y%m%d-%H%M%S)
    REL=/opt/chantier/releases/$TAG
    echo "Commit $(git rev-parse --short HEAD), $(git status --porcelain | wc -l) fichier(s) non committe(s)."
    echo "== Envoi des sources ($TAG)"
    git ls-files -co --exclude-standard -- chantier-backend chantier-frontend deploy/serveur docker-compose.serveur.yml \
      | grep -vE '(^|/)\.env($|\.)' \
      | while IFS= read -r f; do [ -f "$f" ] && printf '%s\n' "$f"; done \
      | tar -czf - -T - \
      | "${SSH[@]}" "mkdir -p $REL && tar -xzf - -C $REL && sed -i 's/\r\$//' $REL/deploy/serveur/remote.sh"
    "${SSH[@]}" "bash $REL/deploy/serveur/remote.sh deploy $TAG $HOST_IP"
    ;;
  etat|logs|sauvegarde|retour)
    ARG=${2:-}
    [[ "$ARG" =~ ^[A-Za-z0-9_.-]*$ ]] || { echo "Argument invalide."; exit 2; }
    "${SSH[@]}" "bash /opt/chantier/releases/\$(cat /opt/chantier/current)/deploy/serveur/remote.sh $ACTION $ARG"
    ;;
  mdp-admin)
    tr -d '\r' < deploy/serveur/remote.sh \
      | "${SSH[@]}" 'cat > /opt/chantier/remote-admin.sh && bash /opt/chantier/remote-admin.sh mdp-admin; code=$?; rm -f /opt/chantier/remote-admin.sh; exit $code'
    ;;
  *)
    echo "Usage : bash scripts/deploy-serveur.sh [deploy|etat|logs [service]|sauvegarde|retour <version>|mdp-admin]"; exit 2
    ;;
esac
