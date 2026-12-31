
-- TODO: fix parting Code for 16 pieces -- also distribute maploading over same period --integrate mapparts created



--- - file: Land_Lord.lua
-- brief: spawns start unit and sets storage levels
-- author: Andrea Piras
--
-- Copyright (C) 2010,2011.
-- Licensed under the terms of the GNU GPL, v2 or later.
--
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
function gadget:GetInfo()
    return {
        name = "LandLord ",
        desc = "Recives the terraFormInformation. applies the actuall terraforming, informs Units about the currentWaterLevelOffset",
        author = "PicassoCT",
        date = "7 b.Creation",
        license = "GNU GPL, v2 its goes in all fields",
        layer = 0,
        enabled = true -- loaded by default?
    }
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

-- synced only
if (gadgetHandler:IsSyncedCode()) then
    VFS.Include('scripts/lib_UnitScript.lua', nil, VFSMODE)

    GG.boolForceLandLordUpdate = false
    --------------------------------------------------------------------------------
    --------------------------------------------------------------------------------
    -- TODO Function that allows the insertion of various terraindeformations




    --various Tools
    function isWithinCircle(squareSideDimension, circleRange, xCoord, zCoord)

        local LifeHalf = (squareSideDimension / 2)

        local newCubic = 0.7071067811865475 * (circleRange - LifeHalf)

        negCircleRange = (-1 * circleRange) + LifeHalf

        --checking the most comon cases |Coords Outside the Circlebox
        if xCoord > circleRange + LifeHalf or xCoord < negCircleRange then
            return false
        end

        if zCoord > circleRange + LifeHalf or zCoord < negCircleRange then
            return false
        end

        negNewCubic = -1 * newCubic + LifeHalf


        --checking everything within the circle box
        if (xCoord < newCubic and xCoord > negNewCubic) and (zCoord < newCubic and zCoord > negNewCubic) then
            return true
        end


        -- very few cases make it here.. to the classic, bad old range compare
        distDance = math.sqrt((xCoord - LifeHalf) ^ 2 + (zCoord - LifeHalf) ^ 2)

        if distDance < circleRange - LifeHalf then
            return true

        else
            return false
        end
    end

    --gets the sum of all values surrounding the center
    function getNine(valTab, i, j)
        comonVal = 0
        for k = -1, 1, 1 do
            if valTab[i + k] and valTab[i + k][j - 1] then comonVal = comonVal + valTab[i + k][j - 1] end
            if k ~= 0 and valTab[i + k] and valTab[i + k][j] then comonVal = comonVal + valTab[i + k][j] end
            if valTab[i + k] and valTab[i + k][j + 1] then comonVal = comonVal + valTab[i + k][j + 1] end
            return (valTab[i][j] + comonVal) / 9
        end
    end

    --Nevar forget to add a boundary Check- gruesome death awaits those who dare fate
    function getFilterFunction(FilterName)

        if FilterName == "none" then
            --	Spring.Echo("JW:FilterFunc:None")
            return function(boolinBounds, anyVal, rateOfBlur)
                assert(anyVal, "JW:FilterFunc:TableEmpty")
                return anyVal
            end
        end

        if FilterName == "borderblur" then
            --	Spring.Echo("JW:FilterFunc:borderblur")
            return function(boolinBounds, anyVal, rateOfBlur)
                if not anyVal then Spring.Echo(" FilterFunction: Borderblur: Did not recive any Value to work on"); return anyVale; end
                rateOfBlur = math.max(1, (rateOfBlur or 1))

                local lgetNine = getNine
                for rB = 1, rateOfBlur, 1 do
                    for outIndex, outerTable in pairs(anyVal) do
                        for inIndex, innerTable in pairs(outerTable) do
                            if innerTable == 0 then
                                anyVal[outIndex][inIndex] = lgetNine(anyVal, outIndex, inIndex)
                            end
                        end
                    end
                end
                return anyVal
            end
        end
        --default case
        Spring.Echo("JW:FilterFunc:" .. FilterName .. " undefined")
        return function(boolinBounds, anyVal)
            return anyVal
        end
    end

    function getNormalizedGroundHeigth(vi, vj)
        h1 = Spring.GetGroundHeight(vi * 8, vj * 8)
        h2 = Spring.GetGroundHeight(vi * 8 + 100, vj * 8)
        h3 = Spring.GetGroundHeight(vi * 8 - 100, vj * 8)
        h4 = Spring.GetGroundHeight(vi * 8, vj * 8 + 100)
        h5 = Spring.GetGroundHeight(vi * 8, vj * 8 - 100)
        h6 = Spring.GetGroundHeight(vi * 8 - 100, vj * 8 + 100)
        h7 = Spring.GetGroundHeight(vi * 8 - 100, vj * 8 - 100)
        h8 = Spring.GetGroundHeight(vi * 8 + 100, vj * 8 + 100)
        h9 = Spring.GetGroundHeight(vi * 8 + 100, vj * 8 - 100)
        return (h1 + h2 + h3 + h4 + h5 + h6 + h7 + h8 + h9) / 9
    end

    function getBlendFunction(BlendName)
        --blindly adds or subs the value
        if BlendName == "melt" then return function(anyTable, vi, vj, wStartX, wStartZ) return anyTable end end
        --adds subs the value to
        if BlendName == "add" then
            return function(anyTable, vi, vj, wStartX, wStartZ)
                if not anyTable then Spring.Echo(" BlendFunction: add: Did not recive any Value to work on"); return anyTable; end

                h = getNormalizedGroundHeigth(vi, vj)
                for i = 1, #anyTable, 1 do
                    if boundCheck("x", i) == true then
                        for j = 1, #anyTable, 1 do
                            if boundCheck("z", j) == true then
                                orgTerrainValue = orgTerrainMap[wStartX + i][wStartZ + j]
                                --if orgTerrainValue then
                                --if orgTerrainValue > h + anyTable[i][j] then
                                --	anyTable[i][j]=0
                                --else
                                --	anyTable[i][j]= getGroundHeigthDistance(orgTerrainValue,h)+  anyTable[i][j]
                                --end
                                --end
                            end
                        end
                    end
                end
                return anyTable
            end
        end

        if BlendName == "sub" then
            return
                ------------- sub----------------------
            function(anyTable, vi, vj, wStartX, wStartZ)

                h = getNormalizedGroundHeigth(vi, vj)
                for i = 1, #anyTable, 1 do
                    if boundCheck("x", i) == true then
                        for j = 1, #anyTable, 1 do
                            if boundCheck("z", j) == true then
                                if orgTerrainMap[i][j] then
                                    if orgTerrainMap[i][j] < h + anyTable[i][j] then
                                        anyTable[i][j] = 0
                                    else
                                        anyTable[i][j] = (orgTerrainMap[i][j] - (h + anyTable[i][j]) - math.max(orgTerrainMap[i][j] - h, 0)) * -1
                                    end
                                end
                            end
                        end
                    end
                end

                return anyTable
            end
        end
        -----------------------------------


        --------------- relative--------------------
        if BlendName == "relative" then
            return function(anyTable, vi, vj, wStartX, wStartZ)



                local bcheck = boundCheck
                h = getNormalizedGroundHeigth(vi, vj)
                for i = 1, #anyTable, 1 do
                    if bcheck("x", i) == true then
                        for j = 1, #anyTable, 1 do
                            if bcheck("z", j) == true then

                                if orgTerrainMap[i][j] - h < anyTable[i][j] then
                                    orgTerrainMap[i][j] = orgTerrainMap[i][j] + math.abs(orgTerrainMap[i][j] - h) + anyTable[i][j]
                                else
                                    orgTerrainMap[i][j] = orgTerrainMap[i][j] + math.abs(orgTerrainMap[i][j] - h) - anyTable[i][j]
                                end
                            end
                        end
                    end
                end
                --Spring.Echo("JW_LANDLORD:SUB-----------------------")
                --print2DMap(anyTable)
                return anyTable
            end
        end

        --------------- normal standard absolute add or substract value--------------------

        return
        function(anyTable, vi, vj)

            local bcheck = boundCheck
            h = getNormalizedGroundHeigth(vi, vj)
            for i = 1, #anyTable, 1 do
                if bcheck("x", i) == true then
                    for j = 1, #anyTable, 1 do
                        if bcheck("z", j) == true then
                            if orgTerrainMap[i][j] then
                                orgTerrainMap[i][j] = orgTerrainMap[i][j] + anyTable[i][j]
                            end
                        end
                    end
                end
            end
            --Spring.Echo("JW_LANDLORD:SUB-----------------------")
            --print2DMap(anyTable)
            return anyTable
        end
    end

    --by Convention a dynamic Deformation Map is a Piece of HeightmapOffsets, pushed to
    --GG.DynDefMap and it contains {x,z, Size, Table,blendType,filterType}
    --blendTypes
    --melt
    --subtotal
    --addtotal

    --filterTypes::

    MSX = Game.mapSizeX / 8
    MSZ = Game.mapSizeZ / 8
    function insertDynamicDeformationMaps()
        --Spring.Echo("JW::LandLord::insertDynamicDeformationMaps")
        if GG.DynDefMap == nil then GG.DynDefMap = {} end
        if GG.DynRefMap == nil then GG.DynRefMap = {} end

        for key, value in pairs(GG.DynDefMap) do
            --Spring.Echo(value)
            --	print2DMap(GG.DynRefMap[key])
            local x, z = math.ceil(value.x), math.ceil(value.z)
            halfSize = value.Size / 2
            --<Blend&FilterFunc>

            filterFunction = getFilterFunction(value.filterType or "none")
            assert(filterFunction, "JW_LANDLORD::WithinBounds::filterFunctionInit")

            blendFunction = getBlendFunction(value.blendType or "melt")
            assert(blendFunction, "JW_LANDLORD::WithinBounds::blendFunctionInit")


            --</Blend&FilterFunc>
            --y=Spring.GetGroundHeight(x*8,z*8)

            --if the value is within bounds, we can avoid expensive nilChecking

            if x - halfSize > 0 and x + halfSize < MSX and z - halfSize > 0 and z + halfSize < MSZ then
                --	Spring.Echo("JW::LandLord::insertDynamicDeformationMaps-2")
                withinBounds(x, z, key, halfSize, blendFunction, filterFunction, value.creator or "")
            else
                --Spring.Echo("JW::LandLord::insertDynamicDeformationMaps-3")
                debugVAL = withoutBounds(x, z, key, halfSize, blendFunction, filterFunction)
                if debugVAL and debugVAL == false then Spring.Echo("Error>LandLord>>insertDynamicDeformationMaps" .. x .. " | " .. z .. " | " .. i) end
            end
        end
        GG.DynDefMap = nil
        GG.DynRefMap = nil
    end

    function withinBounds(x, z, Nr, halfSize, blendFunction, filterFunction, creator)
			boolOnce=false
        startx, endx = x - halfSize, x + halfSize
        startz, endz = z - halfSize, z + halfSize
        --assert(GG.DynRefMap[Nr],"JW:WhatTheHell"..Nr)
        tempTable = filterFunction(true, GG.DynRefMap[Nr], 3, startx, startz)
			if not tempTable then echo("LandLord:Error: No deform Table given after filterfunction"); return end
        tempTable = blendFunction(tempTable, x, z, startx, startz)
			if not tempTable then echo("LandLord:Error: No deform Table given after blendfunction"); return end
        for o = startx, endx, 1 do
            for i = startz, endz, 1 do
				if  tempTable[math.max(1, o - startx)] and  tempTable[math.max(1, o - startx)][math.max(1, i - startz)] then
					orgTerrainMap[o][i] = orgTerrainMap[o][i] + tempTable[math.max(1, o - startx)][math.max(1, i - startz)]
				elseif boolOnce == false then
					boolOnce = true
					
					echo("LandLord: No terrain defined in dynampic Map for "..creator.." at x:"..math.max(1, o - startx).." and z: "..math.max(1, i - startz))
				end
            end
        end
    end

    function withoutBounds(x, z, Nr, halfSize, blendFunction, filterFunction)

        local bcheck = boundCheck
        startx, endx = x - halfSize, x + halfSize
        startz, endz = z - halfSize, z + halfSize
        --boundCheck
        tempTable = filterFunction(false, GG.DynRefMap[Nr], 3, startx, startz)
        assert(tempTable, "JW_LANDLORD::Without bounds::filterFunction flawed")
        tempTable = blendFunction(tempTable, x, z, startx, startz)


        for o = startx, endx, 1 do
            if bcheck("x", o) == true then
                for i = startz, endz, 1 do
                    if bcheck("z", i) == true then
                        --DEBUG
                        if not orgTerrainMap[o][i] or not tempTable[math.max(1, o - startx)][math.max(1, i - startz)] then return false end

                        orgTerrainMap[o][i] = orgTerrainMap[o][i] + tempTable[math.max(1, o - startx)][math.max(1, i - startz)]
                    end
                end
            end
        end
    end

    function boundCheck(T, val)
        if T == "z" then
            if val < 1 then
                return false
            elseif val > MSZ then
                return false
            else
                return true
            end
        end

        if T == "x" then
            if val < 1 then return false elseif val > MSX then return false else return true end
        end
    end


    --function:returns the HeightGradientSample
    function divNonZero(value)
        if value == 0 then
            return 1
        else
            return value
        end
    end


    function getHeightGradient(inRange, outRange, xCoord, zCoord, StartHeight, EndHeight, squareSideDimension)
        halfLife = squareSideDimension / 2
        totalRange = outRange - inRange

        return unNeg(((((math.ceil(math.sqrt((xCoord - halfLife) ^ 2 + (zCoord - halfLife) ^ 2)) - (inRange - halfLife)) * -1) + totalRange) * ((EndHeight - StartHeight) / totalRange))) + StartHeight
    end

    function modULater(val)
        if val <= 100 then
            return val
        end

        if val > 100 then
            return val - (val % 100)
        end
    end

    --creates the Future Terrainmap
    function createFutureMap(squareSideDimension)

        heightDifference = 100
        sixFeetUnder = 33
        fourTeenParts = (squareSideDimension / 18)
        aPart = fourTeenParts * 2
        local lisWithinCircle = isWithinCircle
        -----------------------------------------------
        terrainMap = {}
        --create outerZone 7 with zero.. the original terrain goes here
        for x = 1, squareSideDimension + 1, 1 do
            terrainMap[x] = {}
            for z = 1, squareSideDimension + 1, 1 do
                terrainMap[x][z] = {}
                terrainMap[x][z] = 0
            end
        end
        --ToDOHERE
        local lgetHeightGradient = getHeightGradient

        --create the first inner zone, heightgradient 6
        for x = 1, squareSideDimension + 1, 1 do
            for z = 1, squareSideDimension + 1, 1 do
                if lisWithinCircle(squareSideDimension, squareSideDimension, x, z) == true and lisWithinCircle(squareSideDimension, squareSideDimension - fourTeenParts, x, z) == false then
                    --(inRange,outRange, xCoord, zCoord, StartHeight,EndHeight,squareSideDimension)
                    --getHeightGradient( inRange ,outRange ,xCoord, zCoord, StartHeight,EndHeight,squareSideDimension)
                    terrainMap[x][z] = lgetHeightGradient(squareSideDimension - fourTeenParts, squareSideDimension, x, z, 0, sixFeetUnder, squareSideDimension)
                end
            end
        end
        --create the first inner zone, heightgradient 5
        --assert(terrainMap)
        --- -Spring.Echo("JWL_--create the first inner zone, heightgradient 6",terrainMap[35][35])
        for x = 1, squareSideDimension + 1, 1 do
            for z = 1, squareSideDimension + 1, 1 do
                if lisWithinCircle(squareSideDimension, squareSideDimension - fourTeenParts, x, z) == true and lisWithinCircle(squareSideDimension, squareSideDimension - (fourTeenParts + aPart), x, z) == false then
                    terrainMap[x][z] = 33
                end
            end
        end

        --create the first inner zone, heightgradient 4
        for x = 1, squareSideDimension + 1, 1 do

            for z = 1, squareSideDimension + 1, 1 do
                if lisWithinCircle(squareSideDimension, squareSideDimension - (fourTeenParts + aPart), x, z) == true and lisWithinCircle(squareSideDimension, squareSideDimension - (2 * aPart), x, z) == false then

                    terrainMap[x][z] = lgetHeightGradient(squareSideDimension - (2 * aPart), squareSideDimension - (fourTeenParts + aPart), x, z, sixFeetUnder, sixFeetUnder * 2, squareSideDimension)
                end
            end
        end

        --create the first inner zone, heightgradient 3

        for x = 1, squareSideDimension, 1 do
            for z = 1, squareSideDimension, 1 do
                if lisWithinCircle(squareSideDimension, squareSideDimension - (2 * aPart), x, z) == true and lisWithinCircle(squareSideDimension, squareSideDimension - (4 * aPart), x, z) == false then

                    terrainMap[x][z] = 66
                end
            end
        end

        --create the first inner zone, heightgradient 2
        for x = 1, squareSideDimension + 1, 1 do
            for z = 1, squareSideDimension + 1, 1 do
                --	if lisWithinCircle(squareSideDimension,squareSideDimension-(4*aPart),x,z)==true and lisWithinCircle(squareSideDimension,squareSideDimension-((4*aPart)+fourTeenParts),x,z)==false then
                if lisWithinCircle(squareSideDimension, squareSideDimension - (3 * aPart), x, z) == true and lisWithinCircle(squareSideDimension, squareSideDimension - ((4 * aPart)), x, z) == false then

                    terrainMap[x][z] = modULater(lgetHeightGradient(squareSideDimension - ((3 * aPart) + fourTeenParts), squareSideDimension - (3 * aPart), x, z, 2 * sixFeetUnder, 3 * sixFeetUnder, squareSideDimension))
                end
            end
        end


        --center And done
        for x = 1, squareSideDimension + 1, 1 do

            for z = 1, squareSideDimension + 1, 1 do
                if lisWithinCircle(squareSideDimension, squareSideDimension - (4 * aPart), x, z) == true then

                    terrainMap[x][z] = 99
                end
            end
        end

        --print2DMap(terrainMap,squareSideDimension)
        return terrainMap
    end






    --function validates Unit Table
    local function validateUnitTable(entries)
        for i=#entries,1,-1 do
            local id=entries[i][1]
            if not Spring.ValidUnitID(id) or Spring.GetUnitIsDead(id) then table.remove(entries,i) end
        end
    end

    local UPDATE_FREQUNECY = 4200
    local increaseRate = 0.01 --reSetMe to 0.001
    --------------------------------------------------------------------------------
    --------------------------------------------------------------------------------
    boolFirst = true

    --Table contains all the WaterLevelChanging Units
    local WaterLevelChangingUnitsTable = {}
    --Table contains all Units who perform Terraforming - and thus need to be informed of rising waterLevels
    local LandLordTable = {}

    orgTerrainMap = {}
    GroundDeformation = {}
    futureMapSize = 54


    GG.addWaterLevel = 0
    GG.subWaterLevel = 0
    if GG.Extrema == nil then
        GG.Extrema = {}
        min, max = Spring.GetGroundExtremes()
        GG.Extrema = max + math.abs(min) + math.ceil(math.random(10, 100))
    end
    --function collects the stored changedate from the WaterLevelingUnits
    function getGlobalOffset()
        returnVal = (GG.addWaterLevel * -1) + GG.subWaterLevel
        GG.addWaterLevel = 0
        GG.subWaterLevel = 0
        return returnVal
    end

    function unNeg(val)
        if val < 0 then
            return val * -1
        else
            return val
        end
    end


    extremataGlobal = 1
    boolFirstBlood = true
    function updateMaxima()

        extremataDown, extremataUp = Spring.GetGroundExtremes()
        --assert(extremataDown)
        --assert(extremataUp)
        extremataDown = math.abs(extremataDown)

        if boolFirstBlood == true and (extremataDown ~= nil and extremataUp ~= nil) then
            boolFirstBlood = false

            extremataGlobal = math.max(extremataDown, extremataUp)



            GG.Extrema = extremataGlobal
            --delMe
        else


            --/delMe
        end
    end

    local jdrilltreeDef = UnitDefNames["jdrilltree"].id
    local mdiggmexDef = UnitDefNames["mdiggmex"].id
    function gadget:UnitDestroyed(id,def)
        if def~=jdrilltreeDef and def~=mdiggmexDef then return end
        for i=#LandLordTable,1,-1 do
            if LandLordTable[i][1]==id then table.remove(LandLordTable,i); break end
        end
    end

    function gadget:UnitFinished(id,def,team)
        if def~=jdrilltreeDef and def~=mdiggmexDef then return end
        local x,y,z=Spring.GetUnitPosition(id)
        LandLordTable[#LandLordTable+1]={id,def,team,y,0.001,math.floor(x/8)+1,math.floor(z/8)+1}
    end

    -- Height samples use one-based indices. The last row/column is
    -- the far map edge. Allocate only when a deformation is requested.
    local nx,nz=Game.mapSizeX/8,Game.mapSizeZ/8
    local offset, nextTile = 0,nil
    local function snapshot()
        for x=1,nx+1 do
            local column={}
            for z=1,nz+1 do column[z]=Spring.GetGroundHeight((x-1)*8,(z-1)*8) end
            orgTerrainMap[x]=column
        end
        GroundDeformation=createFutureMap(futureMapSize)
    end

    local function deform(entry)
        local cx,cz=entry[6],entry[7]
        local rising=entry[2]==jdrilltreeDef
        local center=orgTerrainMap[cx][cz]
        -- A submerged drill pauses until the flood recedes. Do not mix
        -- the lowered, rendered surface into the dry terrain every tick.
        if rising and center+offset<0 then return end
        local phase=entry[5]+increaseRate
        entry[5]=phase
        local sign=rising and 1 or -1
        local half=futureMapSize/2
        for x=math.max(1,cx-half),math.min(nx+1,cx+half-1) do
            local row=GroundDeformation[x-cx+half+1]
            local column=orgTerrainMap[x]
            for z=math.max(1,cz-half),math.min(nz+1,cz+half-1) do
                local weight=row[z-cz+half+1]
                if weight and weight~=0 then
                    if phase<=0.15 then
                        column[z]=(2*column[z]+center)/3+sign
                    else
                        local scale=phase<0.5 and increaseRate/0.35 or extremataGlobal*increaseRate/50
                        column[z]=column[z]+sign*weight*scale
                    end
                end
            end
        end
    end

    local function publish(tile)
        local tx,tz=tile%8,math.floor(tile/8)
        local x0,x1=math.floor(nx*tx/8),math.floor(nx*(tx+1)/8)-1
        local z0,z1=math.floor(nz*tz/8),math.floor(nz*(tz+1)/8)-1
        if tx==7 then x1=nx end
        if tz==7 then z1=nz end
        Spring.SetHeightMapFunc(function()
            local set=Spring.SetHeightMap
            for x=x0,x1 do
                local column=orgTerrainMap[x+1]
                for z=z0,z1 do set(x*8,z*8,column[z+1]+offset) end
            end
        end)
    end

    local pending=false
    function gadget:GameFrame(f)
        if f%UPDATE_FREQUNECY==0 or (f%15==0 and GG.boolForceLandLordUpdate) then
            pending=true
            GG.boolForceLandLordUpdate=false
        end
        if pending and not nextTile then
            pending=false
            validateUnitTable(LandLordTable)
            local delta=getGlobalOffset()
            updateMaxima()
            local working={}
            for _,entry in ipairs(LandLordTable) do
                local id=entry[1]
                if Spring.GetUnitIsActive(id) and not Spring.GetUnitIsStunned(id) then
                    working[#working+1]=entry
                end
            end
            if delta~=0 or #working>0 or (GG.DynDefMap and next(GG.DynDefMap)) then
                if not orgTerrainMap[1] then snapshot() end
                offset=offset+delta
                insertDynamicDeformationMaps()
                for _,entry in ipairs(working) do deform(entry) end
                nextTile=0
            end
        end
        if nextTile then
            publish(nextTile)
            nextTile=nextTile+1
            if nextTile==64 then nextTile=nil end
        end
    end
end
