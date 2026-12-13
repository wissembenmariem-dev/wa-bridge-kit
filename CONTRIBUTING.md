# Contributing

Issues and pull requests are welcome.

## Before opening a pull request

```bash
cd whatsapp-bridge && gofmt -l . && CGO_ENABLED=0 go vet ./... && CGO_ENABLED=0 go test ./...
cd whatsapp-mcp-server && uv run python -m unittest discover -s tests
shellcheck scripts/unix/*.sh
```

CI runs the same checks on Linux, macOS and Windows, plus PowerShell parsing and PSScriptAnalyzer.

## Rules

- Never commit anything from `whatsapp-bridge/store/`, API keys, phone numbers or message content, including in tests, screenshots and issue logs.
- Keep the API bound to `127.0.0.1` and behind the key. Changes that weaken this need a strong reason in the pull request.
- PowerShell scripts must stay ASCII and run on Windows PowerShell 5.1.
- Features that make bulk or unsolicited messaging easier will not be merged.
- Add a line to `CHANGELOG.md` under an `Unreleased` section.
