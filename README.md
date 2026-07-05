# HybridCore Bridge — FiveM

The server resource that connects a **FiveM** server to your
[HybridCore](https://github.com/HybridMindLabs/HybridCore) site.

It polls the site for queued commands (vote rewards, store purchases, giveaway
prizes, bans, …) and runs them in the server console, then confirms the ones it
executed. All delivery, retries and expiry are handled by the site.

## How it works

```
POST {site}/api/bridge/poll   →  { "commands": [ { "id": 12, "command": "..." } ] }
   (resource runs each command via ExecuteCommand)
POST {site}/api/bridge/ack    ←  { "ids": [ 12 ] }
```

Authenticated with a per-server bearer token (`hcb_…`).

## Requirements

- A **FiveM** server (FXServer)
- HybridCore **≥ 0.2.0** on the site side

## Installation

1. Copy this folder into your server's `resources/` directory as
   `[hybridcore]/hybridcore-bridge` (or any folder named `hybridcore-bridge`).

2. **Generate a token** — on the site: **Admin → Servers → (your server) →
   Bridge**, enable it and copy the `hcb_…` token (shown once).

3. **Configure** — edit `config.lua`:
   ```lua
   Config.BaseUrl = 'https://your-community.com'
   Config.Token   = 'hcb_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'
   Config.PollInterval = 5
   Config.Debug = false
   ```

4. Add to your `server.cfg`:
   ```
   ensure hybridcore-bridge
   ```

5. Restart the server (or `refresh` + `ensure hybridcore-bridge`).

## Config (`config.lua`)

| Key | Default | Description |
| --- | --- | --- |
| `Config.BaseUrl` | `https://your-community.com` | Site base URL, no trailing slash |
| `Config.Token` | `none` | Per-server bridge token (`hcb_…`) |
| `Config.PollInterval` | `5` | Poll interval in seconds (min 2) |
| `Config.Debug` | `false` | Verbose console output |

## Commands

- `hcbridge_poll` (server console) — force an immediate poll, useful for testing.

## Notes

- Commands run **exactly as queued by the site** — the site substitutes
  placeholders (`{steamid}`, `{name}`, …) before queueing. Write each reward's
  command for your server (e.g. a framework command or a plain server command).
- `{steamid}` resolves to the player's linked Steam account (**SteamID64**). If
  your framework expects the FiveM `steam:` hex identifier, convert it in your
  reward script.
- Delivery is **at-least-once**: the site re-sends unacked commands, so keep the
  server reachable. Executed commands are confirmed immediately after running.

## License

Proprietary — © HybridMind Labs.
