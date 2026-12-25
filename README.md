# ACX Studio

Automation & QoL hub for **Anime Champions X** (100% F2P-safe, no tester remotes).

## Quick Start

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/loader.luau?v=1.0.9"))()
```

## Desert Race

In **Farm → Mob Farm & Abilities**, choose **Desert Race** and turn on **Auto Farm**. Enable **Auto World Travel** to travel there from another island. **Enemies → Clear** restores **All enemies**, including enemies that appear later. Desert Race has its own saved enemy selection.

## Champion City event

Equip a saved combat team. In **Event**, select your saved **2x Loot Team** and turn on **Auto Event**. Your champions supply the loot bonus. Enable **Config → Auto Execute on Teleport** to continue between raids and the city.

**Auto** watches the overworld for King Yeti and lightning boss names. During the Christmas event it estimates hourly visits on the hour. A matching boss marker with a respawn time takes priority. Select 30 or 60 minutes to keep scheduling visits outside that window. [King Yeti announcement](https://www.roblox.com/events/4208903805609312906)

Near a scheduled visit the hub finishes the current raid and votes to return to the lobby. It looks for a King Yeti portal or circle and walks into it. If the city needs to load, it requests world travel once per check. After the boss falls, it waits for the selected team to equip before opening eligible new chests, then restores the previous team and resumes farming.

## Candy Cane Storm

Turn on **Event → Auto Candy Cane Storm** with your combat team equipped. This toggle works independently of Auto Event and the loot team setting. The hub looks for the city in a storm announcement, an active storm camp, or a live storm gift. If you are already in the storm, it also recognizes the **Gifts** counter.

The Event tab shows the detected world, gift count when available, and current action. At **15/15** it keeps farming candy canes and prioritizes the Golden Gift as soon as it becomes attackable. Normal farming resumes when the event ends or detection times out.

## Files
- `loader.luau` — Official Key System loader (Platoboost) + Hub launcher.
- `autofarm_main.luau` — Main hub payload (requires `loader.luau`; direct execution redirects to `loader.luau`).
- `config.example.json` — Clean sample configuration (the script automatically creates `ACXStudio/config.json` in your executor workspace on first run).

## Notes
- Anti-AFK is enabled by default (`antiAfk = true`).
- Always keep `ACXStudio/config.json` out of public commits so personal server/session IDs are never leaked.

The current payload version is `v1.0.9`. The public loadstring tracks the `main` branch through `loader.luau`.
