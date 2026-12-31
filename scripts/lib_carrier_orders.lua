-- Factory rally orders are persistent. Send a newly changed route to its
-- carrier once, without continually resetting the carrier's pathfinder.
function transferCommands()
    local previous, parent
    while true do
        Sleep(250)
        local link = GG.JFactorys and GG.JFactorys[unitID]
        local carrier = link and link[1]
        if carrier and Spring.ValidUnitID(carrier) then
            local queue = Spring.GetUnitCommands(unitID, -1) or {}
            local last = queue[#queue]
            local tag = last and last.tag
            if tag ~= previous or carrier ~= parent then
                local x, _, z = Spring.GetUnitPosition(carrier)
                local sent = false
                for _, cmd in ipairs(queue) do
                    local p = cmd.params
                    if cmd.id == CMD.MOVE and p[3] and
                        (sent or (x-p[1])^2 + (z-p[3])^2 > 165^2) then
                        Spring.GiveOrderToUnit(carrier, CMD.MOVE, p, sent and {"shift"} or {})
                        sent = true
                    end
                end
                if previous and not sent then Spring.GiveOrderToUnit(carrier,CMD.STOP,{},{}) end
                previous, parent = tag, carrier
            end
        end
    end
end
