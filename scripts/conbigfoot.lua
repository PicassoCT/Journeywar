include "createCorpse.lua"
include "lib_OS.lua"
include "lib_UnitScript.lua"
include "lib_Animation.lua"
include "lib_Build.lua"


--unitPieces
local nanopiece = piece "nanopiece"
local center = piece "center"
local conBigFoot = piece "ConBigFoot"
local conbigfee1 = piece "conbigfee1"
local conbigfee0 = piece "conbigfee0"
local boolbuilding = false
SIG_BUILD = 2
SIG_STOP= 4
local boolMoving = false


function moveStateCheck()
    while (true) do

        while (boolMoving == true) do
            Sleep(250)
            Show(conbigfee0)
            Hide(conbigfee1)
            Sleep(250)
            Show(conbigfee1)
            Hide(conbigfee0)
        end


        Sleep(150)
    end
end



function script.StartMoving()
    boolMoving = true
end

function script.StopMoving()

    boolMoving = false
end

function hunkerDown()
Signal(SIG_STOP)
SetSignalMask(SIG_STOP)
	setSpeedEnv(unitID,0.0)
	Move(center,y_axis,-7,12)
	Sleep(3000)
	Move(center,y_axis,0,12)
	setSpeedEnv(unitID,1.0)
	--set Last Command Active again
	
end

function script.HitByWeapon(x, z, weaponDefID, damage)
	StartThread(hunkerDown)
	return damage
end


function script.Create()
    Hide(conbigfee0)
    StartThread(moveStateCheck)
    StartThread(builderHealing,"jhealjourney")
end

function script.Killed(recentdamage)
    createCorpseJUnitGeneric(recentdamage)
    return 1
end

include "lib_lifebuilder.lua"

function script.Activate()
    boolHealingActive = true
    return 1
end

function script.Deactivate()
    boolHealingActive = false
    return 0
end


function script.StopBuilding()
    boolbuilding = false
    Signal(SIG_BUILD)
    SetUnitValue(COB.INBUILDSTANCE, 0)
    Turn(center, y_axis, 0, 6)
    WaitForTurn(center, y_axis)
end

function script.StartBuilding(heading, pitch)
    Turn(center, y_axis, heading, 3)
    WaitForTurn(center, y_axis)
    boolbuilding = true
    Signal(SIG_BUILD)
    StartThread(consumeBuildHealth,SIG_BUILD)

    SetUnitValue(COB.INBUILDSTANCE, 1)
end


Spring.SetUnitNanoPieces(unitID, { nanopiece })


--------BUILDING---------