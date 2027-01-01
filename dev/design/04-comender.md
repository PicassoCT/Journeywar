# ComEnder • a one-way contract

The civilian at the controls has just agreed to enter the battlefield in person. Keep the hangar warning, two deliberate decisions and the penalty for losing the suit. Show when the second decision is ready. Spare the player a guess about which toggle to press.

Group upgrades by purpose. Use Habanero's angled command surfaces, the Citadell cyan edge, amber for weapons and a visible cost. Show installed ranks, caps, insufficient experience, ammunition and stability. A purchase spends one whole experience point once. The server owns the transaction. Preserve the suit's physical changes as equipment is installed.

Keep the starter SMG and the three grenade stages. A shotgun installation enables the associated tractor. Getting hit charges scrap. An empty magazine or lost target must never leave the other weapons permanently locked. Give emergency ejection and Lazarus separate roles. Ejection is a low-health escape. Lazarus consumes one reserve life, returns the suit to friendly territory and leaves the next fatal hit decisive once reserves are gone.

Verify deployment, accepted and rejected purchases, damage, firing, empty ammunition, reload and death in Recoil. Check both the command panel and the upgrade surface on screen. Keep free experience, target dummies and automated input inside temporary test fixtures.

## Playing the suit

1. Select the CentrAIl Citadell. Place a ComEnder Mech Hangar and put the construction trains on Guard there. The hangar costs 1,200 metal and 900 energy. Budget for energy use during the warning.
2. Select **Arm**. Read the pilot contract. After about 24 game seconds select **Confirm** to accept the risk. Insertion takes another 22 seconds. The loss of your last suit will cost your team the match.
3. Select the ComEnder and open **Upgrades**. Cyan cards change the suit. Amber cards fit armament. SMG I comes installed. Hover a card for its effect. Each lit segment is an installed rank. Click a card to buy one rank, then use **Back to orders** or Esc.
4. Watch ammunition and stability. Weapons pause below one stability or when the next shot costs more ammunition than you have left. Rest between volleys to recover stability. Walk within 125 map units of a completed friendly hangar or Citadell for ammunition.
5. The scrap gun charges on damage. Its tractor needs an explicit attack order on a light enemy in reach. Once the panel reports a load, order an attack on a point to launch it. Attack ground with care around friendly troops.

## Tuning decisions

* Apply armour to damage received. Each rank adds 25% effective hull against ordinary weapon damage, at the cost of 5% base walking speed. Recoil recalculates the displayed health pool as experience changes.
* Extra weapon ranks shorten reload. Grenades swap launchers instead, so installing III leaves only III firing. The live catalogue in [gamedata/comender.lua](../../gamedata/comender.lua) contains all caps and descriptions.
* An installed eject pod responds to a survivable hit below one quarter health. Jump up to 120 map units per rank toward the start, then recover for 30 seconds. Lazarus works on fatal damage. Consume a charge and return after three seconds with installed ranks and a full magazine. Unspent XP stays with the old suit.
* A second hangar can resupply the pilot. Only one suit is deployed per team. Recheck availability immediately before insertion, including during a Lazarus return.

## Progression after the pilot trials

A combat kill on light infantry yielded roughly 0.01 XP in the first field test. At one XP per rank, that made even a first purchase unlikely. The suit now earns an extra fifth of an XP for each finished, mobile, armed enemy non-builder it kills. Allied units, Gaia and unfinished targets do not qualify. Native XP remains in effect and also influences the displayed health pool. Spending a rank can reduce that native bonus. The upgrade panel shows the fractional balance.

The optional pilot opening directs the ComEnder to cover the approach to the opposing headquarters. The AI tries the sniper first, then Lazarus. Ordinary Frontier matches retain the infantry opening. Compare the [pilot results](../reports/COMENDER.md) before further tuning.
