# Simulation and test design

## Contracts for a playable skirmish

1. Resolve each living team independently. Keep scenario headquarters, ignore Gaia and assign the selected faction to humans and ordinary bots. Only spawner mode may substitute a nest. Give a new team its opening reserve exactly once. Preserve storage it has already earned.
2. Keep rules in synced Lua and presentation in the client. A scheduled action is either waiting, running, completed or cancelled. A callback can create or cancel another action. Never lose work in the bucket currently being drained. Free state on both exits.
3. For a unit changing form, identify who owns the transition, what happens to health and orders, and what happens if either unit dies. A mobile headquarters must have a path back to production. Avoid deciding defeat from temporary gaps in a transformation.
4. Victory belongs to an ally team. Exclude spectators and neutral scenery. Count combat and construction separately from decals or effects. Keep test timeouts distinct from wins.

## Evidence before tuning

Start the untouched working copy on the available Recoil build. Record the first failure. Fix load errors before interpreting zero production or a short match. Exercise both sides through normal build commands. A separate controlled combat trial can isolate a broken weapon or a price mismatch. Keep any spawned test armies out of ordinary play.

Swap start positions. Log simulation frames, deployed units, casualties, resources and outcome. Check whether a disparity comes from invalid orders, terrain, broken scripts or unequal starting assets before changing a weapon. Re-run the same trial after each material change. Avoid extrapolating from a short series to the whole tech tree.

Measure elapsed time between simulation markers with rendering off. Include the frame count and speed limit. Separate loading time from simulation throughput. Test the graphical client independently. Keep launch scripts, settings and evidence with the development copy.

## Repair order

Recoil boot → team creation → construction and orders → combat → end conditions. Exercise the event scheduler with sparse frames, cancellation and nested actions. Review the existing todo.txt and Documents/Todo.txt as leads, including the storage complaint, drill trees in water and the wolf losing its target. Preserve unrelated work and keep a list of untested branches.
