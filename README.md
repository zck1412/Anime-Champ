# ACX Studio

Automation & QoL hub for **Anime Champions X** (100% F2P-safe, no tester remotes).

## Quick Start

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/autofarm_main.luau"))()
```

## Files
- `autofarm_main.luau` — Main hub script (Auto Farm, Full Auto Quest, Auto Raid/Stage, Summon, Free Rewards, Anti-AFK).
- `config.example.json` — Clean sample configuration (the script automatically creates `ACXStudio/config.json` in your executor workspace on first run).

## Notes
- Anti-AFK is enabled by default (`antiAfk = true`).
- Always keep `ACXStudio/config.json` out of public commits so personal server/session IDs are never leaked.
