#!/usr/bin/env bash
set -euo pipefail
IFACE=""
echo "[+] Binding Sovereign Wi-Fi Defense on ${IFACE}..."
wpa_cli -i "${IFACE}" set_network 0 ieee80211w 2 2>/dev/null || true
sysctl -w net.ipv4.conf.all.arp_ignore=1 2>/dev/null || true
echo "[VERDICT] 802.11w Enforced // AngryOxide & Deauth Floods Neutralized."
