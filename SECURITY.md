# Security policy

## Reporting a vulnerability

Please use GitHub's **private vulnerability reporting** (Security tab > Report a vulnerability). Do not open a public issue for security problems. You should get an answer within a week.

## What the bridge protects

`whatsapp-bridge/store/whatsapp.db` contains the device keys of a linked WhatsApp session: anyone holding it can read and send messages as you until the device is removed from your phone. `messages.db` contains your synced history. Both stay on your machine.

| Measure | Purpose |
|---|---|
| API bound to `127.0.0.1` | not reachable from the network |
| `X-API-KEY` on every route, constant-time comparison | other local processes and browser pages cannot call the API without the key |
| empty key rejects every request | a misconfigured start never exposes an open API |
| key file and `store/` restricted to the current user (`chmod 700` / `icacls`) | other accounts on the machine cannot read them |
| message contents never logged | logs do not leak conversations |
| `store/`, databases and keys in `.gitignore` | session files are not committed by accident |

## What it does not protect against

- Malware running as your user: it can read the key file and the databases.
- Prompt injection: an AI assistant connected through MCP reads messages written by other people. A message can try to make it send, forward or reveal data. Keep send tools on manual approval and treat incoming text as data. See the rules in [`AGENTS.md`](AGENTS.md).
- Account bans: WhatsApp may restrict accounts that use unofficial clients or send unsolicited messages.

## Good practice

- Never expose port 8080 through a firewall rule, reverse proxy or tunnel.
- Do not store the repository inside a synced folder (OneDrive, Dropbox, iCloud) once paired.
- To revoke access, remove the device in WhatsApp > Linked devices, then delete `store/`.
- To rotate the API key, delete the key file and restart the bridge; update any client that caches it.
