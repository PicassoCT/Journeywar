-- Both builders exchange their health for work. Healing can only spend
-- what its recipients actually need. It never targets another builder.
function consumeBuildHealth(mask)
    SetSignalMask(mask)
    while true do
        Sleep(250)
        local hp = Spring.GetUnitHealth(unitID)
        if not hp then return end
        if hp <= 1 then
            Spring.DestroyUnit(unitID,false,true)
            return
        end
        Spring.SetUnitHealth(unitID,hp-1)
    end
end

local function shareHealth(effect)
    local hp = Spring.GetUnitHealth(unitID)
    if not hp or hp<=1 then return end
    local x,_,z = Spring.GetUnitPosition(unitID)
    local patients = {}
    local team = Spring.GetUnitTeam(unitID)
    for _,id in ipairs(Spring.GetUnitsInCylinder(x,z,300,team)) do
        local def = UnitDefs[Spring.GetUnitDefID(id)]
        if def and id~=unitID and not def.isBuilding and not def.isBuilder then
            local current,maximum,_,_,progress = Spring.GetUnitHealth(id)
            if progress==1 and maximum>400 and current<maximum then
                patients[#patients+1]={id,current,maximum-current}
            end
        end
    end
    if #patients==0 then return end
    local allocation=math.floor(hp/2)/#patients
    for _,patient in ipairs(patients) do
        local id,current,missing=unpack(patient)
        local amount=math.min(missing,allocation)
        Spring.SetUnitHealth(id,current+amount)
        hp=hp-amount
        local px,py,pz=Spring.GetUnitPosition(id)
        Spring.SpawnCEG(effect,px,py+25,pz,0,1,0)
    end
    Spring.SetUnitHealth(unitID,hp)
end

function builderHealing(effect, onStart)
    while select(5,Spring.GetUnitHealth(unitID))<1 do Sleep(100) end
    while true do
        while not boolHealingActive do Sleep(200) end
        if onStart then StartThread(onStart) end
        while boolHealingActive do
            shareHealth(effect)
            Sleep(750)
        end
    end
end
