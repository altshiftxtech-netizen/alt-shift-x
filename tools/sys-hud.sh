#!/usr/bin/env bash
# ==============================================================================
# SYS-HUD: Sovereign Terminal Health & Memory HUD
# Part of KIT-GITHUB-OPEN-SOURCE-VIRAL-TRIAD-1.0
# Fiduciary: Magna Lorem Trust / Trust AR LLC (A Magna Dev Creation)
# ==============================================================================
echo " "
echo "  ⚡ [ALT+SHIFT+X] SOVEREIGN NODE TELEMETRY"
echo "  --------------------------------------------------"
if [ -f /proc/meminfo ]; then
  TOTAL_MB=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
  AVAIL_MB=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
  echo "  RAM POOL      : ${AVAIL_MB} MB free / ${TOTAL_MB} MB total"
fi
if command -v zramctl >/dev/null 2>&1; then
  ZRAM_INFO=$(zramctl --noheadings --output ALGORITHM,DISKSIZE 2>/dev/null || echo "inactive")
  echo "  ZRAM COMPACT  : ${ZRAM_INFO}"
fi
QDISC=$(sysctl -n net.core.default_qdisc 2>/dev/null || echo "default")
TCP_CC=$(sysctl -n net.ipv4.tcp_congestion_control 2>/dev/null || echo "default")
echo "  NETWORK PACING: qdisc=${QDISC} | tcp_cc=${TCP_CC}"
echo "  --------------------------------------------------"
echo " "
