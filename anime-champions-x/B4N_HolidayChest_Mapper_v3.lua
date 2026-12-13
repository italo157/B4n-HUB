-- B4N HUB | Holiday Raid Chest Mapper v3.0
-- Passively learns actual XYZ positions from live Christmas Raid instances.
-- Works alongside B4N HUB. Does not teleport, fire remotes, or equip teams.
-- This is a measurement tool: it records candidates, not guaranteed rewards.

local Players=game:GetService("Players")
local CS=game:GetService("CollectionService")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local env=(type(getgenv)=="function" and getgenv()) or _G
local GUI_NAME="B4N_HolidayChest_Mapper_v3"
local SAVE_FILE="B4N_HolidayChest_Map_v3.json"
local LOG_FILE="B4N_HolidayChest_Map_v3.txt"

local old=playerGui:FindFirstChild(GUI_NAME)
if not old then
    local ok,core=pcall(function()return game:GetService("CoreGui")end)
    if ok and core then old=core:FindFirstChild(GUI_NAME) end
end
if old and old.Parent and env.__B4N_HOLIDAY_MAPPER_V3_RUNNING then
    old.Enabled=true
    local p=old:FindFirstChild("Panel")
    if p then p.Visible=true p.Position=UDim2.fromScale(.5,.5) end
    print("[B4N MAP] Existing mapper restored.")
    return
end
if old then pcall(function()old:Destroy()end)end

local alive=true
local runId=tostring(game.JobId)
local data={
    version=3, placeId=game.PlaceId, jobId=runId,
    createdAt=os.time(), updatedAt=os.time(),
    anchors={}, sites={}, observations={}, guardDeaths={}, runs={}
}
if type(isfile)=="function" and type(readfile)=="function" then
    for _,filename in ipairs({SAVE_FILE,"B4N_HolidayChest_Map_v2.json"}) do
        local ok,exists=pcall(isfile,filename)
        if ok and exists then
            local okFile,raw=pcall(readfile,filename)
            if okFile and type(raw)=="string" then
                local okJson,parsed=pcall(function()return HttpService:JSONDecode(raw)end)
                if okJson and type(parsed)=="table"
                    and (parsed.version==2 or parsed.version==3)
                    and tonumber(parsed.placeId)==game.PlaceId then
                    data.anchors=parsed.anchors or {}
                    data.sites=parsed.sites or {}
                    data.observations=parsed.observations or {}
                    data.guardDeaths=parsed.guardDeaths or {}
                    data.runs=parsed.runs or {}
                    break
                end
            end
        end
    end
end

local gui=Instance.new("ScreenGui")
gui.Name=GUI_NAME
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=100002
gui.Parent=playerGui
local panel=Instance.new("Frame")
panel.Name="Panel"
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromOffset(550,316)
panel.BackgroundColor3=Color3.fromRGB(24,26,37)
panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,13)

local function label(txt,x,y,w,h,size,color,bold)
    local l=Instance.new("TextLabel")
    l.BackgroundTransparency=1
    l.Position=UDim2.fromOffset(x,y)
    l.Size=UDim2.fromOffset(w,h)
    l.Font=bold and Enum.Font.GothamBold or Enum.Font.Code
    l.TextSize=size or 13
    l.TextColor3=color or Color3.fromRGB(213,223,239)
    l.Text=txt
    l.TextWrapped=true
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.TextYAlignment=Enum.TextYAlignment.Top
    l.Parent=panel
    return l
end
local function button(txt,x,y,w,h)
    local b=Instance.new("TextButton")
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundColor3=Color3.fromRGB(61,86,143)
    b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamSemibold
    b.TextSize=12
    b.Text=txt
    b.Parent=panel
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
    return b
end
label("B4N  /  MAPA DE BAUS SECRETOS  /  NATAL",12,11,480,28,16,Color3.fromRGB(244,233,255),true)
local xBtn=button("X",510,8,30,27)
local minimizeBtn=button("_",474,8,30,27)
local detail=label("Aguardando baus na Raid...",14,48,516,152,12)
local message=label("Mapa passivo: nao troca time nem interfere no combate.",14,200,516,36,11,Color3.fromRGB(157,190,237))
local caveBtn=button("Marcar Caverna",12,254,155,36)
local wallBtn=button("Marcar Parede falsa",176,254,174,36)
local saveBtn=button("Salvar + Copiar",359,254,176,36)
local newRun
local resetBtn=button("Nova Raid",390,216,145,30)
resetBtn.BackgroundColor3=Color3.fromRGB(96,72,134)
resetBtn.MouseButton1Click:Connect(function()
    newRun("reinicio manual")
end)
local restoreBtn=Instance.new("TextButton")
restoreBtn.Name="ReabrirMapa"
restoreBtn.Position=UDim2.new(1,-160,1,-68)
restoreBtn.Size=UDim2.fromOffset(145,42)
restoreBtn.Text="Mapa Baús / Abrir"
restoreBtn.Font=Enum.Font.GothamBold
restoreBtn.TextSize=12
restoreBtn.BackgroundColor3=Color3.fromRGB(68,93,171)
restoreBtn.TextColor3=Color3.new(1,1,1)
restoreBtn.Visible=false
restoreBtn.Parent=gui
Instance.new("UICorner",restoreBtn).CornerRadius=UDim.new(0,10)
minimizeBtn.MouseButton1Click:Connect(function()
    panel.Visible=false
    restoreBtn.Visible=true
end)
restoreBtn.MouseButton1Click:Connect(function()
    panel.Visible=true
    panel.Position=UDim2.fromScale(.5,.5)
    restoreBtn.Visible=false
end)

local lines={}
local seenInst=setmetatable({}, {__mode="k"})
local instanceObs=setmetatable({}, {__mode="k"})
local lastSave=0
local captures=0
local pending=0
local conn={}
local recentDeaths={}
local trackedHumanoids=setmetatable({}, {__mode="k"})
local trackedChestProps=setmetatable({}, {__mode="k"})
local deathCount=0
local fastSweepUntil=0
local fastSweepActive=false
local runIndex=0
local currentRun=nil
local lastGamemode=tostring(workspace:GetAttribute("GamemodeId") or "")
local lastChestUpdate=0
local function fmtPos(pos)
    return string.format("(%.1f, %.1f, %.1f)",pos.X,pos.Y,pos.Z)
end
local function pack(pos)
    return {x=math.floor(pos.X*10+.5)/10,y=math.floor(pos.Y*10+.5)/10,z=math.floor(pos.Z*10+.5)/10}
end
local function unpackPos(t)
    if type(t)~="table" then return nil end
    if type(t.x)~="number" or type(t.y)~="number" or type(t.z)~="number" then return nil end
    return Vector3.new(t.x,t.y,t.z)
end
local function note(s)
    local row=os.date("!%H:%M:%S").." | "..tostring(s)
    table.insert(lines,row)
    if #lines>250 then table.remove(lines,1) end
    print("[B4N-MAP] "..row)
end
local function save(force)
    if not force and os.clock()-lastSave<2.5 then return end
    lastSave=os.clock()
    data.updatedAt=os.time()
    if type(writefile)=="function" then
        local ok,err=pcall(writefile,SAVE_FILE,HttpService:JSONEncode(data))
        if not ok then warn("[B4N-MAP] JSON: "..tostring(err)) end
        pcall(writefile,LOG_FILE,table.concat(lines,"\n"))
    end
end
local function getPlayerPos()
    local char=player.Character
    local part=char and char:FindFirstChild("HumanoidRootPart")
    return part and part.Position or nil
end
local function position(inst)
    if not inst or not inst.Parent then return nil end
    local target=inst
    if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") then target=inst.Parent end
    if target and target:IsA("Attachment") then return target.WorldPosition end
    if target and target:IsA("BasePart") then return target.Position end
    if target and target:IsA("Model") then
        local ok,p=pcall(function()return target:GetPivot().Position end)
        if ok then return p end
    end
    local part=target and target:FindFirstChildWhichIsA("BasePart",true)
    return part and part.Position or nil
end
local function chestWord(name)
    local n=tostring(name or ""):lower()
    return n:find("chest",1,true) or n:find("treasure",1,true)
        or n:find("bau",1,true) or n:find("baú",1,true)
        or n:find("secretbox",1,true)
        or n:find("loot",1,true) or n:find("crate",1,true)
end
local function attributes(inst)
    local list={}
    local count=0
    if not inst then return list end
    local attrs=inst:GetAttributes()
    for k,v in pairs(attrs) do
        if count<16 then
            count=count+1
            local t=typeof(v)
            if t=="string" or t=="number" or t=="boolean" then list[k]=v
            else list[k]=tostring(v):sub(1,90) end
        end
    end
    return list
end
local function canonical(inst)
    if not inst or not inst.Parent then return nil end
    local p=inst
    local named=nil
    -- Prefer the nearest actionable chest, not the enclosing Cave or Map model.
    for i=1,5 do
        if not p or p==workspace then break end
        if p:IsA("Model") or p:IsA("BasePart") then
            if p:GetAttribute("ChestId")~=nil or CS:HasTag(p,"Chest") then
                return p
            end
            if not named and chestWord(p.Name) then named=p end
        end
        p=p.Parent
    end
    if named then return named end
    if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") then
        local parent=inst.Parent
        if parent and parent:IsA("Attachment") then parent=parent.Parent end
        return parent
    end
    return inst
end
local function candidate(inst)
    if not inst or not inst.Parent or not inst:IsDescendantOf(workspace) then return false,nil end
    if not (inst:IsA("Model") or inst:IsA("BasePart")
        or inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector")) then
        return false,nil
    end
    if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then return false,nil end
    local root=canonical(inst)
    if not root then return false,nil end
    local tags=CS:GetTags(root)
    local cid=root:GetAttribute("ChestId")
    local signals={}
    local score=0
    if cid~=nil then score=score+7 table.insert(signals,"ChestId") end
    if CS:HasTag(root,"Chest") then score=score+7 table.insert(signals,"tag Chest") end
    if chestWord(root.Name) then score=score+3 table.insert(signals,"nome") end
    local pr=nil
    if inst:IsA("ProximityPrompt") then pr=inst end
    if not pr then pr=root:FindFirstChildWhichIsA("ProximityPrompt",true) end
    local click=inst:IsA("ClickDetector") and inst or root:FindFirstChildWhichIsA("ClickDetector",true)
    if pr then
        score=score+2
        table.insert(signals,"prompt")
        local action=(tostring(pr.ActionText).." "..tostring(pr.ObjectText)):lower()
        if chestWord(action) or action:find("open",1,true)
            or action:find("claim",1,true) or action:find("abrir",1,true)
            or action:find("collect",1,true) or action:find("coletar",1,true) then
            score=score+2
        end
    end
    if click then score=score+2 table.insert(signals,"click") end
    if score<3 then return false,nil end
    -- Holiday gift enemies and decorative effects are different from chests.
    local low=root.Name:lower()
    if (low:find("gift") or low:find("present")) and not cid
        and not CS:HasTag(root,"Chest") then return false,nil end
    local pos=position(root) or position(inst)
    if not pos then return false,nil end
    return true,{
        root=root,pos=pos,tags=tags,cid=cid,score=score,
        signals=table.concat(signals,"+"),prompt=pr,
        click=click,kind=inst.ClassName
    }
end
local function distanceXZ(a,b)
    local dx=a.X-b.X
    local dz=a.Z-b.Z
    return math.sqrt(dx*dx+dz*dz)
end
local function siteFor(pos)
    local best,bestDistance=nil,math.huge
    for id,site in pairs(data.sites) do
        local p=unpackPos(site.position)
        if p then
            local d=distanceXZ(pos,p)
            if d<bestDistance then best=id bestDistance=d end
        end
    end
    if best and bestDistance<52 then return best end
    local id=tostring(#data.sites+1)
    while data.sites[id] do id=tostring(tonumber(id)+1) end
    data.sites[id]={id=id,position=pack(pos),firstSeen=os.time(),lastSeen=os.time(),count=0}
    return id
end

-- A player's marked hiding place is a valid preliminary XYZ even if the
-- hidden chest has not spawned or is named differently from a normal Chest.
local function ensureAnchorSite(name,pos)
    local id=nil
    local closest,closestDist=nil,math.huge
    for siteId,site in pairs(data.sites) do
        local sitePos=unpackPos(site.position)
        if sitePos and site.label==name then
            local dist=distanceXZ(pos,sitePos)
            if dist<closestDist then closest=siteId closestDist=dist end
        end
    end
    if closest and closestDist<125 then id=closest end
    if not id then
        for siteId,site in pairs(data.sites) do
            local other=unpackPos(site.position)
            if other and not site.label and distanceXZ(other,pos)<18 then
                id=siteId
                break
            end
        end
    end
    if not id then
        local index=1
        while data.sites[tostring(index)] do index+=1 end
        id=tostring(index)
        data.sites[id]={id=id,position=pack(pos),
            firstSeen=os.time(),lastSeen=os.time(),count=0,
            referenceOnly=true}
    end
    local site=data.sites[id]
    site.label=name
    site.anchorPosition=pack(pos)
    site.anchorMarkedAt=os.time()
    if (site.count or 0)==0 then
        site.referenceOnly=true
        site.position=pack(pos)
    end
    return id
end
-- Restore marks made in previous v3/v2 sessions.
for name,record in pairs(data.anchors) do
    local p=record and unpackPos(record.position)
    if p and (name=="Parede falsa" or name=="Caverna") then
        ensureAnchorSite(name,p)
    end
end

-- A given Christmas run has exactly ONE active secret-chest site.
-- Other known coordinates remain in the history for future runs.
newRun=function(reason)
    runIndex+=1
    -- Reset live discovery per raid without losing the two saved sites.
    seenInst=setmetatable({}, {__mode="k"})
    instanceObs=setmetatable({}, {__mode="k"})
    recentDeaths={}
    deathCount=0
    currentRun={id=runId..":"..tostring(runIndex),startedAt=os.time(),
        selectedSite=nil,activeVariant=nil,confirmed=false,
        caveStatus="unknown",wallStatus="unknown",reason=reason}
    table.insert(data.runs,currentRun)
    if #data.runs>50 then table.remove(data.runs,1) end
    note("NEW RUN "..currentRun.id.." | " .. tostring(reason))
    save(true)
end
local function classify(pos,path)
    local lower=path:lower()
    if lower:find("cave") or lower:find("cavern") or lower:find("gruta") then return "Caverna" end
    if lower:find("falsewall") or lower:find("fakewall") or lower:find("parede") then return "Parede falsa" end
    for name,record in pairs(data.anchors) do
        local vec=unpackPos(record.position)
        if vec and distanceXZ(pos,vec)<90 then return name end
    end
    return nil
end
local function nearbyDeath(pos)
    local found,bestDist=nil,math.huge
    for i=#recentDeaths,1,-1 do
        local death=recentDeaths[i]
        if os.clock()-death.clock<=12 then
            local d=(death.pos-pos).Magnitude
            if d<=115 and d<bestDist then found,bestDist=death,d end
        end
    end
    return found,bestDist
end
local function classifyExclusive(loc,siteId,verified)
    if not currentRun or not verified then return end
    if loc~="Caverna" and loc~="Parede falsa" then return end
    if currentRun.confirmed and currentRun.activeVariant~=loc then
        note("CONFLITO: pista na "..loc.." mas ativo="..tostring(currentRun.activeVariant))
        return
    end
    if not currentRun.confirmed then
        currentRun.activeVariant=loc
        currentRun.selectedSite=siteId
        currentRun.confirmed=true
        currentRun.caveStatus=(loc=="Caverna") and "ACTIVE" or "INACTIVE"
        currentRun.wallStatus=(loc=="Parede falsa") and "ACTIVE" or "INACTIVE"
        note("VARIANTE ATIVA: "..loc.." | Outro esconderijo INATIVO nesta Raid")
    end
end
local function capture(inst,source)
    if not alive then return end
    local gm=tostring(workspace:GetAttribute("GamemodeId") or "")
    if gm~="raid" then return end
    local yes,c=candidate(inst)
    if not yes then return end
    local root=c.root
    -- The same preloaded chest may change tags, ChestId, or prompt.Enabled
    -- after its guards die. Score alone cannot detect that transition.
    local visualPart=root:IsA("BasePart") and root or root:FindFirstChildWhichIsA("BasePart",true)
    local visible=visualPart and visualPart.Transparency<.95 or false
    local sig=tostring(c.score).."|"..tostring(c.cid)..
        "|" .. tostring(c.prompt and c.prompt.Enabled)..
        "|" .. tostring(c.prompt and c.prompt.ActionText)..
        "|" .. tostring(c.click~=nil)..
        "|" .. tostring(visible)
    local old=seenInst[root]
    local death,deathDist=nearbyDeath(c.pos)
    local isNew=(old==nil)
    local changed=(not isNew and old.sig~=sig)
    local postDeath=death~=nil
    local strong=c.cid~=nil or CS:HasTag(root,"Chest")
        or (c.prompt and c.prompt.Enabled)
    local verified=postDeath and strong and (
        (isNew and source~="periodic")
        or (changed and source~="periodic")
        or (source=="Chest tag added")
        or (source=="ChestId changed")
        or (source=="prompt Enabled changed")
    )
    if old and not changed and not (postDeath and not old.linked) then return end
    seenInst[root]={sig=sig,linked=postDeath}
    local siteId=(old and old.siteId) or siteFor(c.pos)
    seenInst[root].siteId=siteId
    local site=data.sites[siteId]
    local path=root:GetFullName()
    local loc=classify(c.pos,path) or site.label
    if loc then site.label=loc end
    site.position=pack(c.pos)
    site.lastSeen=os.time()
    if isNew then
        site.count=(site.count or 0)+1
        site.referenceOnly=false
    end
    local prevObs=instanceObs[root]
    if prevObs and not isNew then
        prevObs.score=c.score
        prevObs.tags=c.tags
        prevObs.chestId=c.cid~=nil and tostring(c.cid) or nil
        prevObs.signals=c.signals
        prevObs.attributes=attributes(root)
        prevObs.prompt=c.prompt and {
            name=c.prompt.Name,enabled=c.prompt.Enabled,
            action=c.prompt.ActionText,object=c.prompt.ObjectText
        } or nil
        prevObs.click=c.click~=nil
        prevObs.lastChange=source
        if postDeath then
            prevObs.guardDeath={position=pack(death.pos),
                mob=death.mob,seconds=os.clock()-death.clock,
                distance=math.floor(deathDist*10+.5)/10}
            prevObs.afterGuard=true
            prevObs.verified=verified or prevObs.verified
        end
    else
        local observed={
            timestamp=os.time(),jobId=runId,siteId=siteId,
            position=pack(c.pos),source=source,score=c.score,
            name=root.Name,path=path:sub(1,300),class=root.ClassName,
            tags=c.tags,chestId=c.cid~=nil and tostring(c.cid) or nil,
            signals=c.signals,attributes=attributes(root),
            prompt=c.prompt and {
                name=c.prompt.Name,enabled=c.prompt.Enabled,
                action=c.prompt.ActionText,object=c.prompt.ObjectText
            } or nil,click=c.click~=nil,
            playerPosition=getPlayerPos() and pack(getPlayerPos()) or nil,
            verified=verified,afterGuard=postDeath
        }
        if postDeath then
            observed.guardDeath={position=pack(death.pos),
                mob=death.mob,seconds=os.clock()-death.clock,
                distance=math.floor(deathDist*10+.5)/10}
        end
        table.insert(data.observations,observed)
        instanceObs[root]=observed
        if #data.observations>240 then table.remove(data.observations,1)end
        captures+=1
    end
    if postDeath then
        site.lastGuardPos=pack(death.pos)
        site.lastGuardName=death.mob
    end
    classifyExclusive(loc,siteId,verified)
    note(string.format("%s site %s [%s] XYZ=%s cid=%s afterDeath=%s verified=%s via=%s",
        isNew and "FOUND" or "CHANGED",
        siteId,tostring(loc or "sem local"),
        fmtPos(c.pos),tostring(c.cid),
        tostring(postDeath),tostring(verified),source))
    save(true)
end
local function isPossibleEnemyHumanoid(h)
    if not h or not h:IsA("Humanoid") then return false end
    local model=h.Parent
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if player.Character and model:IsDescendantOf(player.Character) then return false end
    local lower=model:GetFullName():lower()
    if lower:find("champion",1,true) or lower:find("companion",1,true)
        or lower:find("follower",1,true) or lower:find("pet",1,true) then
        return false
    end
    return true
end
local function scanChest(reason)
    if not alive or workspace:GetAttribute("GamemodeId")~="raid" then return end
    for _,inst in ipairs(workspace:GetDescendants()) do
        if not alive then break end
        if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector")
            or ((inst:IsA("Model") or inst:IsA("BasePart"))
                and (chestWord(inst.Name) or inst:GetAttribute("ChestId")~=nil
                    or CS:HasTag(inst,"Chest"))) then
            pcall(capture,inst,reason)
        end
    end
end
local function onEnemyDeath(h)
    if not alive or workspace:GetAttribute("GamemodeId")~="raid" then return end
    local model=h.Parent
    if not model then return end
    local pos=position(model)
    if not pos then return end
    deathCount+=1
    local death={clock=os.clock(),pos=pos,mob=model.Name}
    table.insert(recentDeaths,death)
    if #recentDeaths>30 then table.remove(recentDeaths,1) end
    table.insert(data.guardDeaths,{run=currentRun and currentRun.id,
        at=os.time(),mob=model.Name,position=pack(pos)})
    if #data.guardDeaths>200 then table.remove(data.guardDeaths,1) end
    note("MOB DOWN | "..model.Name.." | "..fmtPos(pos).." | observando surgimento de bau")
    fastSweepUntil=math.max(fastSweepUntil,os.clock()+9)
    save(true)
    if fastSweepActive then return end
    fastSweepActive=true
    task.spawn(function()
        local steps={.1,.25,.55,1.1,1.9,3,4.5}
        local idx=1
        while alive and os.clock()<fastSweepUntil do
            task.wait(steps[math.min(idx,#steps)])
            scanChest("post-guard death")
            idx+=1
        end
        fastSweepActive=false
    end)
end
local function trackHumanoid(h)
    if trackedHumanoids[h] or not isPossibleEnemyHumanoid(h) then return end
    trackedHumanoids[h]=true
    local died=false
    local function dead()
        if died then return end
        died=true
        pcall(onEnemyDeath,h)
    end
    table.insert(conn,h.Died:Connect(dead))
    table.insert(conn,h.HealthChanged:Connect(function(health)
        if health<=0 then dead() end
    end))
end
local function trackChestProps(inst)
    if trackedChestProps[inst] or not inst.Parent then return end
    trackedChestProps[inst]=true
    if inst:IsA("ProximityPrompt") then
        for _,key in ipairs({"Enabled","ActionText","ObjectText"}) do
            table.insert(conn,inst:GetPropertyChangedSignal(key):Connect(function()
                if alive then pcall(capture,inst,"prompt "..key.." changed") end
            end))
        end
    elseif inst:IsA("Model") or inst:IsA("BasePart") then
        table.insert(conn,inst:GetAttributeChangedSignal("ChestId"):Connect(function()
            if alive then pcall(capture,inst,"ChestId changed") end
        end))
        local function watchPart(part,parent)
            if trackedChestProps[part] then return end
            trackedChestProps[part]=true
            table.insert(conn,part:GetPropertyChangedSignal("Transparency"):Connect(function()
                if alive then pcall(capture,parent,"visibility changed") end
            end))
        end
        if inst:IsA("BasePart") then
            table.insert(conn,inst:GetPropertyChangedSignal("Transparency"):Connect(function()
                if alive then pcall(capture,inst,"visibility changed") end
            end))
        elseif chestWord(inst.Name) or inst:GetAttribute("ChestId")~=nil
                or CS:HasTag(inst,"Chest") then
            -- Observe preloaded model pieces as they become visible after a kill.
            for _,child in ipairs(inst:GetDescendants()) do
                if child:IsA("BasePart") then watchPart(child,inst)
                elseif child:IsA("ProximityPrompt") then trackChestProps(child) end
            end
        end
    end
end
local function watch(inst)
    if not alive or workspace:GetAttribute("GamemodeId")~="raid" then return end
    if inst:IsA("Humanoid") then trackHumanoid(inst) return end
    local candidateKind=inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector")
        or ((inst:IsA("Model") or inst:IsA("BasePart"))
            and (chestWord(inst.Name) or inst:GetAttribute("ChestId")~=nil
                or CS:HasTag(inst,"Chest")))
    if candidateKind then
        trackChestProps(inst)
        pcall(capture,inst,"spawn")
        if inst:IsA("Model") or inst:IsA("BasePart") then
            task.delay(.4,function()
                if alive and inst.Parent then
                    trackChestProps(inst)
                    pcall(capture,inst,"spawn delayed")
                end
            end)
        end
    elseif inst:IsA("Model") then
        -- Newly created generic model may receive a ChestId later.
        trackChestProps(inst)
    end
end
table.insert(conn,workspace.DescendantAdded:Connect(watch))
table.insert(conn,CS:GetInstanceAddedSignal("Chest"):Connect(function(inst)
    if alive then
        trackChestProps(inst)
        pcall(capture,inst,"Chest tag added")
    end
end))

local function mark(name)
    local pos=getPlayerPos()
    if not pos then message.Text="Personagem ainda nao carregado." return end
    data.anchors[name]={position=pack(pos),markedAt=os.time(),jobId=runId}
    local siteId=ensureAnchorSite(name,pos)
    note("ANCHOR "..name.." XYZ="..fmtPos(pos).." | Local "..siteId..
        " | local provisoriamente marcado; bau nao detectado")
    message.Text="Esconderijo registrado: "..name.." "..fmtPos(pos)
    save(true)
end
caveBtn.MouseButton1Click:Connect(function()mark("Caverna")end)
wallBtn.MouseButton1Click:Connect(function()mark("Parede falsa")end)
saveBtn.MouseButton1Click:Connect(function()
    save(true)
    local textReport="B4N Natal / PlaceId "..tostring(game.PlaceId).."\n"
    for id,site in pairs(data.sites) do
        local p=unpackPos(site.position)
        if p then
            textReport=textReport..string.format("Local %s | %s | XYZ=%s | status=%s | bausDetectados=%d\n",
                id,tostring(site.label or "nao identificado"),fmtPos(p),
                (site.referenceOnly and (site.count or 0)==0) and "REFERENCIA MANUAL" or "OBJETO DETECTADO",
                site.count or 0)
        end
    end
    if type(setclipboard)=="function" then
        pcall(setclipboard,textReport)
        message.Text="Mapa salvo e resumo copiado. Arquivo: "..SAVE_FILE
    else
        message.Text="Mapa salvo. Copia automatica indisponivel."
    end
    print(textReport)
end)
local function stop()
    alive=false
    env.__B4N_HOLIDAY_MAPPER_V3_RUNNING=false
    for _,connection in ipairs(conn) do pcall(function()connection:Disconnect()end)end
    save(true)
    if gui then gui:Destroy() end
end
xBtn.MouseButton1Click:Connect(stop)
gui.Destroying:Connect(function()
    if alive then
        alive=false
        env.__B4N_HOLIDAY_MAPPER_V3_RUNNING=false
        for _,connection in ipairs(conn) do pcall(function()connection:Disconnect()end)end
        save(true)
    end
end)
env.__B4N_HOLIDAY_MAPPER_V3_RUNNING=true
newRun("inicial")
note("Mapeador iniciado; place="..tostring(game.PlaceId).."; gameMode="..tostring(workspace:GetAttribute("GamemodeId")))
task.spawn(function()
    while alive do
        local gm=tostring(workspace:GetAttribute("GamemodeId") or "")
        if gm=="raid" and lastGamemode~="raid" then newRun("entrada na Raid") end
        lastGamemode=gm
        if gm=="raid" then
            scanChest("periodic")
            for _,d in ipairs(workspace:GetDescendants()) do
                if not alive then break end
                if d:IsA("Humanoid") then trackHumanoid(d)
                elseif d:IsA("Model") and
                    (chestWord(d.Name) or d:GetAttribute("ChestId")~=nil
                        or CS:HasTag(d,"Chest")) then trackChestProps(d) end
            end
        end
        local siteList={}
        for id,site in pairs(data.sites) do
            local p=unpackPos(site.position)
            if p then
                table.insert(siteList,{id=id,p=p,label=site.label or "desconhecido",count=site.count or 0})
            end
        end
        table.sort(siteList,function(a,b)return tonumber(a.id)<tonumber(b.id)end)
        local display={}
        for i=1,math.min(#siteList,3) do
            local site=siteList[i]
            local recorded=data.sites[site.id]
            local status=(recorded.referenceOnly and site.count==0) and "LOCAL MARCADO" or "OBJETO DETECTADO"
            table.insert(display,string.format("Local %s [%s] %s %s",
                site.id,site.label,fmtPos(site.p),status))
        end
        if #display==0 then
            table.insert(display,"Ainda nao ha coordenadas confirmadas.")
            table.insert(display,"Aguardando aparecer um bau apos derrotar os guardas.")
        end
        local chosen=currentRun and currentRun.activeVariant or "Ainda nao detectado"
        local other=currentRun and currentRun.confirmed and
            (chosen=="Caverna" and "Parede falsa: INATIVA" or "Caverna: INATIVA")
            or "Variacao ainda desconhecida"
        detail.Text=string.format("Modo: %s | Mortes: %d | Baus: %d\nAtivo nesta Raid: %s\n%s\n%s\n\n%s",
            tostring(workspace:GetAttribute("GamemodeId") or "outro"),
            deathCount,captures,chosen,other,table.concat(display,"\n"),
            "Mapa: "..SAVE_FILE)
        save(false)
        task.wait(4)
    end
end)
return "B4N HolidayChest Mapper v3 ativo. Captura coordenadas em tempo real."
