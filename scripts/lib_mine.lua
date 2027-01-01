-- One conversion at a time. Never reclaim a rig that failed to change form.
local converting=false
function changeMineForm(name)
    if converting or Spring.GetUnitIsBeingBuilt(unitID) then return false end
    converting=true
    local x,y,z=Spring.GetUnitPosition(unitID)
    local replacement=Spring.CreateUnit(name,x,y,z,Spring.GetUnitBuildFacing(unitID) or 0,Spring.GetUnitTeam(unitID))
    if replacement and transferUnitStatusToUnit(unitID,replacement) then
        Spring.DestroyUnit(unitID,false,true)
        return true
    end
    if replacement then Spring.DestroyUnit(replacement,false,true) end
    converting=false
    return false
end
