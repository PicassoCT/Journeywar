-- All times are simulation frames. Recoil handles cloak, energy and visibility.
function newTigerAmbush()
    local charge,active,cooldown=900,270,150
    local state={untilFrame=0,nextStrike=0,peaceAt=0}

    function state:release(frame)
        if self.since and frame-self.since>=charge then
            self.untilFrame=frame+active
        end
        self.since=nil
    end

    function state:interrupt(frame)
        self.since=nil
        self.peaceAt=frame+cooldown
    end

    function state:update(frame,hidden)
        if not hidden then self:release(frame) end
        if frame<self.untilFrame then return -1 end
        if hidden and frame>=self.peaceAt then
            self.since=self.since or frame
            return math.min(100,math.floor((frame-self.since)*100/charge))
        end
        return 0
    end

    function state:ready(frame)
        return frame>=self.nextStrike
    end

    function state:strike(frame)
        self.nextStrike=frame+(frame<self.untilFrame and 9 or 27)
    end
    return state
end
