-- Layout in logical pixels. The field widget provides painting and input.
return function(ui,id,upgrades)
    local s,w=ui.scale,ui.width/ui.scale
    local text,box,button=ui.text,ui.box,ui.button
    local ice,gold,white,dim=ui.cyan,ui.amber,ui.white,ui.dim
    local xp=Spring.GetUnitExperience(id) or 0
    local stock=math.floor(xp)
    local function status(key) return Spring.GetUnitRulesParam(id,"jw_"..key) or 0 end
    local function label(str,x,y,size,c) text(str,x*s,y*s,size*s,c) end
    local function rect(x,y,a,b,c) box(x*s,y*s,a*s,b*s,c) end
    local function card(r,x,y,a,b,name,tip)
        ui.button(r,x*s,y*s,a*s,b*s,name,tip)
    end
    local dark={0.024,0.070,0.086,0.99}
    local muted={0.11,0.19,0.21,1}
    local back={0.013,0.033,0.045,0.98}
    local steel={0.40,0.55,0.57,1}
    -- Shoulder strip. Keep the current suit and the actual unspent pool visible.
    rect(10,48,w-20,256,back)
    rect(10,302,w-20,2,ice)
    rect(11,260,w-22,42,dark)
    label("COMENDER",24,274,19,white)
    label("SUIT UPGRADES",161,276,13,ice)
    label("1 XP PER RANK",w-450,276,12,dim)
    label(string.format("%.2f XP AVAILABLE",math.floor(xp*100)/100),w-320,274,14,stock>0 and gold or dim)
    rect(w-320,267,141,2,muted)
    rect(w-320,267,141*(xp-stock),2,gold)
    card({toggle=true,special=true},w-153,267,130,28,"Back to orders","Close upgrades   /   Esc")
    local hp,max=Spring.GetUnitHealth(id)
    local ammo=Spring.GetUnitRulesParam(id,"Ammonition") or 0
    label("HULL",25,63,12,dim)
    label(math.ceil(hp).." / "..math.ceil(max),70,62,14,white)
    label("AMMO",223,63,12,dim)
    label(math.floor(ammo).." / "..status("capacity"),277,62,14,white)
    label("STABILITY",391,63,12,dim)
    label(string.format("%.1f / 6",status("stability")),469,62,14,white)
    label("LAZARUS",572,63,12,dim)
    label(tostring(status("rank_LAZARUS")),646,62,14,gold)
    label(status("scrap")==1 and "SCRAP CHARGED" or "SCRAP EMPTY",w-188,63,12,dim)

    local split=math.floor(w*0.46)
    local function group(first,last,start,finish,title,accent)
        label(title,start,234,13,accent)
        rect(start+128,238,finish-start-133,1,muted)
        local cols=first==1 and 5 or 6
        local step=(finish-start)/cols
        for i=first,last do
            local item=upgrades[i]
            local a=start+((i-first)%cols)*step
            local b=164-math.floor((i-first)/cols)*67
            local rank=status("rank_"..item.key)
            local full=rank>=item.cap
            local enabled=not full and stock>0
            local state=full and "Maximum rank" or (enabled and "1 XP" or "Needs 1 XP")
            card({upgrade=item.key,owner=id,disabled=not enabled},a,b,step-5,61,nil,
                item.label.."   /   "..state.."     "..item.tip)
            label(item.label,a+8,b+39,13,enabled and white or dim)
            label(full and "MAX" or (rank.." / "..item.cap),a+8,b+20,11,full and accent or dim)
            local bar=(step-21)/item.cap
            for j=1,item.cap do rect(a+8+bar*(j-1),b+9,bar-2,4,j<=rank and accent or steel) end
            if enabled then label("+",a+step-26,b+18,15,accent) end
        end
    end
    group(1,10,24,split-5,"SUIT SYSTEMS",ice)
    group(11,21,split+10,w-18,"ARMAMENT",gold)
    rect(split,96,1,144,muted)
    rect(24,87,w-48,1,muted)
    return 304*s
end
