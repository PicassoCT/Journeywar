-- Transform world points into the frame of a moving, pitched S3O parent.
-- Positive model X is opposite the engine's right vector.
local Rig = {}
local sin,cos,atan2,sqrt = math.sin,math.cos,math.atan2,math.sqrt

function Rig.frame(id,f)
    local fx,fy,fz,rx,ry,rz,ux,uy,uz = Spring.GetUnitDirection(id)
    f[1],f[2],f[3] = -rx,-ry,-rz
    f[4],f[5],f[6] = ux,uy,uz
    f[7],f[8],f[9] = fx,fy,fz
    return f
end

function Rig.localVector(f,x,y,z)
    return x*f[1]+y*f[2]+z*f[3],x*f[4]+y*f[5]+z*f[6],x*f[7]+y*f[8]+z*f[9]
end

-- Yaw, pitch and bank relative to the chassis. The up vector is the
-- normal of the terrain plane sampled under the load.
function Rig.angles(f,s)
    local x,z = sin(s.yaw),cos(s.yaw)
    local lx,ly,lz = Rig.localVector(f,x,s.gx*x+s.gz*z,z)
    local yaw,pitch = atan2(lx,lz),-atan2(ly,sqrt(lx*lx+lz*lz))
    local nx,ny,nz = Rig.localVector(f,-s.gx,1,-s.gz)
    local side = nx*cos(yaw)-nz*sin(yaw)
    local up = (nx*sin(yaw)+nz*cos(yaw))*sin(pitch)+ny*cos(pitch)
    return yaw,pitch,atan2(-side,up)
end

-- Each rope piece points down its own -Z and parents the next one.
-- Accumulate Ry * Rx so a change of chassis heading cannot twist the line.
function Rig.link(f,dx,dy,dz)
    local x,y,z = Rig.localVector(f,dx,dy,dz)
    local flat = sqrt(x*x+z*z)
    local d = sqrt(flat*flat+y*y)
    if d<0.0001 then return 0,0,0,0,0,0 end
    local yaw,pitch = atan2(-x,-z),atan2(y,flat)
    local cy,sy,cp,sp = cos(yaw),sin(yaw),cos(pitch),sin(pitch)
    for k=1,3 do
        local a,b,c = f[k],f[k+3],f[k+6]
        local forward = a*sy+c*cy
        f[k],f[k+3],f[k+6] = a*cy-c*sy,b*cp+forward*sp,forward*cp-b*sp
    end
    return yaw,pitch,d,x/d,y/d,z/d
end
return Rig
