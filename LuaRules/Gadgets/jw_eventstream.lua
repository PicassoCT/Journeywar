function gadget:GetInfo()
    return {name="EventStream",desc="Schedule synced actions by frame",layer=0,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local waiting, stream = {}, {}
GG.EventStream, GG.EventStreamID, GG.EventStreamDeactivate = stream, 0, {}
local function schedule(event, frame)
    -- Same-frame callbacks could otherwise append to an already drained list.
    local due = math.max(Spring.GetGameFrame()+1, math.ceil(frame))
    local bucket = waiting[due] or {}
    waiting[due] = bucket
    bucket[#bucket+1] = event.id
    event.due, event.index = due, #bucket
end

function stream:CreateEvent(action, pack, frame)
    local id = GG.EventStreamID
    GG.EventStreamID = id+1
    local event = {id=id,action=action,persPack=pack}
    schedule(event,frame or Spring.GetGameFrame()+1)
    event.startFrame = event.due
    self[id] = event
    return id
end

function stream:DeactivateEvent(id)
    local event = self[id]
    if not event then return false end
    local bucket = waiting[event.due]
    if bucket then
        bucket[event.index] = false -- keep the order and length stable
    end
    self[id] = nil
    return true
end

function gadget:GameFrame(frame)
    local cancelled = GG.EventStreamDeactivate
    for key,value in pairs(cancelled) do
        stream:DeactivateEvent(value==true and key or value)
        cancelled[key] = nil
    end
    local bucket = waiting[frame]
    if not bucket then return end
    waiting[frame] = nil
    for _,id in ipairs(bucket) do
        local event = stream[id]
        if event then
            local due,pack = event.action(id,frame,event.persPack,event.startFrame)
            if stream[id] and due then
                event.persPack = pack
                schedule(event,due)
            else
                stream[id] = nil
            end
        end
    end
end
