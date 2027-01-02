#!/usr/bin/env bash
# Last 10 installed packages as a JSON array (Fedora/RPM).
rpm -qa --last | head -n 10 | awk '{print $1}' | jq -R -s -c 'split("\n")[:-1]'
