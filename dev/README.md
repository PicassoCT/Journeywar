# Journeywar 149.0 • Recoil

The Citadell imports its troops. The Beanstalk grows them. Both spend the lives of their builders to expand.

## Local development layout

This directory contains launch scripts, scenarios, design notes, interface captures and test reports. To reproduce the layout, place this checkout at `games/Journeywar.sdd` in an isolated Recoil directory with `spring`, `spring-headless`, the engine data and Red Comet Remake 1.7 under `maps/`. Copy the contents of `dev/` to that directory, beside the executables. Run scripts from the resulting development directory. The local installation uses `~/JourneywarDev`.

Raw logs and engine binaries are kept outside this branch. Run the tests to generate fresh logs.

## Play on this PC

Open a terminal in `~/JourneywarDev`. Pick one command.

| Command | Match |
|---|---|
| `./play.sh` | Command CentrAIl against Journeyman |
| `./play.sh journeyman` | Grow the Journeyman colony against CentrAIl |
| `./play.sh watch` | Spectate two Frontier AIs in a race to ten combat kills |
| `./play.sh pilot` | Spectate an elimination match with a CentrAIl ComEnder opening |

The launches are local and isolated. The engine, map, game, settings, log and replays all live here. The camera starts on your headquarters. You can give orders during the landing animation. Use the wheel to zoom, left-click a unit to select it and right-click to issue a context order. Hover over the cards to see prices. Shift queues commands. Use Shift+Esc to leave a match. Run one launch or test at a time because they share engine files.

### First three minutes

* **CentrAIl** — Select the Citadell and place a Farcaster on clear ground close to the three construction trains. Select the trains, choose Guard and click the construction site. The headquarters alone builds extremely slowly. Queue Inferno Troopers and Synth Soldiers at the Farcaster. A Highrise Securityhotspot helps pay energy costs.
* **Journeyman** — Place a Firstborn Unituterus in reach of the three Concaterpillars and guard the site with them. Leave a path out for the nursery. Select the factory to grow eggs. Protect them until they hatch. Plant a Rainforrest Tree for energy. Its Deny action consumes the tree for a partial refund. Builders pay health for construction and can donate health to nearby troops.
* **Ambush** — Keep a Tiger Lily still and cloaked for 30 seconds. A full charge gives nine seconds of faster strikes when revealed. Damage interrupts preparation. The command panel shows progress.
* **Migration** — Place the Unroot Beanstalk marker on valid open ground. The headquarters becomes mobile and loses its production queue. Choose Take root on the mobile form and keep it in place. Cancel rooting before the descent finishes to stay mobile. Health carries across as a fraction of maximum health.

Player matches use elimination. The optional spectator race counts completed enemy mobile armed non-builders killed by your team, including kills by your buildings. A normal elimination can end a race early. Keep the two objectives separate when judging balance.

### ComEnder

Build a **ComEnder Mech Hangar** at the Citadell. Select **Arm**, wait about 24 game seconds, then **Confirm**. Deployment takes another 22 seconds. Losing your last suit ends the match for your team. Select the suit and choose **Upgrades** to spend one combat XP per rank. Return to the hangar or Citadell for ammunition. The eject pod helps you escape a hit. Lazarus buys a reserve life.

Select the suit alone and press **E** to pilot it. Drive with **WASD**, aim with the mouse, fire with **left click** and switch cameras with **V**. Press **E** to return to strategy. The life contract stays in force. See the [pilot controls](design/06-pilot-controls.md) and [moving battlefield notes](design/05-moving-board.md).

Read the [equipment guide and design notes](design/04-comender.md), inspect the [Habanero upgrade panel](reports/comender-panel.png) or open the [ComEnder test report](reports/COMENDER.md).

## Development

* [Salvage and low obstacles](design/08-salvage.md) covers cable tension, downhill pull and crane delivery. Run `python3 tests/strider-model.py --salvage` for script checks and `./tests/tow.sh` for the capped Recoil scenario.

* [Strider locomotion](design/07-strider.md) describes the terrain and gait rules. Run `python3 tests/strider-model.py` for the mesh check and `./tests/strider.sh` for the isolated Recoil scenario.

* [Art and play direction](design/01-art-and-play.md) and [simulation contracts](design/02-simulation.md) guided the work. [Repair notes](design/03-repairs.md) map the changes to source.
* [Test results and limits](reports/RESULTS.md) include timings, match outcomes, an earlier interface and current captures.
* `lua5.2 tests/check.lua` runs the fast Lua checks and the isolated terrain comparison. `./benchmark.sh` also runs five headless matches and writes a timestamped directory under `reports/`. Run `./tests/rotate.sh` for two additional starts on the north–south axis. The benchmark requires Python 3, Lua 5.2 and GNU timeout.
* `./tests/scenario.sh` temporarily links a test-only gadget, runs the tree and migration checks, then removes the link. It deliberately eliminates one team to verify the result. `./tests/render.sh journeyman` or `./tests/render.sh centrail` runs a muted offscreen graphical check. Look in `screenshots/` for the PNG.
* Run `./tests/comender.sh`, `./tests/tractor.sh` and `./tests/panel.sh` separately to test the suit in Recoil. The first two use headless combat. The last uses a graphical client and saves two captures. All three temporarily link test code into the development copy. Run `./tests/pilots.sh` for two accelerated pilot matches with reversed starts.
* Run `./tests/cockpit.sh` for direct control and `./tests/mining.sh` for the drill and the Metalldiggester. See the [pilot and mining trials](reports/PILOT.md).
* Use `play.cfg` for the normal window. Headless runs use `settings.cfg`. Capture tests use `capture.cfg`. Keep benchmark and capture flags off in the player configuration.

## Local sources

The editable game is in `games/Journeywar.sdd`. It began as a copy of the local Journeywar working tree at `~/.spring/games/Journeywar.sdd` (HEAD d5161183, including working files, excluding Git metadata). The original remains in place. The development game is a separate Git worktree on `feature/recoil-refurbishment`. Its [license](../LICENSE) and historical documents are inside the copy.

The bundled Linux Recoil binaries and engine data came from the local Mosaic_v1.049_2026-12-28 mosaic-pinned engine. Missing LuaUI support files were filled from the local spring_bar rel2501.2025.01.6 installation. The map is the local Red Comet Remake 1.7. This workspace is for local development. Asset and runtime redistribution rights have not been audited.
