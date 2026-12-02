#!/bin/bash
# update.sh — pull the latest Lite images and recreate the stack.
#
# Payoff of the two-directory split: this NEVER touches ./sqlite_data,
# ./backup_data, ./capture_data, or .env. Only the images get swapped.
#
# Usage (from the install dir):
#   ./update.sh                 # pull :latest and recreate
#   ./update.sh 1.5.290         # pin to a specific version (writes IMAGE_TAG into .env)
#   ./update.sh --refresh       # also refresh compose file / update-mndp.sh from GitHub
set -euo pipefail

cd "$(dirname "$0")"

REPO="cluangar/mt-centrallog-lite"
BRANCH="${MT_LITE_BRANCH:-main}"
BASE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'
say()  { echo -e "${CYAN}==>${NC} $*"; }
ok()   { echo -e "${GREEN}✓${NC}  $*"; }
warn() { echo -e "${YELLOW}!${NC}  $*"; }
die()  { echo -e "${RED}✗${NC}  $*" >&2; exit 1; }

[ -f .env ] || die ".env not found. Run this from the install dir (default: ~/mt-centrallog-lite)."

REFRESH=false
VERSION=""
for arg in "$@"; do
  case "$arg" in
    --refresh) REFRESH=true ;;
    -*) die "Unknown flag: $arg" ;;
    *) VERSION="$arg" ;;
  esac
done

# ── Pin an explicit version (writes IMAGE_TAG to .env) ────────────────────
if [ -n "$VERSION" ]; then
  if ! echo "$VERSION" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$'; then
    die "Version '$VERSION' does not look like X.Y.Z."
  fi
  if grep -qE '^IMAGE_TAG=' .env; then
    sed -i "s|^IMAGE_TAG=.*|IMAGE_TAG=${VERSION}|" .env
  else
    echo "IMAGE_TAG=${VERSION}" >> .env
  fi
  say "Pinned IMAGE_TAG=${VERSION} in .env"
fi

# ── Optionally refresh the compose file + helper scripts ─────────────────
if $REFRESH; then
  say "Refreshing docker-compose.yml + update-mndp.sh from ${BASE_URL}"
  for file in docker-compose.yml update-mndp.sh; do
    curl -fsSL "${BASE_URL}/${file}" -o "${file}.new" || die "Fetch failed: $file"
    mv "${file}.new" "$file"
  done
  chmod +x update-mndp.sh
fi

# ── Measure the LAN and re-point any key that disagrees, BEFORE recreating ─
# The move case: the box is on a network .env no longer describes. --apply repairs
# BACKEND_FETCH_URL / TLS_SAN / the MNDP block, copies .env to a mode-600 backup beside
# the run dir first (never to /tmp — that copy holds every secret the .env does), leaves a
# value that already matches byte-identical, and writes nothing when no LAN can be detected.
# TLS_SAN_AUTO / BACKEND_FETCH_URL_AUTO decide whether the runtime also re-derives them
# with no edit at all (both default true).
if $REFRESH || [ ! -f host_facts.sh ]; then
  curl -fsSL "${BASE_URL}/host_facts.sh" -o host_facts.sh.new \
    && mv host_facts.sh.new host_facts.sh || warn "could not fetch host_facts.sh"
fi
chmod +x host_facts.sh 2>/dev/null || true
if [ -f host_facts.sh ]; then
  say "Measuring this host's LAN and re-pointing stale keys…"
  bash host_facts.sh "$(pwd)" --apply \
    || warn "host_facts.sh failed — continuing with the settings .env already has"
fi

# ── Pull + recreate ──────────────────────────────────────────────────────
say "Pulling images…"
docker compose pull

say "Recreating containers…"
docker compose up -d

# ── Ensure the DB watchdog is present + scheduled (added 2026-08) ──────────
# Fetch the scripts if missing (existing installs) or on --refresh, then
# (re)install the cron entry. Toggle at runtime via DB_WATCHDOG_* in .env.
for f in db_watchdog.sh recover_db.sh watchdog-cron.sh; do
  if $REFRESH || [ ! -f "$f" ]; then
    curl -fsSL "${BASE_URL}/${f}" -o "${f}.new" && mv "${f}.new" "$f" || warn "could not fetch $f"
  fi
done
chmod +x db_watchdog.sh recover_db.sh watchdog-cron.sh 2>/dev/null || true
if [ -x ./watchdog-cron.sh ]; then
  ./watchdog-cron.sh install "$(pwd)" >/dev/null 2>&1 && ok "DB watchdog scheduled (*/10)"
fi

ok "Update complete."
docker compose ps
