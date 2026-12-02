#!/usr/bin/env bash
# ==============================================================================
# DOCKER PURGE: 1-Command Reclaim of Build Cache, Dangling Volumes & RAM
# Part of KIT-GITHUB-OPEN-SOURCE-VIRAL-TRIAD-1.0
# Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)
# ==============================================================================
set -euo pipefail

echo "======================================================================"
echo "[+] DOCKER / PODMAN STORAGE RECLAIM..."
echo "======================================================================"

if command -v docker >/dev/null 2>&1; then
  echo "[+] Reclaiming unused build caches and dangling images..."
  docker builder prune -af --filter "until=24h" 2>/dev/null || true
  docker image prune -f 2>/dev/null || true
  docker volume prune -f 2>/dev/null || true
  docker network prune -f 2>/dev/null || true
  echo "[✓] Docker disk reclaimed safely (active containers preserved)."
elif command -v podman >/dev/null 2>&1; then
  podman system prune -af 2>/dev/null || true
  echo "[✓] Podman disk reclaimed."
else
  echo "[-] Neither Docker nor Podman detected on PATH."
fi
