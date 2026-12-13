#!/bin/bash
set -euo pipefail
KEY="${WA_BRIDGE_KEY:-$(cat "$HOME/.config/wa-bridge/api-key")}"
curl -s -m 5 -H "X-API-KEY: $KEY" http://127.0.0.1:8080/api/health
echo
