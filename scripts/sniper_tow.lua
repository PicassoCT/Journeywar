-- Map units and simulation frames. Recoil owns the wheels and the passenger.
-- Integrate a sliding load in world space, independently of chassis yaw.
local Tow = {}
local sqrt, min, max, abs = math.sqrt, math.min, math.max, math.abs
local sin, cos, atan2 = math.sin, math.cos, math.atan2
local function length(x,z) return sqrt(x*x+z*z) end
local function clamp(v,lo,hi) return max(lo,min(v,hi)) end
local REST, EYE = 84, 5
local function contact(s,ground)
    local x,z,r = s.x,s.z,s.radius
    -- The biological mesh is long along local X. Sample in the load's
    -- own frame so a crest under one end rolls it across the slope.
    local sn,cs = sin(s.yaw),cos(s.yaw)
    local half = s.long and 46 or r
    local left,right = ground(x-half*cs,z+half*sn),ground(x+half*cs,z-half*sn)
    local back,front = ground(x-r*sn,z-r*cs),ground(x+r*sn,z+r*cs)
    local side,along = (right-left)/(2*half),(front-back)/(2*r)
    s.gx,s.gz = side*cs+along*sn,along*cs-side*sn
    -- Bridge a shallow dip under the belly without burrowing into a crest.
    s.y = max(ground(x,z),(left+right)*0.5,(front+back)*0.5)
end

-- Construct the shortest taut path above the terrain along the line of
-- pull. A high point redirects tension. A hollow does not suck the rope in.
function Tow.cable(line,ground,ax,ay,az,x,y,z,paid)
    local dx,dz = x-ax,z-az
    local span = length(dx,dz)
    local n = clamp(math.ceil(length(span,y-ay)/14),1,12)
    local heights,peaks = line.heights,line.peaks
    heights[0],heights[n],peaks[1] = ay,y,0
    local count = 1
    for i=1,n do
        if i<n then heights[i] = ground(ax+dx*i/n,az+dz*i/n)+1 end
        while count>1 do
            local a,b = peaks[count-1],peaks[count]
            if (heights[b]-heights[a])*(i-b)>(heights[i]-heights[b])*(b-a) then break end
            count = count-1
        end
        count=count+1
        peaks[count]=i
    end
    local dist = 0
    for j=2,count do
        local a,b = peaks[j-1],peaks[j]
        dist = dist+length(span*(b-a)/n,heights[b]-heights[a])
    end
    local sag = min(16,sqrt(max(0,(paid-dist)*span*0.375)))
    for j=2,count do
        local a,b = peaks[j-1],peaks[j]
        for i=a+1,b do
            local t = i/n
            local h = heights[a]+(heights[b]-heights[a])*(i-a)/(b-a)
            local p = line[i]
            p.x,p.y,p.z = ax+t*dx,max(heights[i],h-4*sag*t*(1-t)),az+t*dz
        end
    end
    local last = peaks[count-1]
    local run = span*(n-last)/n
    line.horizontal = run/max(0.001,length(run,y-heights[last]))
    line.n,line.dist = n,dist
    return dist
end

function Tow.line()
    local line = {peaks={},heights={}}
    for i=1,12 do line[i]={} end
    return line
end

function Tow.new(ground,x,z,heading,weight,ax,ay,az,long)
    local s={x=x,z=z,vx=0,vz=0,yaw=heading,omega=0,weight=weight,
        radius=6+5*weight,line=Tow.line(),pull=0,slip=0,speed=0,
        long=long,rest=long and 116 or REST}
    contact(s,ground)
    s.lastDist=Tow.cable(s.line,ground,ax,ay,az,x,s.y+EYE,z,0)
    s.paid=max(s.rest,s.lastDist)
    return s
end

function Tow.step(s,ground,gravity,ax,ay,az,cx,cz)
    local dx,dz = ax-s.x,az-s.z
    local span = max(0.001,length(dx,dz))
    local ux,uz = dx/span,dz/span
    local paid = max(s.rest,s.paid-1.6/s.weight)
    local dist = Tow.cable(s.line,ground,ax,ay,az,s.x,s.y+EYE,s.z,paid)
    local stretch = dist-paid
    local rate = dist-s.lastDist+s.paid-paid
    s.lastDist,s.paid = dist,paid
    -- A damped spring can only pull. Cap winch force and let the wreck
    -- coast through a stop or a change of direction.
    s.pull = stretch>0 and clamp(0.042*stretch+0.29*rate,0,0.94) or 0
    local tension = s.pull*s.line.horizontal
    local g = gravity/(1+s.gx*s.gx+s.gz*s.gz)
    local force = tension/s.weight
    local vx = s.vx+force*ux-g*s.gx
    local vz = s.vz+force*uz-g*s.gz
    local speed = length(vx,vz)
    local drag = g*(s.speed<0.015 and 0.055 or 0.038)
    local factor = max(0,min(4.5,speed-drag))/max(0.001,speed)
    factor = factor/(1+0.045+0.014*speed)
    vx,vz = vx*factor,vz*factor

    -- Keep the load against the bumper if the driver backs into it.
    local bx,bz = s.x+vx-cx,s.z+vz-cz
    local d = length(bx,bz)
    local clearance = 22+(s.long and 44 or s.radius)
    if d<clearance then
        if d<0.001 then bx,bz,d = -ux,-uz,1 end
        vx,vz = cx+bx*clearance/d-s.x,cz+bz*clearance/d-s.z
    end
    s.x,s.z,s.vx,s.vz = s.x+vx,s.z+vz,vx,vz
    s.speed=length(vx,vz)
    if s.speed>0.06 then
        -- Align the long axis gradually. A slow reversal should not spin
        -- a resting carcass through half a turn.
        local angle = atan2(vx,vz)-s.yaw-(s.long and math.pi/2 or 0)
        s.omega = s.omega+0.012*sin(2*angle)*min(1,s.speed)/s.weight
    end
    s.omega=clamp(s.omega*0.85,-0.052,0.052)
    s.yaw=s.yaw+s.omega
    contact(s,ground)

    -- Only the component of downhill weight *away* from the bumper can
    -- pull the truck down the slope. A slack line transmits no impulse.
    local downhill = max(0,s.gx*ux+s.gz*uz)
    local reaction = min(tension,s.weight*g*downhill)
    s.slip = reaction>0 and min(0.14,s.slip+reaction) or 0
    s.backX,s.backZ = -ux,-uz
    s.strain = min(1,tension*2.5+reaction*8)
    return dist<179
end
return Tow
