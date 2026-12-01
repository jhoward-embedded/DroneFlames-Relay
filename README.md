# DroneFlames Relay

Standalone signaling relay for DroneFlames multiplayer. Players join rooms by code or
public list with no account. All game traffic is relayed over WSS; no STUN/TURN needed.
Runs on Godot 4.7.2 headless. No game simulation happens here.

## Run locally

```
godot --headless --path . --script net/server/signal_server.gd -- --port=10000 --bind=0.0.0.0 --behind-proxy --no-auth
```

## Deploy on Render

1. Push this repo to GitHub.
2. Render → **New → Blueprint** → connect repo. Root `render.yaml` uses `./Dockerfile`.
   Or **New → Web Service → Docker**, Dockerfile `./Dockerfile`, context `.`, plan **Free**.
3. Logs show `[Signal] listening on 10000 (ws), TURN: OFF ..., no_auth`.
4. Copy URL e.g. `https://droneflames-relay.onrender.com`.

## Point DroneFlames at your server

In `net/net.cfg` before building (existing presets already include `mp_relay`):

```
signal_url="wss://YOUR-SERVICE.onrender.com/mp/signal"
guest_online=true
```

Or per player in `user://net.cfg` — no rebuild. Everyone must use the same game version.

## Flags

`--no-auth` guests allowed · `--behind-proxy` Render TLS edge · `--port=` · `--bind=` ·
`--max-conn-per-ip=512` · `--max-rooms-per-ip=64` · `--db=` user DB path · `--cert=`/`--key=`
own TLS (skip on Render) · `--turn=` + `DF_TURN_SECRET`, or `DF_CF_TURN_KEY_ID`/`DF_CF_TURN_TOKEN`
TURN creds (not needed: relay-only) · `--behind-proxy` reads client IP from `?rip=`.

## Free-tier limits

- Free Render service sleeps after ~15 min idle; first join after sleep waits ~1 min and may
  retry. Ping URL on a schedule to keep warm, or use paid.
- Container disk ephemeral; guest rooms need no DB. Accounts/friends/ranked not stored.
- 8 players/room, 24 rooms, 192 connections. No bans or profiles on a no-auth server.

## Server source

`net/server/signal_server.gd`, from DroneFlames PC Port (`net/server/`). Keep it in sync.
