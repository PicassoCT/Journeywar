function widget:GetInfo()
    return {name="Local benchmark",desc="Accelerate isolated spectator tests",layer=0,enabled=true}
end
local cap = tonumber(Spring.GetModOptions().jwframes)
function widget:Initialize()
    if not cap or (not Spring.GetSpectatingState() and Spring.GetConfigInt("JWCapture",0)~=1) or Spring.GetConfigInt("JWBenchmark",0)~=1 then
        widgetHandler:RemoveWidget()
    end
end
function widget:GameFrame(f)
    if (f==90 or f==890) and Spring.GetConfigInt("JWCapture",0)==1 then
        local bio=select(5,Spring.GetTeamInfo(Spring.GetMyTeamID()))=="journeyman"
        local plant=bio and UnitDefNames.jmovingfac1 or UnitDefNames.cfclvl1
        Spring.Echo("JW_COMMANDS",#Spring.GetActiveCmdDescs(),Spring.GetCmdDescIndex(-plant.id))
    end
    if f==900 and Spring.GetConfigInt("JWCapture",0)==1 then Spring.SendCommands("screenshot png") end
    if f==2 then Spring.SendCommands({"setmaxspeed 40","setspeed 40"}) end
    if f==cap then Spring.Echo("JW_STOP",f); Spring.SendCommands("quitforce") end
end
function widget:GameOver() Spring.SendCommands("quitforce") end
