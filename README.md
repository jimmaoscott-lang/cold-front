# Cold Front

An Early Cold War game for high school US History, built in Godot 4.7.2 for Chromebooks.

**Ready now: The Berlin Airlift** (planned for about 10 minutes)

**TEKS:** US History Since 1877 (adopted 2022), §113.41(d)(8)(A): Berlin Airlift, containment, NATO

## What students do
1. **Briefing, June 1948.** Advise Truman: leave, send trucks, or fly.
2. **Cargo, July 1948.** Choose 10 tons of coal, flour and medicine.
3. **The corridor.** Stay in the lane while Soviet fighters fly close.
4. **The candy.** Drop it or follow the rules.
5. **The fog, November 1948.** Land with only the radar controller to guide you.
6. **That night.** See what the cargo did for one Berlin street.
7. **The ending, 1949.** The blockade ends and NATO forms.
8. **Two questions,** then results to copy into Google Classroom.

Title screen options: read questions aloud (off by default) and extra time (off by default). The Skip button appears only after a student has finished that part once in the same browser. Progress is saved in the student's browser after each part.

## Turn on the student link (GitHub Pages)
1. Open **Settings**, then **Pages**.
2. Under **Branch**, choose `main` and the `/docs` folder. Click **Save**.
3. After a minute or two the game is at https://jimmaoscott-lang.github.io/cold-front/

**Jump to one part** by adding this to the end of that link: `#part-brief`, `#part-cargo`, `#part-lane`, `#part-candy`, `#part-landing`, `#part-street`, `#part-end` or `#part-quiz`

## What is where
| Folder | What it holds |
|---|---|
| `docs` | The finished browser version that students play |
| `scripts/chapter.gd` | The story. All captions and the two questions are at the top |
| `scripts/flight.gd` | The cockpit and the fog landing. Difficulty settings are at the top |
| `audio`, `models`, `textures`, `shaders`, `fonts` | Sounds, 3D models and visual effects |
| `tools` | The programs that made the models, maps, music and voices |

Map and cargo highlights are timed to the spoken words. The times are in `CUES` at the top of `scripts/chapter.gd`, and `tools/vo5.py` works them out. Mr. Scott's four lines (`l1`, `l2`, `l3`, `r1` in `audio`) are his own recordings, so do not regenerate them. If a line is re-recorded, update its times too.

`build_web.sh` rebuilds the browser version. See [CREDITS.md](CREDITS.md) for sources.
