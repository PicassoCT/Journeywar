# What changed in the development copy

Paths below start in [the game directory](../../). The older art, models, dialogue and faction identities remain the visual reference.

## A match from start to finish

1. **Start** — `LuaRules/Gadgets/game_spawn.lua` checks each team and its actual LuaAI. A new player or Frontier team receives the chosen headquarters, three assistants on guard and 1,500 of each resource. The headquarters provides 3,000 capacity. Existing scenario bases stay in place. Only the nest AI substitutes its own starting unit.
2. **Choose** — `LuaUI/widgets/gui_frontier.lua` reads Recoil's command list for the current selection. The grid uses the original unit cards and shows HP, XP and available abilities. Zone and commander messages go through `jw_guiReciver.lua`, which checks the issuing player and team. Three retired widgets are outside the archive in `tools/archive`. The resource bar handles loss of storage during a match.
3. **Build** — `scripts/lib_lifebuilder.lua` centralizes construction health use and healing. A builder spends only the health actually received by eligible nearby allies. The fifth return from GetUnitHealth determines completion. Factory upgrade tokens have a real script and Farcaster upgrades track the current child. `lib_carrier_orders.lua` replaces three order-copy loops. `lib_hatch.lua` transfers orders only after a successful spawn. A capped egg can retry.
4. **Fight** — `jw_frontier.lua` places production, assigns helpers, orders energy generation, alternates infantry types and musters squads. It knows opposing start positions. It has no advanced tech plan and can struggle to rebuild if the helpers die. `jw_SpawnerAI.lua` runs the separate nest mode. Geo-hive targeting checks the living pair and derives its movement from the current monster. Oil drums use a nonzero vertical component for particle directions.
5. **Resolve** — `game_end.lua` checks surviving alliances each second. Two consecutive empty checks protect transitions. Scraps, decals and carrier proxies cannot keep an otherwise dead team in play. `jw_skirmish.lua` implements optional combat scoring. `JW_RESULT` records a game result. `JW_STOP` records a test time limit.

## State transitions worth preserving

| System | Transition | Failure or interruption |
|---|---|---|
| Event stream | Pending → running → finished or scheduled again | Cancellation removes the active record. New work scheduled during dispatch goes into a future frame. |
| Beanstalk | Landed → unroot order → mobile → descending → rooted | Cancel before touchdown to rise again. Create the replacement before deleting the original. Carry XP, health fraction, paralysis fraction and capture progress. Rooted build options derive from the original definition. |
| Rainforrest Tree | Complete → armed after one second → Deny → consumed | One refund per tree. Scale metal and energy by 75% of cost and the health fraction. |
| Tiger Lily | Stationary cloak → preparing → charged after 900 frames → 270-frame burst | Damage interrupts preparation and postpones charging for 150 frames. Movement or firing reveals the unit. The native cloak command controls concealment. |
| Terrain | Idle → snapshot on demand → publish 64 tiles → idle | Keep water offset separate from underlying ground. A submerged drill pauses. Removing the last drill allows idle work to stop. |

## Tuning record

These are development settings for local skirmishes. Test alternative maps and opponents before treating them as competitive defaults.

| Change | Evidence and intention |
|---|---|
| Restore 850 metal for the nursery. Remove energy production, metal conversion and temporary storage from both infantry eggs. | A commented-out cost made a core plant effectively free. Stockpiling eggs created a power source. Keep economic production on the colony and its trees. |
| Nursery build time 50 → 30. Concaterpillar reach 50 → 110. | Helpers could stall outside working range. The 162-unit-long model could barely approach its job. A rear site stalled at 4% in one trial. Frontier again uses reachable forward sites. |
| Phoenix retains six missiles. Reload 5 → 15 seconds, area 100 → 48, default damage 450 → 190 and heavy damage 350 → 160. | Two reload declarations disagreed. The last one let the HQ wipe repeated attacking groups. A direct individual hit no longer kills a fresh 240 HP trooper. |
| Tiger Lily strikes every 27 frames normally and every nine during ambush. | The weapon and scripted cooldown were both zero. The charge loop never started. A timed ambush now has a payoff, with progress displayed on the panel. |
