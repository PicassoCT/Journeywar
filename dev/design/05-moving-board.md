# The battlefield is a resource

CentrAIl is a bunkered city. Its infrastructure holds territory and concentrates risk. The Journeyman colony can spread, shed a position and move its production. Test these factions by asking where each can live after ten minutes of fighting. A casualty ledger alone misses what happened to the board.

## Mining has a footprint

The Metalldiggester crosses open ground, settles and lowers the surface. The Drill Tree raises it and makes nearby ground hazardous. Water changes which sites are viable. Check both drills in the same game. Pack up the machine and suspend the tree. The old terrain changes should remain, and the next terrain update should respect the new operating state. A failed conversion must leave a living unit. Health and experience belong to the machine through both conversions.

## The person in the machine

Building the hangar is a warning. Confirming insertion binds the player's life to the suit. A protected city becomes the support base for a single exposed hero fighting a distributed swarm. A pilot can buy Lazarus charges. Death with no reserve ends the team's game, even with an intact city. Returning to the strategy camera cannot undo that risk.

Warn at build placement, on hangar completion and at insertion. Leave time to refuse. Show hull, ammunition, stability and remaining Lazarus charges in direct control. Make changing back to strategy immediate. A player should be able to direct the army again without leaving the mech firing at the last cursor position.

## Direct control

Use the [MCL shooter key layout](https://github.com/SpringMCLegacy/SpringMCLegacy/blob/17432fd932c4fc1a7bc74105446fd01c80f5366b/LuaUI/Widgets/gui_shooter_control.lua) as the input reference. Keep simulation, aim validation, ability costs and weapon readiness in Journeywar. The player supplies intent. The simulation owns its movement, visibility, ammunition and installed ranks. Release control on death, transfer, player loss or stale input. Re-enter deliberately after a Lazarus return.
