#!/usr/bin/env bash
# Download the full dionysus branch to your own machine, outside this repo.
set -euo pipefail
git clone --branch dionysus https://github.com/pewdiepie-archdaemon/dionysus.git "${1:-$HOME/dionysus}"
