#!/usr/bin/env bash
# ~/.config/eww/scripts/net/net_vpn_bar.sh
# Render a 5-line bar directly based on VPN (ipsec) status.

lines=5

if ip a | grep -q "inet 10\.6\."; then
  # VPN is up → full block bar
  for ((i=0; i<lines; i++)); do
    echo "█"
  done
else
  # VPN is down → thin bar
  for ((i=0; i<lines; i++)); do
    echo "│"
  done
fi

