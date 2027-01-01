-- An unpaid, abandoned egg must never produce a soldier. Keep the egg
-- alive through a unit-cap failure so it can hatch when space opens.
function hatch(name, emitter)
    local child
    repeat
        local x,y,z = Spring.GetUnitPosition(unitID)
        child = Spring.CreateUnit(name,x,y,z,0,Spring.GetUnitTeam(unitID))
        if not child then Sleep(1000) end
    until child
    transferOrders(unitID,child)
    EmitSfx(emitter,1024)
    Spring.DestroyUnit(unitID,false,true)
end
