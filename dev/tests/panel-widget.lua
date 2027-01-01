function widget:GetInfo()
    return {name="Local ComEnder UI test",enabled=true,handler=true,layer=900}
end
if Spring.GetModOptions().jwfixture~="panel" then return false end
local suit,hangar,phase=nil,nil,-3
local function rank(key) return Spring.GetUnitRulesParam(suit,"jw_rank_"..key) end
function widget:DrawScreen()
    local frame=Spring.GetGameFrame()
    if frame<100 then return end
    local panel=widgetHandler:FindWidget("Journeywar field commands")
    if not panel then return end
    local w,h=widgetHandler:GetViewSizes()
    local s=math.min(1.42,w/1080,h/740)
    local function click(x,y) return panel:MousePress(x*s,y*s,1) end
    if phase==-3 then
        hangar=Spring.GetTeamUnitsByDefs(0,UnitDefNames.comendbonker.id)[1]
        Spring.SelectUnitArray({hangar})
        phase=-2
    elseif phase==-2 and frame>210 then
        Spring.Echo("COM_ARM",click(240,63))
        phase=-1
    elseif phase==-1 and Spring.GetUnitRulesParam(hangar,"jw_hangar")==2 and frame>1100 then
        Spring.Echo("COM_CONFIRM",click(240,63))
        phase=0
    elseif phase==0 then
        suit=Spring.GetTeamUnitsByDefs(0,UnitDefNames.ccomender.id)[1]
        if not suit then return end
        Spring.SelectUnitArray({suit})
        Spring.SetCameraState({name="ta",mode=1,px=1940,py=Spring.GetGroundHeight(1650,2930),pz=2930,height=735},0)
        phase=1
    elseif phase==1 and frame>2000 then
        local shape=WG.Chili.HabaneroButton:FieldShape(100,50,10)
        Spring.Echo("COM_SHAPE",not shape:HitTest(1,1),not not shape:HitTest(50,25))
        Spring.Echo("COM_OPEN",click(240,63))
        phase=2
    elseif phase==2 and frame>2150 then
        click(58,190)
        click(152,190)
        click(240,190)
        click(57,125)
        local weapon=math.floor(w/s*0.46)+50
        click(weapon,190)
        click(weapon+(w/s-18-math.floor(w/s*0.46)-10)/6*3,190)
        phase=3
    elseif phase==3 and frame>2450 then
        Spring.Echo("COM_PANEL",rank("SPEED"),rank("ARMOR"),rank("STABILITY"),rank("RADAR"),rank("SUBMG"),rank("SNIPER"),Spring.GetUnitExperience(suit))
        phase=4
    elseif phase==4 and frame>2750 then
        Spring.Echo("COM_CLOSE",click(w/s-100,280))
        phase=5
    end
end

function widget:GameFrame(f)
    if f==2520 then Spring.SendCommands("screenshot png") end
end
