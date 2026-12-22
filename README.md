# ACX Studio

Automation & QoL hub for **Anime Champions X** (100% F2P-safe, no tester remotes).

## Quick Start

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/loader.luau?v=9b15b62"))()
```

## Files
- `loader.luau` — Official Key System loader (Platoboost) + Hub launcher.
- `autofarm_main.luau` — Main hub payload (requires `loader.luau`; direct execution redirects to `loader.luau`).
- `config.example.json` — Clean sample configuration (the script automatically creates `ACXStudio/config.json` in your executor workspace on first run).

## Notes
- Anti-AFK is enabled by default (`antiAfk = true`).
- Always keep `ACXStudio/config.json` out of public commits so personal server/session IDs are never leaked.

The current payload version is `v1.0.5`. The public loadstring tracks the `main` branch through `loader.luau`.
