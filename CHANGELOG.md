# Changelog

All notable changes are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-12-13

First release, forked from [lharries/whatsapp-mcp](https://github.com/lharries/whatsapp-mcp).

### Added
- `X-API-KEY` authentication on every bridge route, constant-time comparison, key generated on first start.
- `GET /api/health`.
- Start, health, confirmed send and autostart scripts for Windows (PowerShell 5.1+) and macOS / Linux.
- `AGENTS.md`, a guide and rule set for AI coding agents.
- `SECURITY.md`, `CONTRIBUTING.md`.
- Unit tests for the authentication middleware and the MCP server key loading.
- CI on Linux, macOS and Windows.

### Changed
- REST API bound to `127.0.0.1` instead of all interfaces.
- SQLite driver switched to `modernc.org/sqlite`: no CGO or C compiler needed.
- whatsmeow and dependencies updated to December 2026.
- MCP server sends the API key and uses a 60 s timeout.
- MCP server pinned to Python 3.12 (`.python-version`): some dependencies have no wheels for newer versions yet.

### Removed
- Logging of outgoing message contents.

### Known limitations
- Windows scripts are checked in CI, but pairing and sending have not yet been reported on a physical Windows machine.
- History sync relies on what WhatsApp pushes to a new linked device; older messages may be missing.
