function gadget:GetInfo()
    return {name="jw_guiReciver",desc="Commander and tactical zone orders",layer=0,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local zones={TZ="triggerzone",AZ="actionzone",RZ="reservoirzone"}
local removable={}
for _,name in pairs(zones) do removable[UnitDefNames[name].id]=true end
function gadget:RecvLuaMsg(msg,player)
    local _,active,spectator,team=Spring.GetPlayerInfo(player)
    if not active or spectator or not team then return end
    local target,upgrade=msg:match("^UPG|(%d+)|([A-Z]+)$")
    if upgrade then
        local id=GG.ComEnders and GG.ComEnders[team]
        if id and id==tonumber(target) and Spring.GetUnitTeam(id)==team and Spring.GetUnitIsDead(id)==false then
            local env=Spring.UnitScript.GetScriptEnv(id)
            if env and env.theActualUpgrade then
                Spring.UnitScript.CallAsUnit(id,env.theActualUpgrade,upgrade)
            end
        end
        return
    end
    local kind,x,z=msg:match("^DEA|([A-Z]+)|([%d%.]+)|([%d%.]+)$")
    x,z=tonumber(x),tonumber(z)
    if not x or not z or x>Game.mapSizeX or z>Game.mapSizeZ then return end
    if zones[kind] then
        GG.UnitsToSpawn:PushCreateUnit(zones[kind],x,Spring.GetGroundHeight(x,z),z,0,team)
    elseif kind=="DEL" then
        for _,id in ipairs(Spring.GetUnitsInCylinder(x,z,50,team)) do
            if removable[Spring.GetUnitDefID(id)] then Spring.DestroyUnit(id,false,true) end
        end
    end
end
