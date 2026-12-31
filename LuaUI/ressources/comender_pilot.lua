-- ComEnder direct control. All input is local until the simulation accepts it.
local P={zoom=750,scale=1,barX=0.5,barY=0.19}

local keys={w=119,a=97,s=115,d=100,e=101,j=106,f=102,r=114,h=104,v=118,n=110}
local slots={{"Grenades",1,3},{"Sniper",4},{"SMG",5},{"Eater",6},{"Scrap",7},{"Tractor",8},
    {"Flare",9},{"Slicer",10},{"Razor",11},{"Tangle",12},{"Anti-air",13},{"Ground",14}}
local spec=VFS.Include("gamedata/comender.lua")
local function bit(n) return 2^(n-1) end
local function mask(indices)
    local result=0
    for _,n in ipairs(indices) do result=result+bit(n) end
    return result
end
P.groups={16383,mask{5,7},mask{1,2,3,11},mask{4},mask{6,9,10,12},mask{13,14},mask{8}}
local function owned(id)
    return id and not Spring.GetSpectatingState() and Spring.GetUnitTeam(id)==Spring.GetMyTeamID()
        and Spring.GetUnitDefID(id)==UnitDefNames.ccomender.id and not Spring.GetUnitIsDead(id)
end
local function enemy(id)
    return id and Spring.ValidUnitID(id) and Spring.GetUnitIsDead(id)==false
        and not Spring.AreTeamsAllied(Spring.GetMyTeamID(),Spring.GetUnitTeam(id))
        and Spring.IsUnitInLos(id,Spring.GetMyAllyTeamID())
end
local function clamp(v,a,b) return math.min(b,math.max(a,v)) end
local function param(key)
    return Spring.GetUnitRulesParam(P.id,"jw_"..key) or 0
end
local function send(op,args)
    Spring.SendLuaRulesMsg("JWP|"..P.id.."|"..op.."|"..(args or ""))
end
local function cursor(x,y)
    local kind,obj=Spring.TraceScreenRay(x,y,false,true)
    if kind=="unit" and enemy(obj) then
        local ux,_,uz=Spring.GetUnitPosition(obj)
        if ux then return ux,uz,obj end
    end
    local _,pt=Spring.TraceScreenRay(x,y,true,true)
    if pt and pt[1] then return pt[1],pt[3],nil end
end
function P:exit()
    if not self.id then return end
    send("exit")
    self.id=nil
    if self.camera then Spring.SetCameraState(self.camera,0.28) end
    self.camera=nil
end
function P:toggle()
    if self.id then self:exit(); return true end
    local selected=Spring.GetSelectedUnits()
    if #selected~=1 or not owned(selected[1]) then return false end
    self.id=selected[1]
    self.camera=Spring.GetCameraState()
    self.started=Spring.GetGameFrame()
    self.outside=nil
    self.down,self.group,self.chase,self.lock={},1,false,nil
    self.fire,self.look,self.placing,self.drag=false,false,false,nil
    self.last,self.nextSend,self.buttons=nil,0,{}
    self.panX,self.panZ=0,0
    self.yaw=Spring.GetUnitHeading(self.id)*math.pi/32768
    self.x,self.z,self.target=nil,nil,nil
    Spring.SetActiveCommand(0)
    send("enter")
    return true
end
function P:config()
    local alt=Spring.GetModKeyState()
    return alt or self.down[104] or self.down[307] or self.down[308]
end
function P:input(jump,force)
    if not owned(self.id) then return end
    local ui=self:config()
    local d=self.down
    local _,ctrl,_,shift=Spring.GetModKeyState()
    ctrl=ctrl or d[305] or d[306]
    shift=shift or d[303] or d[304]
    local function held(k) return not ui and d[k] and 1 or 0 end
    local frame=Spring.GetGameFrame()
    local x,_,z=Spring.GetUnitPosition(self.id)
    local data=table.concat({1+held(keys.w)-held(keys.s),1+held(keys.d)-held(keys.a),
        1+(shift and 1 or 0)-(ctrl and 1 or 0),math.floor(clamp(self.x or x,0,Game.mapSizeX)),
        math.floor(clamp(self.z or z,0,Game.mapSizeZ)),self.target or 0,
        self.fire and not ui and self.x and 1 or 0, self.groups[self.group] or 16383,
        jump or (held(32)==1 and 2 or 0)},",")
    if force or frame>=self.nextSend and (self.last~=data or frame>=self.heartbeat) then
        send("input",data)
        self.last,self.nextSend,self.heartbeat=data,frame+2,frame+9
    end
end
function P:key(k,mods,repeatKey,down)
    if not self.id then
        if down and not repeatKey and k==keys.e and not (mods.ctrl or mods.alt or mods.meta) then return self:toggle() end
        return false
    end
    if k==27 or k==keys.e then
        if down and not repeatKey then
            if k==27 and self.placing then self.placing=false else self:exit() end
        end
        return true
    end
    if down and repeatKey then return true end
    if k==13 then self:exit(); return false end
    if k==keys.h or k==307 or k==308 then
        self.fire,self.look,self.placing,self.drag=false,false,false,nil
        self.down={}
    end
    self.down[k]=down or nil
    if down then
        if k>=49 and k<=55 then self.group=k-48
        elseif k==48 or k==keys.n then self.group=0
        elseif k==keys.v then
            self.chase=not self.chase
            self.yaw=Spring.GetUnitHeading(self.id)*math.pi/32768
            self.lock=nil
        elseif k==keys.r then send("radar")
        elseif k==keys.f and self.chase then
            if self.lock then self.lock=nil else
                local x,y=Spring.GetMouseState()
                local _,_,id=cursor(x,y)
                self.lock=id
            end
        elseif k==keys.j then
            self.placing=not self.placing and param("rank_EJECTPOD")>0 and param("jump_ready")<=Spring.GetGameFrame()
            self.fire=false
            if self.placing then self.lock=nil end
        end
    end
    self:input(nil,true)
    return (k>=32 and k<=126) or (k>=303 and k<=308)
end
function P:mouse(x,y,b,down)
    if not down then
        if b==1 then self.fire,self.drag=false,nil end
        if b==3 then self.look=false end
        self:input(nil,true)
        return true
    end
    if self:config() then
        for _,r in ipairs(self.buttons) do
            if x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h then
                if r.index and self.group>0 then
                    local item=slots[r.index]
                    local m=self.groups[self.group]
                    local add=math.floor(m/bit(item[2]))%2==0 and 1 or -1
                    for i=item[2],item[3] or item[2] do m=m+add*bit(i) end
                    self.groups[self.group]=m
                elseif r.group then self.group=r.group
                elseif r.drag and self.down[104] then self.drag={x,y,self.barX,self.barY} end
                break
            end
        end
        return true
    end
    if b==3 then
        if self.placing then self.placing=false else self.look=true end
    elseif b==1 then
        if self.lock and not self.placing and enemy(self.lock) then
            local tx,_,tz=Spring.GetUnitPosition(self.lock)
            self.x,self.z,self.target=tx,tz,self.lock
        else
            self.x,self.z,self.target=cursor(x,y)
        end
        if self.placing then
            if self.x then
                local ux,_,uz=Spring.GetUnitPosition(self.id)
                if (ux-self.x)^2+(uz-self.z)^2<=(param("rank_EJECTPOD")*120)^2 then
                    self:input(1,true)
                    self.placing=false
                end
            end
            return true
        end
        self.fire=true
    end
    self:input(nil,true)
    return true
end
function P:wheel(up)
    local step=up and 0.9 or 1.1
    if self.down[104] then self.scale=clamp(self.scale/step,0.72,1.35)
    else self.zoom=clamp(self.zoom*step,390,1100) end
    return true
end
function P:update(dt,w,h)
    if not self.id then return end
    if not owned(self.id) or Spring.GetSelectedUnits()[1]~=self.id or
        (Spring.GetGameFrame()-self.started>120 and Spring.GetUnitRulesParam(self.id,"jw_pilot")~=Spring.GetMyPlayerID()) then
        self:exit()
        return
    end
    local mx,my,_,_,_,offscreen=Spring.GetMouseState()
    local ux,uy,uz=Spring.GetUnitPosition(self.id)
    if not ux then self:exit(); return end
    if offscreen and self.outside==false then
        self.down,self.fire,self.look,self.drag={},false,false,nil
        self:input(nil,true)
    end
    self.outside=offscreen
    if self.drag then
        self.barX=self.drag[3]+(mx-self.drag[1])/w
        self.barY=self.drag[4]+(my-self.drag[2])/h
    end
    local sx,sy=mx*2/w-1,my*2/h-1
    local ui=self:config()
    if self.lock and not enemy(self.lock) then self.lock=nil end
    if self.chase then
        if self.lock then
            local x,_,z=Spring.GetUnitPosition(self.lock)
            self.yaw=math.atan2(x-ux,z-uz)
        elseif not ui and math.abs(sx)>0.09 then
            self.yaw=self.yaw-sx*math.abs(sx)*math.min(dt,0.1)*2.7
        end
        local dist=self.zoom*(self.look and 0.18 or 0.32)
        -- Keep the telescopic cannon clear of the centre reticle.
        local shoulder=dist*0.19
        local x=ux-dist*math.sin(self.yaw)-shoulder*math.cos(self.yaw)
        local z=uz-dist*math.cos(self.yaw)+shoulder*math.sin(self.yaw)
        local height=math.max(uy+dist*0.52+48,Spring.GetGroundHeight(x,z)+36)
        -- Recoil's FPS camera uses pitch from the vertical axis.
        local pitch=math.atan2(height-uy-40,dist+170)
        local rotation=math.pi-self.yaw-math.atan2(shoulder,dist+300)
        if self.look and not self.lock then
            -- Bias the close view toward the pointer.
            pitch=pitch-sy*0.16
            rotation=rotation+sx*0.14
        end
        Spring.SetCameraState({name="fps",mode=0,px=x,py=height,pz=z,
            rx=math.pi/2+pitch,ry=rotation,rz=0,fov=self.look and 35 or 53},0)
    else
        local f=math.min(1,dt*9)
        self.panX=self.panX+((self.look and sx*self.zoom*0.45 or 0)-self.panX)*f
        self.panZ=self.panZ+((self.look and -sy*self.zoom*0.45 or 0)-self.panZ)*f
        Spring.SetCameraState({name="ta",mode=1,px=ux+self.panX,py=uy+24,pz=uz+self.panZ,
            height=self.zoom,angle=0.785,flipped=-1,fov=45},0)
    end
    if not ui then
        self.x,self.z,self.target=cursor(mx,my)
        if self.lock and not self.placing then
            local tx,_,tz=Spring.GetUnitPosition(self.lock)
            self.x,self.z,self.target=tx,tz,self.lock
        end
    end
    self:input()
end

local ice={0.19,0.89,0.98,1}
local amber={1,0.65,0.27,1}
local white={0.95,0.97,1,1}
local dim={0.59,0.75,0.78,1}
local black={0.012,0.032,0.045,0.95}
local slate={0.06,0.14,0.17,0.98}
local selected={0.07,0.32,0.36,1}
function P:draw(w,h,s,box,label)
    if not owned(self.id) then return end
    local x,y=Spring.GetMouseState()
    local hp,max=Spring.GetUnitHealth(self.id)
    local lives=param("rank_LAZARUS")
    local ammo=Spring.GetUnitRulesParam(self.id,"Ammonition") or 0
    local stable=param("stability")
    local cooldown=math.max(0,math.ceil((param("jump_ready")-Spring.GetGameFrame())/30))
    local pod=param("rank_EJECTPOD")==0 and "NO POD" or cooldown>0 and "POD  "..cooldown.."s" or "POD READY"
    local status=({"RADAR","STEALTH"})[param("sensor_mode")] or "PASSIVE"
    local mode=self.chase and "CHASE" or "TACTICAL"
    local ui=self:config()
    local left=(w-944*s)/2
    local function text(text,x,y,size,c) label(text,left+x*s,y*s,size*s,c) end
    box(left,12*s,944*s,83*s,black)
    box(left,94*s,944*s,2*s,ice)
    text("COMENDER",15,70,16,ice)
    text(mode,135,71,12,dim)
    text(lives==0 and "LAST LIFE" or "LAZARUS  "..lives,238,71,13,amber)
    text("GROUP  "..(self.group==0 and "ALL" or self.group),365,71,13,white)
    text(status,475,71,13,ice)
    text(pod,575,71,13,white)
    text("XP  "..string.format("%.2f",Spring.GetUnitExperience(self.id) or 0),706,71,13,amber)
    text("E    RETURN TO RTS",804,71,12,white)
    local function bar(start,title,value,color)
        box(left+start*s,42*s,142*s,7*s,slate)
        box(left+start*s,42*s,142*s*clamp(value,0,1),7*s,color)
        text(title,start+150,40,12,white)
    end
    bar(15,"HULL  "..math.ceil(hp).." / "..math.ceil(max),hp/max,hp/max<0.25 and amber or ice)
    bar(334,"AMMO  "..math.floor(ammo).." / "..param("capacity"),ammo/math.max(1,param("capacity")),amber)
    bar(639,string.format("STABILITY  %.1f",stable),stable/6,ice)
    local hint="WASD  Drive     Shift  Run     Ctrl  Walk     LMB  Fire     RMB  Look     V  View     F  Lock     R  Radar     J / Space  Pod     Alt / H  Groups"
    if param("tractor")==2 then hint="TRACTOR LOADED     Release fire, then aim and click to throw."
    elseif self.placing then hint="POD TARGETING     LMB  Jump within "..(120*param("rank_EJECTPOD")).." units     RMB  Cancel"
    elseif ui then hint="1-7  Edit group     Click weapons to include them     N / 0  All weapons     Hold H to drag the title or resize with the wheel" end
    text(hint,15,20,12,dim)
    self.buttons={}
    if ui then
        local u=s*self.scale
        local left=clamp(w*self.barX-335*u,0,w-670*u)
        local base=clamp(h*self.barY,105*s,h-157*u)
        local function button(a,b,width,height,title,marked,active,r)
            r.x,r.y,r.w,r.h=left+a*u,base+b*u,width*u,height*u
            self.buttons[#self.buttons+1]=r
            box(r.x,r.y,r.w,r.h,marked and selected or slate)
            label(title,r.x+8*u,r.y+10*u,13*u,active and white or dim)
            if marked then box(r.x,r.y,r.w,2*u,ice) end
        end
        box(left,base,670*u,157*u,black)
        button(8,117,654,32,"FIRE GROUPS     /     "..(self.group==0 and "ALL WEAPONS" or "EDIT "..self.group).."      •      DIM WEAPONS NEED AN UPGRADE",false,true,{drag=true})
        for i=0,7 do button(8+i*82,81,79,31,i==0 and "All" or tostring(i),self.group==i,true,{group=i}) end
        for i,item in ipairs(slots) do
            local enabled=param("rank_"..spec.slots[item[2]].key)>0
            local included=math.floor((self.groups[self.group] or 16383)/bit(item[2]))%2==1
            button(8+((i-1)%6)*110,i<=6 and 44 or 8,105,31,item[1],included,enabled,{index=i})
        end
    else
        local c=self.fire and amber or ice
        if self.placing then
            local ux,_,uz=Spring.GetUnitPosition(self.id)
            if not self.x or (self.x-ux)^2+(self.z-uz)^2>(120*param("rank_EJECTPOD"))^2 then c=amber end
        end
        if self.lock then
            local lx,ly,lz=Spring.GetUnitPosition(self.lock)
            if lx then x,y=Spring.WorldToScreenCoords(lx,ly+20,lz) end
        end
        for _,sign in ipairs({-1,1}) do
            box(x+sign*10*s-4*s,y-s,8*s,2*s,c)
            box(x-s,y+sign*10*s-4*s,2*s,8*s,c)
        end
        if self.lock then label("LOCK",x+17*s,y-4*s,13*s,amber) end
    end
    gl.Color(1,1,1,1)
end
return P
