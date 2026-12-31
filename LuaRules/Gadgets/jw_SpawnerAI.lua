function gadget:GetInfo()
    return {name="Spawner AI: Exobiotics",desc="Grow nests along the front",layer=82,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local rosters={
    journeyman={"jgeohive","jbeehive","jghostdancer","jpoisonhive"},
    centrail={"goildrum","gzombspa","coverworldgate"},
}
local bots={}
function gadget:Initialize()
    for _,team in ipairs(Spring.GetTeamList()) do
        local name=Spring.GetTeamLuaAI(team)
        if name=="Spawner AI: Exobiotics" or name=="spawner" then
            local side=select(5,Spring.GetTeamInfo(team))
            bots[team]={choices=rosters[side] or rosters.centrail,debt=0}
        end
    end
    if not next(bots) then gadgetHandler:RemoveGadget() end
end

local function place(team,bot,enemies)
    local ax,_,az=Spring.GetTeamStartPosition(team)
    local bx,_,bz=Spring.GetTeamStartPosition(enemies[math.random(#enemies)])
    local name=bot.choices[math.random(#bot.choices)]
    for i=1,32 do
        local t=math.random(20,80)/100
        local x=ax+(bx-ax)*t+math.random(-300,300)
        local z=az+(bz-az)*t+math.random(-300,300)
        if x>64 and z>64 and x<Game.mapSizeX-64 and z<Game.mapSizeZ-64 then
            local y=Spring.GetGroundHeight(x,z)
            if y>0 and #Spring.GetUnitsInCylinder(x,z,90)==0 then
                if Spring.CreateUnit(name,x,y,z,1,team) then return true end
            end
        end
    end
end

function gadget:GameFrame(frame)
    if frame==0 or frame%9000~=0 then return end
    for team,bot in pairs(bots) do
        if select(3,Spring.GetTeamInfo(team)) then
            bots[team]=nil
        else
            local foes={}
            for _,enemy in ipairs(Spring.GetTeamList()) do
                if enemy~=Spring.GetGaiaTeamID() and not Spring.AreTeamsAllied(team,enemy)
                    and not select(3,Spring.GetTeamInfo(enemy)) then foes[#foes+1]=enemy end
            end
            if #foes>0 then
                local budget=math.floor(4*math.abs(math.sin(frame/10000)))+bot.debt
                bot.debt=0
                for i=1,budget do
                    if not place(team,bot,foes) then bot.debt=math.min(4,bot.debt+1) end
                end
            end
        end
    end
end
