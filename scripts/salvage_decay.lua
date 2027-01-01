-- Loose scraps stay at the original kill site. Keep the main wreck alive
-- on a cable or conveyor, then resume its remaining lifetime on release.
function salvageDecay(center,fragments,lifetime,depth,speed,onPickup)
    local x,_,z=Spring.GetUnitPosition(unitID)
    local last=Spring.GetGameFrame()
    local sinking=false
    local cleared=false
    while true do
        local now=Spring.GetGameFrame()
        local held=Spring.GetUnitTransporter(unitID)
        if not cleared then
            local px,_,pz=Spring.GetUnitPosition(unitID)
            if held or (px-x)^2+(pz-z)^2>1 then
                for _,fragment in ipairs(fragments) do Hide(fragment) end
                cleared=true
                if onPickup then onPickup() end
            end
        end
        if held then
            if sinking then
                Move(center,y_axis,0,20)
                sinking=false
            end
        else
            lifetime=lifetime-(now-last)
            if lifetime<=0 then
                if not sinking then
                    Move(center,y_axis,-depth,speed)
                    sinking=true
                elseif not Spring.UnitScript.IsInMove(center,y_axis) then
                    Spring.DestroyUnit(unitID,false,true)
                    return
                end
            end
        end
        last=now
        Sleep(cleared and 500 or 200)
    end
end
