# Journeywar • local test report

**31 December 2026** · Intel Core i5-7500 at 3.40 GHz · Linux · Recoil 105.1.1-3898-g8504da9 feature/perf-simulation · Red Comet Remake 1.7

## What completed

Frontier played both factions from both ends of each axis. The factions split the four races to ten kills. **The east team won both horizontal races and the north team won both vertical races.** Those results warrant more start-position testing. On the longer elimination run CentrAIl won at frame 32,220 (17m 54s) despite having fewer qualifying kills. Journeyman lost its helpers and was still rebuilding the nursery at 8% in the last sample. The HQ could keep firing long after it lost the ability to replace combat losses quickly.

These are real Recoil matches. Frontier sends normal orders to the game's starting units. Ordinary scripted reinforcements stay enabled. The distinct Spawner AI uses its original style of spawned units. It fielded six qualifying units per side by the cap. Neither side registered a qualifying kill in that run.

## Throughput and outcomes

Full run logs · North start as CentrAIl · North start as Journeyman

| Run | West | Frames | Elapsed s | Frames/s | Real time | West–east kills | Outcome |
|---|---|---:|---:|---:|---:|---:|---|
| test-duel | centrail | 12091 | 13.144 | 919.9 | 30.66× | 8–10 | journeyman |
| swap-duel | journeyman | 9853 | 9.756 | 1009.9 | 33.66× | 9–10 | centrail |
| performance | centrail | 10800 | 11.261 | 959.1 | 31.97× | 12–13 | cap |
| endurance | journeyman | 32220 | 49.952 | 645.0 | 21.50× | 26–24 | centrail |
| spawner | centrail | 10800 | 9.272 | 1164.8 | 38.83× | 0–0 | cap |

| Run | North | Frames | Elapsed s | Frames/s | Real time | North–south kills | Outcome |
|---|---|---:|---:|---:|---:|---:|---|
| vertical-swap-duel | journeyman | 10504 | 10.605 | 990.5 | 33.02× | 10–2 | journeyman |
| vertical-test-duel | centrail | 8217 | 7.834 | 1048.9 | 34.96× | 10–5 | centrail |

The timing window begins at the first frame-zero JW_STATS and ends at JW_RESULT or JW_STOP. Recoil simulates 30 frames per game second. The requested speed limit was 40×. The fixed six-minute run covered 10,800 frames in **11.261 seconds** including AI, game Lua and test logging. Loading, shutdown and real graphics are outside this metric. Speed varies with unit count and machine load. Each row is a single observation with its own start script. A cap means the test ran out of frames. No victory is assigned.

The original baseline failed to load LuaUI/utils.lua in the isolated Recoil installation. It did not supply a comparable functioning duel. A whole-game before/after speedup cannot be inferred.

## What the balance trials changed

* The two starts in each of the duel, squad, phoenix and mix trials all went to Journeyman. These were successive tuning iterations with different settings, so they cannot be pooled into a win-rate estimate. See earlier logs.
* After reducing Phoenix splash alone in the mixed opening, the two blast runs still yielded 18 of 20 Journeyman kills from the Beanstalk. At five minutes, the armies had fielded 17 against one and 18 against one in favour of CentrAIl. The kill race disguised a collapse in production.
* After the reach, construction and attack timing changes, five-minute cumulative deployments were 16 CentrAIl against 18 Journeyman and 18 against 18. The Beanstalk scored three of Journeyman's 19 kills across those horizontal races. The short objective still rewards HQ fire. Compare the separate elimination result before making another weapon change.
* The four final short games on this map offer limited evidence about faction strength. The next comparison should vary map, random seed, starting terrain, openings and opponent. In particular, check how the side that loses all builders can recover.

## Targeted tests

Six Lua checks and CPU timings cover event cancellation and nesting, rectangular flooding and drill removal, builder healing, elimination and draws, hatch retry and ambush transitions. Spring calls are stubbed for these checks.

The original and revised terrain gadgets ran over idle frames 0 through 9,000 on the same simulated 6,144 × 6,144 map. The original made **591,360 reads and 1,797,117 writes** in 1.06161 Lua CPU seconds. The revision made zero reads and zero writes in 0.00075 seconds. This isolates unnecessary work on quiet terrain. Active terrain still has a cost.

The controlled in-engine run included a drill and a forced terrain update. The test activated Deny and confirmed that the tree disappeared. The Beanstalk went mobile at 50% health at frame 1,830, survived cancellation, and rooted with 27 build options by frame 3,600. Damage, repair and regeneration may change health between samples. The test then forced a team defeat to check victory reporting. That result is excluded from the AI record.

## Compatibility and scope

The headless executable reports a groundFX texture atlas error during loading, including on the untouched baseline. It continues through the games. The parser exempts this exact message and flags other logged errors. The graphical tests use Mesa software rendering offscreen with ground decals and sound disabled. The original effects definitions still produce warnings about particle fields and low-power units. These checks cover one map, basic production and early combat. They do not establish multiplayer synchronization, hardware frame rates, audio quality or the entire tech tree. Water mechanics have isolated checks only. Missions, advanced transformations and most of the 314 unit definition files still need individual playtesting.

## Interface checks

| [Citadell capture](centrail.png) | [Beanstalk capture](journeyman.png) |
|---|---|
| ![Citadell orders and Farcaster](centrail.png) | ![Beanstalk orders and nursery](journeyman.png) |
| 45 commands, Farcaster at index 29 | 47 commands, nursery at index 19 |

The [earlier interface](earlier.png) preceded the replacement grid. The first Journeyman capture caught a human opening delay during the arrival animation. The landing sequence now allows immediate orders, as it already did for AI. The camera centers and selects the player's HQ once at startup. The tests sample command availability at frames 90 and 890 and capture the screen at 900. They check the command list and drawing, with no synthetic mouse clicks. The CentrAIl test includes the optional score overlay. Normal player launches use elimination.

The seven match timings above precede the final human landing selection, capture and tree icon fixes. The controls and timing scripts are listed in the [launch guide](../README.md).

The final repeat after the interface fixes reached 10,800 frames in **11.131 seconds** (970.3 simulation frames/s, 32.34×). Its kill count was 8–12. Random mission and combat outcomes vary between runs. A preceding repeat received SIGTERM before reaching the cap and was excluded. Its partial log is retained.

## ComEnder follow-up

The [ComEnder report](COMENDER.md) covers the Habanero upgrade panel, the full rank table, weapon trials, reserve lives and four additional AI games comparing the pilot opening from both starts. The timings above predate that work. The branch includes the pilot changes.
