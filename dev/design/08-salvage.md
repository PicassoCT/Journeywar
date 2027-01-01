# The return haul

A Safarisniper turns a kill into a second journey. The player chooses a route and can cut the load loose if the sniper has to fight. Reuse Recoil's load and unload orders, the existing targets, the original one-life rules and the Industrial Complex's 420-unit collection circle.

* Launch the hook at the remains, then take up the cable. Pay out slack on a close pickup. Only a stretched line pulls. Leave the remains where they settle when released and reel in the empty hook.
* Give the load momentum in world space. A turn sweeps the load around the inside of a bend. Sample the footprint on the live height map for pitch, roll, grip and downhill acceleration. A taut line carries some of that downhill force back to the wheels. Keep braking, pathfinding and steering under engine control.
* Use the linked meshes to show the line sagging and riding over humps. Scrape only while sliding. Distinguish broken metal from flesh at impact and in the grinder.
* A load on the cable remains the driver's responsibility. Reserve a loose load for one crane, check it again on arrival and transfer it once to the belt. Losing a load or a factory must release the reservation. Pay the existing immediate return once at consumption.
* Strider feet also meet the moving board. Probe down onto low, solid collision surfaces at each stance and landing point. Ignore the walker itself, carried objects and inaccessible roofs. Keep the chassis on the terrain and leave blocking, damage and paths to the engine.

Check flat starts, slack, bends, uphill strain, downhill creep, rolling ground, a disappearing load and two competing factories. Exercise the mesh tips on a low roof, a tall obstacle and a support that leaves. Use deterministic script checks first and run the isolated Recoil fixture when the shared machine is free.

## Tuning and verification

The cable pays out to 84 map units for compact cargo and 116 for long biological remains. Effective weights distinguish infantry, light debris and heavy wrecks because the wreck definitions share the same engine mass. Rolling resistance and friction are tuned in simulation frames. At low speed the downhill impulse accumulates until it exceeds Recoil's impulse threshold. At driving speed a taut cable can lower top speed by up to 27 percent. Releasing it restores the previous limit.

The tripod accepts solid surfaces up to 30 map units above the local terrain. The visible feet can rest on a low roof when the chassis can get close enough. The foot probe does not make a building traversable or apply crush damage.

From the game directory, run `python3 dev/tests/strider-model.py` and `python3 dev/tests/strider-model.py --salvage` for script and S3O checks. They use simulated engine calls. The separate `tests/tow.sh` scenario in JourneywarDev checks real transport orders, hillside slip, crane handoff, a car with two collision heights and simulation speed in a capped Frontier match. Use the shared machine guard for this scenario.
