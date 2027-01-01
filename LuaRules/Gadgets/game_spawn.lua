-- Based on Tobi Vollebregt's Spawn (GPL v2 or later).
function gadget:GetInfo()
    return {name="Spawn", desc="Deploy each team once", layer=0, enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local sides = VFS.Include("gamedata/sidedata.lua")
local function deploy(team)
    local _, _, dead, ai, side = Spring.GetTeamInfo(team)
    if dead then return end
    local bio = side == "journeyman"
    local faction = sides[bio and 2 or 1]
    local bot = ai and Spring.GetTeamLuaAI(team)
    local nest = bot == "Spawner AI: Exobiotics" or bot == "spawner"
    local start = nest and faction.startunitspawner or faction.startunit
    for _, name in ipairs({"citadell","beanstalk","dbeanstalk","mbeanstalk",start}) do
        if Spring.GetTeamUnitDefCount(team, UnitDefNames[name].id) > 0 then return end
    end

    local x, _, z = Spring.GetTeamStartPosition(team)
    local function snap(value, size)
        return math.max(160, math.min(size - 160, 16 * math.floor((value + 8) / 16)))
    end
    x, z = snap(x, Game.mapSizeX), snap(z, Game.mapSizeZ)
    local dx, dz = Game.mapSizeX / 2 - x, Game.mapSizeZ / 2 - z
    local horizontal = math.abs(dx) >= math.abs(dz)
    local facing = horizontal and (dx > 0 and 1 or 3) or (dz > 0 and 0 or 2)
    local function place(name, px, pz, altitude)
        return Spring.CreateUnit(name, px, Spring.GetGroundHeight(px,pz)+(altitude or 0), pz, facing, team)
    end
    local base = place(start,x,z)
    if not base then Spring.Echo("Journeywar deployment failed",team,start); return end
    if nest then
        GG.AtLeastOneSpawner = true
    else
        if not bio then
            place("ccittadeldecal",x,z)
            place("cbuildanimation",x,z)
        end
        for offset=-64,64,64 do
            local px = x + (horizontal and (dx > 0 and 112 or -112) or offset)
            local pz = z + (horizontal and offset or (dz > 0 and 112 or -112))
            local helper = place(bio and "jconcaterpillar" or "contrain",px,pz,bio and 0 or 200)
            if helper then Spring.GiveOrderToUnit(helper,CMD.GUARD,{base},{}) end
        end
    end
    for _, res in ipairs({"m","e"}) do
        local capacity = res=="m" and UnitDefNames[start].metalStorage or UnitDefNames[start].energyStorage
        Spring.SetTeamResource(team,res.."s",math.max(1500,capacity or 0))
        if Spring.GetModOptions().jwframes then Spring.Echo("JW_STORAGE",team,res,capacity) end
        Spring.SetTeamResource(team,res,0)
        Spring.AddTeamResource(team,res,1500)
    end
    Spring.Echo("JW_DEPLOY",team,start)
end

function gadget:GameStart()
    for _, team in ipairs(Spring.GetTeamList()) do
        if team ~= Spring.GetGaiaTeamID() then deploy(team) end
    end
end
