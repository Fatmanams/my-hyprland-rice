#!/usr/bin/env bash
# Current power profile.
powerprofilesctl get 2>/dev/null || tuned-adm active 2>/dev/null | sed 's/^.*: //' | grep . || echo N/A
