#!/bin/bash
set -euo pipefail
num="${1:?usage: wa_send.sh <number> <text_file> [--yes]}"
file="${2:?usage: wa_send.sh <number> <text_file> [--yes]}"
confirm="${3:-}"
[[ "$num" =~ ^[0-9]{8,15}$ ]] || { echo "invalid number: $num (international format, no + or spaces)" >&2; exit 2; }
[ -s "$file" ] || { echo "empty or missing file: $file" >&2; exit 2; }
KEY="${WA_BRIDGE_KEY:-$(cat "$HOME/.config/wa-bridge/api-key")}"
state=$(curl -s -m 5 -H "X-API-KEY: $KEY" http://127.0.0.1:8080/api/health || true)
[[ "$state" == *'"logged_in":true'* ]] || { echo "bridge unavailable or not logged in: ${state:-no response}" >&2; exit 3; }
if [ "$confirm" != "--yes" ]; then
  echo "----- To +$num -----"; cat "$file"; echo; echo "--------------------"
  read -r -p "Send? [y/N] " answer
  [[ "$answer" =~ ^[yY]$ ]] || { echo "Cancelled."; exit 1; }
fi
python3 - "$num" "$file" "$KEY" <<'PY'
import json, sys, urllib.error, urllib.request
num, path, key = sys.argv[1:4]
text = open(path, encoding="utf-8").read().strip()
req = urllib.request.Request("http://127.0.0.1:8080/api/send",
    data=json.dumps({"recipient": num, "message": text}).encode(), method="POST",
    headers={"X-API-KEY": key, "Content-Type": "application/json"})
try:
    print(urllib.request.urlopen(req, timeout=60).read().decode())
except urllib.error.HTTPError as e:
    print(f"HTTP {e.code}: {e.read().decode()[:300]}", file=sys.stderr); sys.exit(4)
except Exception as e:
    print(f"Outcome unknown, check WhatsApp before resending: {e}", file=sys.stderr); sys.exit(5)
PY
