#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CONF="$HOME/.config/wa-bridge"
mkdir -p "$CONF" && chmod 700 "$CONF"
if [ ! -s "$CONF/api-key" ]; then
  (umask 077; openssl rand -hex 32 > "$CONF/api-key")
  echo "API key created: $CONF/api-key"
fi
WA_BRIDGE_KEY="$(cat "$CONF/api-key")"
export WA_BRIDGE_KEY
cd "$ROOT/whatsapp-bridge"
if [ ! -x ./whatsapp-bridge ] || [ main.go -nt ./whatsapp-bridge ]; then
  echo "Building bridge..."
  CGO_ENABLED=0 go build -o whatsapp-bridge .
fi
mkdir -p store && chmod 700 store
exec ./whatsapp-bridge
