-- Journeywar tactical panel. Recoil owns command availability, queues and modifiers.
function widget:GetInfo()
    return {name="Journeywar field commands",desc="Context orders, build cards and tactical zones",layer=-5,enabled=true}
end

local captions=VFS.Include("LuaUI/ressources/ability_captions.lua")
local equipment=VFS.Include("gamedata/comender.lua")
local upgrades=equipment.list
local suitPanel=VFS.Include("LuaUI/ressources/comender_panel.lua")
local pilot=VFS.Include("LuaUI/ressources/comender_pilot.lua")
local hangarDef=UnitDefNames.comendbonker.id
local suitDef=UnitDefNames.ccomender.id
local alertUntil=-1
local function warn()
    alertUntil=Spring.GetGameFrame()+300
end
local function warningBanner(w,h,s)
    local x=(w-632*s)/2
    local y=h-158*s
    gl.Color(0.06,0.036,0.019,0.97)
    gl.Rect(x,y,x+632*s,y+62*s)
    gl.Color(1,0.57,0.16,1)
    gl.Rect(x,y,x+4*s,y+62*s)
    gl.Text("PILOT CONTRACT    /    PERSONAL RISK",x+17*s,y+38*s,15*s,"o")
    gl.Color(1,0.96,0.89,1)
    gl.Text("Once deployed, your death defeats your team unless you have a Lazarus charge.",x+17*s,y+14*s,14*s,"o")
end
function widget:UnitCreated(id,def,team)
    if team==Spring.GetMyTeamID() and (def==hangarDef or def==suitDef) then warn() end
end
function widget:UnitFinished(id,def,team)
    if team==Spring.GetMyTeamID() and def==hangarDef then warn() end
end
function widget:CommandNotify(cmd)
    if cmd==-hangarDef then warn() end
    return pilot.id~=nil
end
local shapes={}
local function plate(w,h)
    local proto=WG.Chili and WG.Chili.HabaneroButton
    if not proto or not proto.FieldShape then return end
    local key=math.floor(w*100)*100000+math.floor(h*100)
    if not shapes[key] then shapes[key]=proto:FieldShape(w,h,math.min(10,h*0.23)) end
    return shapes[key]
end
local zones={{"Trigger","TZ"},{"Action","AZ"},{"Reserve","RZ"},{"Erase","DEL"}}
local goal=tonumber(Spring.GetModOptions().jwattrition) or 0
local width,height,scale
local hits,zone,upgrading={},nil,false
local cyan={0.19,0.89,0.98,1}
local amber={1,0.65,0.27,1}
local white={0.92,0.97,1,1}
local dim={0.63,0.77,0.8,1}
local ink={0.018,0.046,0.065,0.94}
local slate={0.064,0.14,0.17,0.94}
local hover={0.13,0.32,0.38,1}
local function box(x,y,w,h,c)
    gl.Color(c)
    gl.Rect(x,y,x+w,y+h)
end
local function label(s,x,y,size,c,align)
    gl.Color(c)
    gl.Text(s,x,y,size,align or "o")
end
local function fit(s,max,size)
    if gl.GetTextWidth(s)*size<=max then return s end
    while #s>1 and gl.GetTextWidth(s.."..")*size>max do s=s:sub(1,-2) end
    return s..".."
end
local function inside(r,x,y)
    return x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h and (not r.shape or r.shape:HitTest(x-r.x,y-r.y))
end
local function hit(x,y)
    for _,r in ipairs(hits) do if inside(r,x,y) then return r end end
end
function widget:ViewResize(w,h)
    shapes={}
    width,height=w,h
    scale=math.min(1.42,w/1080,h/740)
    local mw=math.floor(214*scale)
    local mh=math.floor(mw*Game.mapSizeZ/Game.mapSizeX)
    Spring.SendCommands("minimap geometry 8 68".." "..mw.." "..mh)
end
function widget:Initialize()
    widget:ViewResize(widgetHandler:GetViewSizes())
end
-- Frame the landing once. Leave later camera changes to the player.
function widget:GameFrame(frame)
    if pilot.id and frame%9==0 then pilot:input() end
    if frame~=5 or Spring.GetSpectatingState() then return end
    local x,y,z=Spring.GetTeamStartPosition(Spring.GetMyTeamID())
    if x and x>0 and z>0 then
        Spring.SetCameraState({name="ta",mode=1,px=x,py=y,pz=z,height=1480},0.6)
        local bases=Spring.GetTeamUnitsByDefs(Spring.GetMyTeamID(),{UnitDefNames.citadell.id,UnitDefNames.beanstalk.id})
        if bases[1] and #Spring.GetSelectedUnits()==0 then Spring.SelectUnitArray({bases[1]}) end
    end
end
function widget:SelectionChanged(selected)
    upgrading=false
    if pilot.id and selected and (#selected~=1 or selected[1]~=pilot.id) then pilot:exit() end
end
function widget:Shutdown() pilot:exit() end
function widget:Update(dt) pilot:update(dt,width,height) end
function widget:KeyPress(key,mods,isRepeat)
    if key==27 and upgrading then upgrading=false; return true end
    if pilot:key(key,mods or {},isRepeat,true) then
        zone,upgrading=nil,false
        return true
    end
end
function widget:KeyRelease(key,mods)
    if pilot.id then return pilot:key(key,mods or {},false,false) end
end
function widget:MouseWheel(up)
    if pilot.id then return pilot:wheel(up) end
end
function widget:MouseRelease(x,y,button)
    if pilot.id then return pilot:mouse(x,y,button,false) end
end
function widget:IsAbove(x,y)
    return pilot.id~=nil or hit(x,y)~=nil
end
function widget:MousePress(x,y,button)
    if Spring.GetSpectatingState() then return false end
    if pilot.id then return pilot:mouse(x,y,button,true) end
    local r=hit(x,y)
    if r then
        zone=nil
        if r.disabled then return true end
        if r.zone then zone=r.zone
        elseif r.upgrade then
            if button==1 and Spring.GetSelectedUnits()[1]==r.owner then
                Spring.SendLuaRulesMsg("UPG|"..r.owner.."|"..r.upgrade)
            end
        elseif r.pilot and button==1 then pilot:toggle()
        elseif r.toggle then upgrading=not upgrading
        elseif r.hangar then
            local stage=Spring.GetUnitRulesParam(r.hangar,"jw_hangar") or 0
            if button==1 and (stage==0 or stage==2) and Spring.GetSelectedUnits()[1]==r.hangar then
                local active=Spring.GetUnitIsActive(r.hangar)
                if stage==0 and active then Spring.GiveOrderToUnit(r.hangar,CMD.ONOFF,{0},{}) end
                Spring.GiveOrderToUnit(r.hangar,CMD.ONOFF,{stage==2 and active and 0 or 1},{})
            end
        elseif r.id then
            if r.id==-hangarDef then warn() end
            local index=Spring.GetCmdDescIndex(r.id)
            if index then
                local alt,ctrl,meta,shift=Spring.GetModKeyState()
                Spring.SetActiveCommand(index,button,button==1,button==3,alt,ctrl,meta,shift)
            end
        end
        return true
    elseif zone then
        local _,pos=Spring.TraceScreenRay(x,y,true)
        if button==1 and pos and pos[3] then
            Spring.SendLuaRulesMsg("DEA|"..zone.."|"..math.floor(pos[1]).."|"..math.floor(pos[3]))
        end
        zone=nil
        return true
    end
    return false
end

local function score()
    if goal<=0 then return end
    local parts={}
    local gaia=Spring.GetGaiaTeamID()
    for _,ally in ipairs(Spring.GetAllyTeamList()) do
        local team=Spring.GetTeamList(ally)[1]
        if team and team~=gaia then
            local side=select(5,Spring.GetTeamInfo(team))
            parts[#parts+1]=side:upper().."   "..(Spring.GetGameRulesParam("jw_score_"..ally) or 0)
        end
    end
    local text=table.concat(parts,"     /     ").."      •      FIRST TO "..goal
    local w=gl.GetTextWidth(text)*13+36
    box((width-w)/2,height-95,w,29,ink)
    label(text,width/2,height-85,13,white,"oc")
end

local readable={TimeWait="Timed wait",DeathWait="Wait for kill",SquadWait="Form squad",
    GatherWait="Regroup",SelfD="Self-destruct"}
local function splitCommands(id)
    local actions,cards={},{}
    local list=Spring.GetActiveCmdDescs() or {}
    if #list==0 then list=Spring.GetUnitCmdDescs(id) or {} end
    for _,cmd in ipairs(list) do
        if cmd.id and (cmd.id<0 or (cmd.name and cmd.name~="")) and cmd.type~=CMDTYPE.NEXT and cmd.type~=CMDTYPE.PREV then
            local list=cmd.id<0 and cards or actions
            list[#list+1]=cmd
        end
    end
    return actions,cards
end

function widget:DrawScreen()
    hits={}
    if Spring.IsGUIHidden() then return end
    score()
    if Spring.GetSpectatingState() then return end
    local mx,my=Spring.GetMouseState()
    local selected=Spring.GetSelectedUnits()
    local id=selected[1]
    local def=id and UnitDefs[Spring.GetUnitDefID(id)]
    local side=select(5,Spring.GetTeamInfo(Spring.GetMyTeamID()))
    local accent=side=="journeyman" and amber or cyan
    local _,active=Spring.GetActiveCommand()
    local tooltip
    local s=scale
    local stage=def and def.id==hangarDef and Spring.GetUnitRulesParam(id,"jw_hangar")
    if active==-hangarDef or (stage and (stage==1 or stage==2)) or Spring.GetGameFrame()<alertUntil then
        warningBanner(width,height,s)
    end
    if pilot.id then pilot:draw(width,height,s,box,label); return end
    local function button(r,x,y,w,h,caption,tip)
        r.x,r.y,r.w,r.h=x,y,w,h
        if not (r.id and r.id<0) then r.shape=plate(w,h) end
        hits[#hits+1]=r
        local over=inside(r,mx,my)
        if over then tooltip=tip end
        local marked=(r.id and active==r.id) or (r.zone and r.zone==zone)
        local fill=(over or marked) and hover or r.toggle and {0.055,0.32,0.36,1}
            or r.disabled and {0.054,0.096,0.12,1} or slate
        if r.shape then r.shape:DrawField(x,y,fill) else box(x,y,w,h,fill) end
        if marked or over then box(x,y,w,2,accent) end
        if caption then label(fit(caption,w-5,13*s),x+w/2,y+h/2-4*s,13*s,white,"oc") end
    end
    local x=9*s
    box(x,7*s,330*s,34*s,ink)
    label("ZONES",x+8*s,20*s,12*s,accent)
    for i,item in ipairs(zones) do
        button({zone=item[2]},x+(60+67*(i-1))*s,11*s,64*s,26*s,item[1],item[1].." tactical zone")
    end
    if zone then label("Choose ground   /   Right-click to cancel",350*s,18*s,14*s,white) end
    if not def then
        if not zone then
            label("Select your "..(side=="journeyman" and "Beanstalk" or "Citadell").." to plan construction",352*s,18*s,14*s,white)
        end
        gl.Color(1,1,1,1)
        return
    end
    local actions,cards=splitCommands(id)
    local commander=def.name=="ccomender"
    if commander and upgrading then
        local top=suitPanel({width=width,scale=s,text=label,box=box,button=button,
            cyan=cyan,amber=amber,dim=dim,white=white},id,upgrades)
        if tooltip then
            box(x,top+3*s,width-24*s,29*s,ink)
            label(fit(tooltip,width-52*s,14*s),x+10*s,top+12*s,14*s,white)
        end
        gl.Color(1,1,1,1)
        return
    end
    if commander then
        local state=Spring.GetUnitRulesParam(id,"jw_tractor")
        if not zone and state and state>0 then
            label(state==2 and "Tractor loaded   /   Attack a point to launch" or "Tractor pulling",
                350*s,18*s,14*s,amber)
        end
        table.insert(actions,1,{pilot=true,name="Pilot [E]",disabled=#selected~=1,tooltip="Enter direct control. E returns to strategy. Death without Lazarus defeats your team."})
        table.insert(actions,1,{toggle=true,name="Upgrades",tooltip="Spend 1 XP per rank. Each enemy combat troop killed by this suit grants 1/"..equipment.killsPerRank.." bonus XP."})
    end
    if def.name=="comendbonker" then
        for i,cmd in ipairs(actions) do
            if cmd.id==CMD.ONOFF then
                table.remove(actions,i)
                table.insert(actions,1,cmd)
                break
            end
        end
    end
    local cols=math.max(4,math.floor((width/s-224)/90))
    local left=198*s
    local baseY=50*s
    local rows=math.ceil(#actions/cols)
    local top=baseY+rows*31*s
    local perRow=math.floor((width/s-224)/48)
    top=top+math.ceil(#cards/perRow)*48*s
    top=math.max(top,baseY+98*s)
    box(x,baseY-5*s,width-24*s,top-baseY+11*s,ink)
    box(x,top+5*s,width-24*s,2*s,accent)
    local hp,maxhp=Spring.GetUnitHealth(id)
    local title=def.humanName
    if def.name=="comendbonker" then
        title="Mech Hangar"
        local stage=Spring.GetUnitRulesParam(id,"jw_hangar") or 0
        local hint=({[0]="Arm to begin the 24-second warning. Confirm separately to deploy.",
            "Losing your last suit defeats your team. Confirmation unlocks after 24 seconds.",
            "Confirm to deploy your ComEnder. Losing its last life defeats your team.",
            "Pilot insertion in progress. Deployment takes 22 seconds.",
            "Return your ComEnder here to replenish ammunition."})[stage]
        label("PILOT CONTRACT",left,top-20*s,14*s,stage==2 and amber or cyan)
        label(hint,left,top-44*s,14*s,white)
    end
    label(fit(title,176*s,16*s),x+10*s,top-20*s,16*s,white)
    if hp then
        label(math.ceil(hp).." / "..math.ceil(maxhp).." HP",x+10*s,top-41*s,13*s,dim)
        box(x+10*s,top-52*s,159*s,4*s,slate)
        box(x+10*s,top-52*s,159*s*math.min(1,hp/maxhp),4*s,accent)
    end
    local ammo=Spring.GetUnitRulesParam(id,"Ammonition")
    label(string.format("%d selected   XP %.1f",#selected,Spring.GetUnitExperience(id) or 0),x+10*s,top-74*s,12*s,dim)
    local charge=Spring.GetUnitRulesParam(id,"jw_ambush")
    if charge then
        local state=charge<0 and "Ambush active" or charge==100 and "Ambush ready" or "Ambush  "..charge.."%"
        label(state,x+10*s,top-91*s,12*s,accent)
    end
    if ammo then label("Ammo "..math.ceil(ammo),x+10*s,top-92*s,12*s,dim) end
    if def.name=="csniper" then
        local pull=Spring.GetUnitRulesParam(id,"jw_tow") or -1
        if pull>=0 then
            label(pull==0 and "Cable slack" or "Cable load  "..pull.."%",x+10*s,top-91*s,12*s,accent)
        end
    end
    for i,cmd in ipairs(actions) do
        local name,disabled,tip,hangar=readable[cmd.name] or cmd.name,cmd.disabled,cmd.tooltip,nil
        if def.name=="csniper" and cmd.id==CMD.LOAD_UNITS then
            name,tip="Harpoon","Hook remains or infantry. Heavy loads can pull you downhill."
        elseif def.name=="csniper" and cmd.id==CMD.UNLOAD_UNITS then
            name,tip="Release","Drive near the destination and drop the load where it trails. Release remains within 420 of an Industrial Complex."
        elseif cmd.id==CMD.ONOFF and def.name=="comendbonker" then
            local stage=Spring.GetUnitRulesParam(id,"jw_hangar") or 0
            name=({[0]="Arm", "Warning", "Confirm", "Deploying", "Deployed"})[stage]
            disabled=stage==1 or stage>=3
            hangar=id
            tip=({"Arm the hangar to begin the 24-second warning.",
                "Awaiting consent. Review the warning before confirming.",
                "Deploy the ComEnder. Losing its last life defeats your team.",
                "Inserting the pilot. Deployment takes 22 seconds.",
                "ComEnder deployed. Return here for resupply."})[stage+1]
        elseif cmd.id==CMD.ONOFF and captions[def.name] then
            name=captions[def.name][Spring.GetUnitIsActive(id) and "passive" or "active"]
        elseif cmd.type==CMDTYPE.ICON_MODE and cmd.params then
            name=cmd.params[2+(tonumber(cmd.params[1]) or 0)] or name
        end
        name=name:gsub("\n"," ")
        button({id=cmd.id,toggle=cmd.toggle,disabled=disabled,hangar=hangar,pilot=cmd.pilot},left+((i-1)%cols)*90*s,baseY+math.floor((i-1)/cols)*31*s,87*s,28*s,name,tip or name)
    end
    local y=baseY+rows*31*s
    if #cards>0 then
        for i,cmd in ipairs(cards) do
            local u=UnitDefs[-cmd.id]
            if u then
                local a=left+((i-1)%perRow)*48*s
                local b=y+math.floor((i-1)/perRow)*48*s
                local text=string.format("%s    %d M   %d E     %s",u.humanName,u.metalCost,u.energyCost,u.tooltip or "")
                button({id=cmd.id},a,b,46*s,46*s,nil,text)
                gl.Color(1,1,1,cmd.disabled and 0.35 or 1)
                gl.Texture("#"..u.id)
                gl.TexRect(a+2*s,b+2*s,a+44*s,b+44*s)
                gl.Texture(false)
                if cmd.params and tonumber(cmd.params[1]) then label(cmd.params[1],a+4*s,b+4*s,14*s,white) end
            end
        end
    end
    if tooltip then
        local txt=fit(tooltip:gsub("\n","   "),width-52*s,14*s)
        box(x,top+9*s,gl.GetTextWidth(txt)*14*s+24*s,30*s,ink)
        label(txt,x+10*s,top+19*s,14*s,white)
    end
    gl.Color(1,1,1,1)
end
