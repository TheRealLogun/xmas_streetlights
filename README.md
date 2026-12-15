# Christmas Street Lights

Twinkling multicolour Christmas lights and glowing pole decorations for the street lights and traffic signals of GTA V. Standalone FiveM resource: no framework, no map edits, no database.

![Street at night](previews/street_night.png)

## Features

- **Light strands on 28 pole models.** Every common street light and traffic signal pole is wrapped base to top. The cable rides over clamps and brackets and passes behind signal heads.
- **Traffic signal mast arms are wrapped too**, all the way out to the last signal head.
- **Slow twinkle.** Bulbs fade between red, green, blue, amber and magenta. Every pole starts at a different point in the cycle, so a street never changes colour in lock-step.
- **5 rope-light decorations:** candy cane, shooting star, ornament, gift and snowman. They mount on the upright part of taller poles and face the road. Each pole always gets the same design.
- **Breaks with the pole.** When a pole gets knocked over, its lights and decoration vanish for that pole only. They come back when the game respawns the pole.
- **No pop-in.** Decorations use the same draw distance as the pole they sit on, and fade in when they spawn.
- **Per-player toggle.** Players can turn the lights off for themselves with `/xmaslights`. The choice is saved between sessions.
- **Fully client side.** Nothing is networked and nothing is placed in the map. Stop the resource and everything is gone.

![Traffic signal](previews/traffic_night.png)

## Installation

1. Download the latest release and put the `xmas_streetlights` folder in your server's `resources` folder.
2. Add this line to your `server.cfg`:
   ```
   ensure xmas_streetlights
   ```
3. Restart the server.

## Configuration

Edit `config.lua`:

| Option | Default | Description |
| --- | --- | --- |
| `Config.DefaultEnabled` | `true` | Whether lights are on for players who have never used the toggle command |
| `Config.Command` | `'xmaslights'` | Chat command that toggles the lights for the player who uses it |
| `Config.Decorations` | `true` | Set to `false` for strands only, without the pole decorations |
| `Config.Range` | `450.0` | Poles within this many metres of the player get decorated |
| `Config.ScanInterval` | `400` | Milliseconds between scans for new poles |
| `Config.SpawnPerScan` | `40` | Maximum poles decorated per scan |
| `Config.TwinkleSpeed` | `700` | Milliseconds per colour step (one full cycle is 16 steps) |
| `Config.FadeIn` | `1000` | Fade-in time in milliseconds for new decorations; `0` turns it off |

## Decorations

![Decorations](previews/decorations.png)

Decorations only go on poles tall enough to hold one, and never on the arms that reach over the road.

![Close-up](previews/pole_closeup_night.png)

## Supported poles

`prop_streetlight_01`, `01b`, `02`, `03`, `03b`, `03c`, `03d`, `03e`, `04`, `05`, `05_b`, `06`, `07a`, `07b`, `08`, `09`, `10`, `11a`, `11b`, `11c`, `12a`, `12b`, `14a`, `15a`, `16a`, `prop_traffic_01a`, `prop_traffic_01b`, `prop_traffic_01d`

![All poles](previews/all_poles.png)

## Performance

- Models load once when the resource starts (about 5 MB) and stay loaded.
- The pole scan runs every 400 ms and only reads the game's object pool.
- The twinkle changes one texture index per pole every 700 ms. Nothing runs every frame except the short fade-in.
- On low-end clients in dense downtown areas, lower `Config.Range` if needed.

## Notes

- Each player sees their own copy of the lights. Colours are not synced between players, so the twinkle may be at different points for different people.
- Map mods that replace the vanilla pole models with different shapes may not line up with the strands.
- The preview images are renders. In game the bulbs glow with the game's own lighting.
