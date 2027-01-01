-- Lengths in map units, time in simulation frames. No engine state in this module.
local IK = {}
local atan2, acos, sqrt = math.atan2, math.acos, math.sqrt
local min, max = math.min, math.max
local function clamp(v, lo, hi) return max(lo, min(hi, v)) end
local function smooth(t) return t*t*(3-2*t) end
local function length(x, z) return sqrt(x*x+z*z) end

-- Hip yaw puts the thigh and shin in a vertical plane. Their small X offsets
-- stay perpendicular to that plane throughout the bend. The spike stays upright.
function IK.leg(hip, knee, ankle, tip, spreadX, spreadZ)
    local a, b = length(knee[2], knee[3]), length(ankle[2], ankle[3])
    return {
        hip=hip, tip=tip, homeX=hip[1]+spreadX, homeZ=hip[3]+spreadZ,
        side=knee[1]+ankle[1]+tip[1], a=a, b=b,
        thighRest=atan2(-knee[3],-knee[2]), shinRest=atan2(-ankle[3],-ankle[2]),
        reach=a+b-0.5
    }
end

-- Project the foot relative to its socket into the bend plane. Return the
-- maximum height of the body pivot with this foot still touching the ground.
function IK.project(leg, x, z)
    local radial = sqrt(max(0, x*x+z*z-leg.side*leg.side))
    leg.yaw = atan2(-x,-z)+atan2(leg.side,radial)
    leg.out = radial+leg.tip[3]
    leg.ankleY = leg.y-leg.tip[2]-leg.hip[2]
    return leg.ankleY+sqrt(max(0,leg.reach*leg.reach-leg.out*leg.out))
end

function IK.solve(leg, bodyY)
    local down = bodyY-leg.ankleY
    local a, b = leg.a, leg.b
    -- A cliff, a transport or a near-zero target must never produce NaN.
    local d = clamp(length(leg.out,down), math.abs(a-b)+0.01, a+b-0.01)
    local bend = acos(clamp((d*d-a*a-b*b)/(2*a*b),-1,1))
    local thigh = atan2(leg.out,down)+acos(clamp((a*a+d*d-b*b)/(2*a*d),-1,1))
    local pitch = thigh-leg.thighRest
    local knee = leg.thighRest-leg.shinRest-bend
    return leg.yaw, pitch, knee, -pitch-knee
end

-- Keep contacts in world space. Actual changes in the home position include
-- translation, turning in place, braking and the slower climb up a slope.
function IK.step(gait, frame, x, z, fx, fz, ground)
    local dt = max(1, frame-(gait.frame or frame))
    local reset = not gait.frame or length(x-gait.x,z-gait.z)>32
    gait.frame, gait.x, gait.z = frame, x, z
    if reset then gait.swing=nil end
    local candidate, error2, fastest = nil, 0, 0
    for i=1,3 do
        local leg = gait[i]
        local hx = x+fz*leg.homeX+fx*leg.homeZ
        local hz = z-fx*leg.homeX+fz*leg.homeZ
        if reset then
            leg.x, leg.z, leg.hx, leg.hz = hx, hz, hx, hz
        end
        leg.vx, leg.vz = (hx-leg.hx)/dt, (hz-leg.hz)/dt
        leg.hx, leg.hz = hx, hz
        fastest = max(fastest, length(leg.vx,leg.vz))
        local dx, dz = hx-leg.x, hz-leg.z
        local distance2 = dx*dx+dz*dz
        if distance2>error2 then candidate, error2 = leg, distance2 end
    end

    local moving = fastest>0.04
    local threshold = moving and 10 or 1.5
    if not gait.swing and error2>threshold*threshold then
        local leg = candidate
        gait.swing = leg
        leg.start, leg.sx, leg.sz = frame, leg.x, leg.z
        local speed = length(leg.vx,leg.vz)
        leg.duration = clamp(math.ceil(11/max(speed,0.1)),6,13)
        local lead = moving and min(leg.duration+7, 20/max(speed,0.1)) or 0
        leg.tx, leg.tz = leg.hx+lead*leg.vx, leg.hz+lead*leg.vz
        leg.lift = clamp(length(leg.tx-leg.sx,leg.tz-leg.sz)*0.43,4,16)
        leg.startY, leg.endY = ground(leg.sx,leg.sz), ground(leg.tx,leg.tz)
    end

    for i=1,3 do
        local leg = gait[i]
        if gait.swing==leg then
            local t = min(1,(frame-leg.start)/leg.duration)
            local u = smooth(t)
            leg.x = leg.sx+(leg.tx-leg.sx)*u
            leg.z = leg.sz+(leg.tz-leg.sz)*u
            local floor = ground(leg.x,leg.z)
            if t==1 then
                leg.y, gait.swing = floor, nil
            else
                local ramp = leg.startY+(leg.endY-leg.startY)*u
                leg.y = max(floor,ramp)+leg.lift*16*t*t*(1-t)*(1-t)
            end
        else
            -- A mine can change the terrain under a stationary unit.
            leg.y = ground(leg.x,leg.z)
        end
    end
    return moving or gait.swing~=nil, dt
end
return IK
