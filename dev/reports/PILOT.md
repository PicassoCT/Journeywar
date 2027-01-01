# Direct control and mining trials

31 December 2026 · Recoil 105.1.1-3898-g8504da9 · Red Comet Remake 1.7

## ComEnder

The [pilot card](../design/06-pilot-controls.md) covers the bindings, the life contract and the Lazarus exception. The graphical hangar trial showed the [warning before confirmation](hangar.png) and checked all 21 upgrade caps. The separate [equipment report](COMENDER.md) describes the earlier weapon and AI trials.

In the direct-control trials, a temporary widget drove the field panel's input handlers. The simulation recorded the chassis position, heading, pilot, fire group, shots, sensor mode and jump cooldown. Forward movement held its course after the steering fix. Reverse preserved the chassis heading. Switching to chase view, firing the SMG, locking onto the enemy hangar, using jets, targeting a jump and returning to strategy were observed across the runs. Releasing control cleared the weapon targets and restored the previous fire policy.

Later runs added a fire-group edit and stricter assertions. The group edit was recorded, but the last two software-rendered runs timed out, one in the chase view and one during loading. The full set of graphical assertions still needs a single uninterrupted pass. The eight isolated Lua checks passed, including ownership, invalid input, timeout, transfer and weapon release.

The tractor check captured the target, recorded flight at frame 340, confirmed death by frame 450 and observed the Firedancer sacrifice. In the later mixed combat trials, slot 13 sometimes failed to acquire the aircraft despite clear visibility and line of fire. Earlier runs had fired all 14 slots. Anti-air reliability remains open.

## Moving terrain

The deployed Metalldiggester lowered the sample by one height unit. The active Drill Tree raised its sample by one. Both readings held while the rig was packed and the tree paused. Resuming the tree raised its sample a second time. The machine kept 50% health and one experience point through deployment and packing.

## Simulation

The last headless Frontier game reached the 10,800-frame cap in 11.776 seconds of simulation wall time, about 917 simulation frames per second. The sides recorded 8 and 12 qualifying kills. Neither won by elimination before the cap. This measures simulation throughput on one machine and excludes loading. See the [earlier balance trials](RESULTS.md) for the other starts.
