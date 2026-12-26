# Cold Front

An Early Cold War game for high school US History, built in Godot 4.7.2 for Chromebooks.

**Current state:** a look test, about 60 seconds long. Students land a C-54 cargo plane at Tempelhof in fog during the Berlin Airlift.

**TEKS:** US History Since 1877, §113.41(d)(8)(A), Berlin Airlift

## How to play
- Keep the dot in the center circle.
- Steer with the arrow keys or WASD, or hold the on-screen arrows.

## Turn on the student link (GitHub Pages)
1. Open **Settings**, then **Pages**.
2. Under **Branch**, choose `main` and the `/docs` folder. Click **Save**.
3. After a minute or two the game is at https://jimmaoscott-lang.github.io/cold-front/

## What is where
| Folder | What it holds |
|---|---|
| `docs` | The finished browser version that students play |
| `scripts/main.gd` | The game. Wind, fog ceiling and landing difficulty are settings at the top |
| `audio`, `models`, `textures`, `shaders`, `fonts` | Sounds, 3D models and visual effects |
| `tools` | The programs that made the models, pictures and voices |

`build_web.sh` rebuilds the browser version. See [CREDITS.md](CREDITS.md) for sources.
