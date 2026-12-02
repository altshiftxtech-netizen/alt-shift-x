#!/usr/bin/env bash
# ==============================================================================
# LEAK SENTRY: Zero-Dependency Pre-Commit Git Secrets Interceptor
# Part of KIT-GITHUB-OPEN-SOURCE-VIRAL-TRIAD-1.0
# Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)
# ==============================================================================
set -euo pipefail

echo "[+] Leak Sentry: Scanning staged git changes for high-entropy secrets..."

PATTERNS=(
  "ghp_[A-Za-z0-9_]{36}"                      # GitHub Personal Access Token
  "sk-[A-Za-z0-9_-]{32,}"                     # OpenAI / LLM API Key
  "AKIA[0-9A-Z]{16}"                          # AWS Access Key ID
  "sk_live_[0-9a-zA-Z]{24}"                   # Stripe Live Secret
  "xox[baprs]-[0-9a-zA-Z]{10,48}"             # Slack Token
)

FOUND=0
for pattern in "${PATTERNS[@]}"; do
  if git diff --cached | grep -Eq "$pattern"; then
    echo "    [!] ALERT: Potential secret matching pattern detected: $pattern"
    FOUND=1
  fi
done

if [ "$FOUND" -eq 1 ]; then
  echo "======================================================================"
  echo "[-] COMMIT REJECTED BY LEAK SENTRY: Staged code contains raw secrets."
  echo "[-] Move secrets to environment variables (.env) before committing."
  echo "======================================================================"
  exit 1
fi

echo "    [✓] Clean commit: Zero raw secrets detected."
exit 0
