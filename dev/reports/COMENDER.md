# ComEnder field trials

31 December 2026 · Recoil 105.1.1-3898-g8504da9 · Red Comet Remake 1.7 · [Pilot guide](../design/04-comender.md)

## Habanero controls

![Arm and warning](hangar.png)

![Six ranks bought through the panel](comender-panel.png)

The graphical check uses Recoil with Mesa software rendering at 1024 × 720, sound off. A temporary widget calls the field panel's mouse handler at screen coordinates. It selected a hangar, armed it, waited for confirmation, deployed the suit, opened Upgrades and returned to orders. The test checked a clipped Habanero corner and a clickable centre. The hangar was supplied for this test. The pilot matches below pay for construction.

With nine supplied XP, the six clicks bought Drive I, Armour I, Stability I, Radar I, SMG II and Sniper I. Three XP remained. The SMG starts at I. A separate pass in the same game supplied XP and called the synced purchase function for 68 further ranks. All 21 upgrades reached their caps and rejected an extra purchase at no cost. This checks transactions and caps. The test did not play every combination or click every button.

## Combat and life cycle

* The initial attempt found failures in damage handling and upgrades. Shared rank definitions now drive the panel, purchase validation and weapon installation. The synced message handler verifies the player's team and the live suit ID.
* In controlled combat, the hangar deployed a suit. Partial XP, an unknown upgrade and an extra armour rank cost nothing. All 14 slots generated projectiles. Slots 1–3 are successive grenade launchers. The rest are sniper, SMG, Eater, scrap gun, tractor, flare, slicer, Razor, Tangle, anti-air and ground rockets. Observing a projectile verifies launch. It does not establish that each secondary effect works in every situation.
* The starter suit's reach was 450 with sniper range zero. Sniper I changed both readings to 4,800. The SMG reload reading fell from 0.233 to 0.167 seconds. Optics I and Radar I yielded 1,050 and 400. The suit took reduced damage, jumped toward its start on a survivable low-health hit and resupplied at a hangar. After a forced death it returned with Armour IV and Lazarus depleted. Its next death ended the match for the opposing team.
* An earlier mixed engagement produced no anti-air shot after Stop and Attack in the same frame. The focused check paused ground fire for three seconds before the air order. The current test switches straight to attacking an airborne target while ground troops remain in range. Three consecutive runs launched 11, 10 and 12 anti-air rockets by frame 3,750. The exact cause of the earlier intermittent miss remains uncertain.
* The test hangar has extra health so it can still supply ammunition after an explosion. One earlier run lost the test hangar. A separate sample read 149.9 after a burst. The check now records the peak across the resupply period.
* In the tractor trial, the beam began pulling an enemy at frame 90. By frame 150 it was being held. A second attack order at 330 launched it. Its X coordinate changed from 2,633 to 2,769 by frame 360. By 450 it was gone. A Firedancer subsequently launched a sacrifice rocket against an aircraft and died. Its idle animation now selects a valid entry and its sound call uses the existing file names.

## Pilot opening

An ordinary Frontier race ended 10–8 for CentrAIl after 10,231 simulation frames in 10.439 seconds. Frontier normally sends infantry. For these elimination games the optional pilot opening puts the hangar first. AI teams pay normal costs and receive no test XP or targets.

The late build lost a nearly finished hangar. In the first successful deployment, the pilot earned only 0.012 XP by twelve minutes. An attack-move could keep the suit around its own buildings. The new opening uses a move order to the front with automatic fire. The same bonus applies to human and AI suits. The first tuning pass gave one additional XP for three qualifying kills. The revised pass requires five. The first return in the east put the replacement in a crater. Return placement now considers nearby units, movement checks, slope and direction toward the map centre.

| Bonus XP per kill | CentrAIl start | Pilot kills | Ranks bought | Team kills, CentrAIl / Journeyman | Simulated time | Elapsed simulation | Result |
|---|---|---:|---:|---:|---:|---:|---|
| 1/3 | East | 42 | 11 | 53 / 10 | 12m | 28.682 s · 25.10× | Time limit |
| 1/3 | West | 23 | 7 | 26 / 8 | 12m | 32.506 s · 22.15× | Time limit |
| 1/5 | East | 22 | 4 | 24 / 10 | 10m 07s | 22.025 s · 27.56× | CentrAIl elimination win |
| 1/5 | West | 17 | 3 | 22 / 16 | 12m | 34.205 s · 21.05× | Time limit |

Keep **1/5 XP** for this development build. Both starts unlocked the sniper, a reserve life and armour. Both spent their reserve. The eastern pilot also purchased stability. The western replacement spent several minutes firing near home before moving forward again. Its army was crowded and pathing merits more observation. The eastern pilot still accounted for 22 of 24 qualifying kills. A strong pilot is also a single point of failure. An opponent that explicitly targets the pilot may give a very different result.

One match per start per rate is too small to separate tuning effects from game variation. Each team used Frontier and the same map. Pilot kills include both lives and exclude noncombat targets as defined in the [benchmark report](RESULTS.md). Time limits award no win. Headless throughput uses Recoil timestamps from frame zero to the result or limit. It excludes loading and rendering. The known headless groundFX atlas error occurs at startup. The parser rejects other errors. The graphical run uses a single resolution. Audio, network play, more maps and every effect interaction remain unverified.

## Repeat the checks

From the [development folder](../README.md), run one command at a time.

| Command | Scope |
|---|---|
| `lua5.2 tests/check.lua` | Fast checks including XP eligibility |
| `./tests/comender.sh` | Deployment, weapon projectiles, progression, damage, resupply, return and defeat |
| `./tests/tractor.sh` | Tractor flight and Firedancer sacrifice |
| `./tests/panel.sh` | Graphical input, rank caps, hangar and upgrade screenshots |
| `./tests/pilots.sh` | Two full AI starts with up to 21,600 frames each |
| `./play.sh pilot` | Watch a new pilot match at normal speed with no time cap |
