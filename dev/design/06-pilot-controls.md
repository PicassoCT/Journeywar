# ComEnder pilot card

**Your last death costs the team the match.** Each purchased Lazarus charge lets the suit return once. Switching cameras, handing the suit back to the strategy interface and parking it at home all leave the contract in force.

Build a **ComEnder Mech Hangar** at the CentrAIl Citadell. The contract appears when placing the hangar. Select **Arm**, read the warning and wait about 24 game seconds. Choose **Confirm** when ready. Insertion takes another 22 seconds. The hangar can resupply the suit. Losing the hangar is different from losing the pilot.

Select the ComEnder alone and press **E** or click **Pilot [E]**. Taking the controls stops queued orders. On exit you regain the previous camera and fire policy. Give a fresh order or open **Upgrades** to spend XP. The first weapon is the SMG. Use the close view to check a lane and the tactical view to pick targets around your feet.

![Direct drive and remaining lives](../reports/pilot-controls.png)

| Input | Effect |
|---|---|
| E | Enter or return to strategy. Esc also returns unless cancelling a jump. |
| W / S | Drive ahead or back up along the chassis heading. |
| A / D | Turn the legs left or right. The torso aims independently. |
| Shift / Ctrl | Run forward or walk at half speed. Hold both for normal speed. |
| Mouse / left button | Aim at the ground or a visible enemy. Hold to fire the chosen weapons. |
| Right button / wheel | Hold to pan the tactical view or zoom in toward the pointer in chase view. Scroll to adjust distance. |
| V / F | Switch tactical and chase cameras. In chase, put the pointer over a visible enemy and press F to lock. Press again to unlock. A lost contact drops the lock. |
| R | Cycle radar, stealth and passive. Stealth requests the suit's cloak and has its usual energy cost. |
| 1 through 7 | Pick a fire group. Each entry into direct control starts in group 1. |
| N or 0 | All eligible weapons. |
| Alt or H | Hold to edit a group. Select a number and click a weapon to include or remove it. While holding H, drag the panel title or scroll to resize. Edits last for the current UI session. |
| J | With an eject pod, choose a landing point and left-click within range. Right-click or Esc cancels. |
| Space | Hold for thrust and steer with WASD. Release to drop or pulse during the initial burn. |

![Chase view with the cannon offset from the sight](../reports/pilot-chase.png)

## Firing and survival

The default groups are **1** all, **2** SMG and scrap gun, **3** grenades and Razor, **4** sniper, **5** Eater, flare, slicer and Tangle, **6** rockets and **7** tractor. A dim weapon needs its upgrade. Group membership never bypasses range, target type, recoil recovery, ammunition or the installed grenade stage. Aim the tractor at a light enemy in reach. Once loaded, release fire, point at the destination and click again.

![Selecting a group and its weapons](../reports/pilot-groups.png)

A manual jump and the automatic low-health escape spend the **same 30-second cooldown**. Reach is 120 map units per pod rank. The suit uses the last valid landing point if the destination is blocked. A spent pod can leave you exposed. Only Lazarus saves a fatal hit. After a return, select the replacement and press E again.

The input layout follows [MechWarrior Legacy's shooter widget](https://github.com/SpringMCLegacy/SpringMCLegacy/blob/17432fd932c4fc1a7bc74105446fd01c80f5366b/LuaUI/Widgets/gui_shooter_control.lua). Journeywar supplies the movement, weapons, upgrades, visibility, jump and recovery rules. See the [equipment guide](04-comender.md) and [test results](../reports/PILOT.md).
