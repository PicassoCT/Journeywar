function widget:GetInfo() return {name="Direct pilot input test",handler=true,layer=901,enabled=true} end
if Spring.GetModOptions().jwfixture~="cockpit" then return false end
local id
function widget:GameFrame(f)
    local p=widgetHandler:FindWidget("Journeywar field commands")
    if not p then return end
    local function press(key) p:KeyPress(string.byte(key),{},false) end
    local function release(key) p:KeyRelease(string.byte(key),{}) end
    if f%90==0 then Spring.Echo("DRIVE_VIEW",f,Spring.GetCameraState().name,Spring.GetSelectedUnits()[1],Spring.GetMouseState()) end
    if f==8 then Spring.SendCommands({"setmaxspeed 7","setspeed 7"})
    elseif f==100 then id=Spring.GetTeamUnitsByDefs(0,UnitDefNames.ccomender.id)[1]; Spring.SelectUnitArray({id})
    elseif f==145 then press("e")
    elseif f==220 then press("w")
    elseif f==300 then p:KeyPress(304,{},false)
    elseif f==370 then p:KeyRelease(304,{}); release("w")
    elseif f==420 then press("s")
    elseif f==520 then release("s")
    elseif f==560 then press("d")
    elseif f==625 then release("d")
    elseif f==650 then press("3")
    elseif f==690 then press("2"); Spring.WarpMouse(615,410); p:MousePress(615,410,1)
    elseif f==814 then p:MouseRelease(615,410,1); Spring.WarpMouse(512,360)
    elseif f==930 then press("r")
    elseif f==990 then press("h")
    elseif f==1040 then Spring.SendCommands("screenshot png")
    elseif f==1120 then p:MousePress(350,193,1); p:MouseRelease(350,193,1)
    elseif f==1150 then release("h"); press("v")
    elseif f==1310 then Spring.SendCommands("screenshot png")
    elseif f==1410 then press("v"); press("r")
    elseif f==1480 then press(" "); press("w")
    elseif f==1506 then release(" "); release("w")
    elseif f==1600 then press("e")
    elseif f==1720 then press("e")
    elseif f==1850 then Spring.SelectUnitArray({})
    elseif f==2200 then Spring.SelectUnitArray({id})
    elseif f==2250 then press("e")
    elseif f==2320 then
        local target=Spring.GetGameRulesParam("test_target")
        local x,y,z=Spring.GetUnitPosition(target)
        local px,py=Spring.WorldToScreenCoords(x,y+15,z)
        Spring.Echo("DRIVE_TRACE",px,py,Spring.TraceScreenRay(px,py,false,true))
        press("2")
        Spring.WarpMouse(px,py)
        press("v")
        press("f")
        p:MousePress(px,py,1)
    elseif f==2430 then p:MouseRelease(512,360,1); press("v"); Spring.WarpMouse(512,360)
    elseif f==2510 then press("j")
    elseif f==2570 then p:MousePress(554,360,1)
    elseif f==2610 then p:MouseRelease(554,360,1)
    elseif f==2700 then press("e")
    elseif f==2860 then Spring.Echo("DRIVE_END",Spring.GetCameraState().name) end
end
