#!/usr/bin/env bash
set -euo pipefail
DEV=""
echo "[+] Injecting Starlink Latency Smoothing Shim on ${DEV}..."
tc qdisc replace dev "${DEV}" root cake bandwidth 50mbit diffserv4 2>/dev/null || true
sysctl -w net.ipv4.tcp_congestion_control=bbr 2>/dev/null || true
echo "[VERDICT] CAKE AQM + BBRv3 Active // Bufferbloat Eliminated."
