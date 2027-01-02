#!/usr/bin/env bash
# ~/.config/eww/scripts/net/net_vpn_status.sh

if ip a | grep -q "inet 10\.6\."; then
  echo "[ФАНТОМ]"
else
  echo "KAPUTT"
fi

