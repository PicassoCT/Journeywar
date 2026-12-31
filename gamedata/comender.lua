-- Shared by the unit script, the synced message receiver and the field panel.
-- Ranks are purchases, except that the suit ships with SMG I.
local list={
    {"SPEED","Drive",2,"+25% walking speed per rank."},
    {"ARMOR","Armour",4,"+25% effective hull per rank. Each plate costs 5% walking speed."},
    {"STABILITY","Stability",4,"Adds a pair of legs and increases recoil recovery."},
    {"AMMO","Magazine",4,"Adds 50 rounds of capacity. Resupply at a hangar or Citadell."},
    {"SENSORS","Optics",8,"Extends line of sight by 350 per rank."},
    {"RADAR","Radar",5,"Extends radar by 250 per rank."},
    {"STEALTH","Stealth",4,"Offsets one energy per second of cloak upkeep per rank."},
    {"AMMOFAC","Ammo plant",5,"Regenerates 0.1 rounds per second per rank."},
    {"EJECTPOD","Eject pod",3,"J targets a jump. Hold Space for jets. Auto-escape below 25% shares the 30s cooldown. +120 range per rank."},
    {"LAZARUS","Lazarus",3,"Spend one charge on death to return near your start. Lose the last suit and your team falls."},
    {"SUBMG","SMG",3,"Short-range automatic fire against ground and air.",{5},1},
    {"SHOTGUN","Scrap gun",3,"Damage charges the shotgun. Includes the short-range tractor.",{7,8}},
    {"GRENADE","Grenades",3,"Replace the launcher with a longer-range grenade at each rank.",{1,2,3}},
    {"SNIPER","Sniper",3,"Long-range cannon for ground targets.",{4}},
    {"EATER","Eater",3,"Launch a harvesting rocket.",{6}},
    {"FLARE","Flare",3,"Fire a flare at a ground target.",{9}},
    {"SLICER","Slicer",3,"Cut into a ground unit with the field scoop.",{10}},
    {"RAZOR","Razor",3,"Launch a razor drone grenade.",{11}},
    {"TANGLE","Tangle",3,"Link nearby victims to the first target.",{12}},
    {"AROCKET","Anti-air",3,"Guided rockets engage aircraft only.",{13}},
    {"GROCKET","Ground",3,"Long-range strike against ground and water targets.",{14}}
}
local keys,slots={},{}
for i,row in ipairs(list) do
    local entry={key=row[1],label=row[2],cap=row[3],tip=row[4],slots=row[5],start=row[6] or 0}
    if entry.slots and entry.key~="GRENADE" then
        entry.tip=entry.tip.." Higher ranks shorten reload."
    end
    list[i],keys[entry.key]=entry,entry
    for _,n in ipairs(entry.slots or {}) do slots[n]=entry end
end
keys.SMG=keys.SUBMG
return {list=list,keys=keys,slots=slots,killsPerRank=5}
