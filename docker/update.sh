#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────
#  SpaceCorp // mise à jour de l'instance Guacamole
#
#  Usage :  ./update.sh             thème uniquement (git pull + jar + redémarrage)
#           ./update.sh --images    + sauvegarde de la base + mise à jour des images Docker
#           ./update.sh --no-pull   réinstalle le jar local sans git pull
#           ./update.sh --help
# ─────────────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
JAR_SRC="$REPO_DIR/spacecorp-theme.jar"
JAR_DST="$SCRIPT_DIR/guac-home/extensions/spacecorp-theme.jar"
BACKUP_DIR="$SCRIPT_DIR/backups"
URL="http://127.0.0.1:8080/"

UPDATE_IMAGES=0
GIT_PULL=1

c_blue=$'\e[38;2;79;140;255m'; c_green=$'\e[32m'; c_yellow=$'\e[33m'; c_red=$'\e[31m'; c_off=$'\e[0m'
step() { printf '\n%s>> %s%s\n' "$c_blue" "$1" "$c_off"; }
ok()   { printf '   %sOK%s  %s\n' "$c_green" "$c_off" "$1"; }
warn() { printf '   %s!!%s  %s\n' "$c_yellow" "$c_off" "$1"; }
die()  { printf '   %sKO%s  %s\n' "$c_red" "$c_off" "$1" >&2; exit 1; }

for arg in "$@"; do
    case "$arg" in
        --images)  UPDATE_IMAGES=1 ;;
        --no-pull) GIT_PULL=0 ;;
        -h|--help) sed -n '5,8p' "${BASH_SOURCE[0]}" | sed 's/^#  //'; exit 0 ;;
        *) die "Option inconnue : $arg (voir --help)" ;;
    esac
done

cd "$SCRIPT_DIR"

command -v docker >/dev/null || die "docker introuvable"
docker compose version >/dev/null 2>&1 || die "plugin docker compose introuvable"
[ -f .env ] || die ".env manquant dans $SCRIPT_DIR (voir README.md)"

# ── 1. Récupération des nouveautés ───────────────────────────────────
if [ "$GIT_PULL" -eq 1 ]; then
    step "Récupération du dépôt (git pull)"
    before=$(git -C "$REPO_DIR" rev-parse --short HEAD)
    git -C "$REPO_DIR" pull --ff-only || die "git pull impossible (modifs locales ?). Vérifie avec : git -C $REPO_DIR status"
    after=$(git -C "$REPO_DIR" rev-parse --short HEAD)
    if [ "$before" = "$after" ]; then ok "Déjà à jour ($after)"; else ok "$before → $after"; fi
fi

# ── 2. Thème ─────────────────────────────────────────────────────────
step "Installation du thème"
[ -f "$JAR_SRC" ] || die "$JAR_SRC introuvable"
mkdir -p "$(dirname "$JAR_DST")"
if [ -f "$JAR_DST" ] && cmp -s "$JAR_SRC" "$JAR_DST"; then
    ok "Thème inchangé"
    THEME_CHANGED=0
else
    install -m 644 "$JAR_SRC" "$JAR_DST"
    ok "spacecorp-theme.jar copié"
    THEME_CHANGED=1
fi

# ── 3. Images Docker (optionnel) ─────────────────────────────────────
if [ "$UPDATE_IMAGES" -eq 1 ]; then
    step "Sauvegarde de la base avant mise à jour"
    mkdir -p "$BACKUP_DIR"
    dump="$BACKUP_DIR/guacamole-$(date +%Y%m%d-%H%M%S).sql.gz"
    docker compose exec -T postgres pg_dump --clean --if-exists -U guacamole_user guacamole_db | gzip > "$dump"
    [ -s "$dump" ] || die "Sauvegarde vide, mise à jour annulée"
    ok "Sauvegarde : $dump"
    # Garde les 10 dernières sauvegardes
    ls -1t "$BACKUP_DIR"/guacamole-*.sql.gz 2>/dev/null | tail -n +11 | xargs -r rm -f --

    step "Téléchargement des images"
    docker compose pull
    docker compose up -d
    ok "Conteneurs recréés si une image a changé"
    docker image prune -f >/dev/null && ok "Anciennes images nettoyées"
elif [ "$THEME_CHANGED" -eq 1 ]; then
    step "Redémarrage de Guacamole"
    docker compose up -d --force-recreate guacamole
    ok "Conteneur guacamole recréé"
else
    step "Rien à redémarrer"
    ok "Aucun changement"
fi

# ── 4. Vérification ──────────────────────────────────────────────────
step "Vérification ($URL)"
for _ in $(seq 1 30); do
    code=$(curl -s -o /dev/null -w '%{http_code}' "$URL" || true)
    [ "$code" = "200" ] && break
    sleep 2
done
if [ "${code:-000}" = "200" ]; then
    ok "Guacamole répond (HTTP 200)"
    if docker compose logs --since 5m guacamole 2>/dev/null | grep -q 'SpaceCorp Theme'; then
        ok "Extension SpaceCorp chargée"
    fi
else
    warn "Guacamole ne répond pas encore (HTTP ${code:-000}). Regarde : docker compose logs -f guacamole"
    exit 1
fi

printf '\n%sTerminé.%s Pense au Ctrl+F5 dans le navigateur.\n' "$c_blue" "$c_off"
