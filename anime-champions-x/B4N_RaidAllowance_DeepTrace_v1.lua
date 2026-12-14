-- B4N HUB | RaidAllowance DeepTrace v1
-- Somente leitura: nao chama FireServer, InvokeServer, nem altera a Beta 19.
-- Execute dentro da Raid. Logs: B4N_RaidAllowance_DeepTrace_v1.txt
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local player=Players.LocalPlayer
local env=(type(getgenv)=="function" and getgenv()) or _G
local KEY="__B4N_RAID_ALLOWANCE_DT_V1"
local old=env[KEY]
if type(old)=="table" and old.active and type(old.show)=="function" then
    local ok=pcall(old.show)
    if ok then print("[B4N RaidTrace] Painel existente restaurado, monitor preservado") return end
end
local state={active=true,connections={},lines={},dirty=false,started=os.clock()}
env[KEY]=state
local FILE="B4N_RaidAllowance_DeepTrace_v1.txt"
local function child(x,n) return x and x:FindFirstChild(n) end
local function module(x,n)
    local obj=child(x,n)
    if not obj or not obj:IsA("ModuleScript") then return nil end
    local ok,t=pcall(require,obj)
    return ok and type(t)=="table" and t or nil
end
local client=child(RS,"Client")
local services=child(client,"services")
local fusion=module(child(RS,"Packages"),"Fusion")
local raid=module(child(RS,"Config"),"RaidRun")
local data=module(services,"ClientDataService")
local results=module(services,"ClientMatchResultsService")
local net=child(RS,"Network")
local function peek(obs)
    if obs==nil or not fusion or type(fusion.peek)~="function" then return nil,false end
    local ok,val=pcall(fusion.peek,obs)
    return val,ok
end
local function stamp()
    local ok,v=pcall(function() return workspace:GetServerTimeNow() end)
    return ok and type(v)=="number" and v or os.time()
end
local function summary(v,depth,seen)
    local t=type(v)
    if t=="nil" then return "nil" end
    if t=="string" then return string.format("%q",v:sub(1,90)) end
    if t=="number" or t=="boolean" then return tostring(v) end
    if t~="table" then return "<"..t..">" end
    if depth>=2 then return "{...}" end
    if seen[v] then return "<cycle>" end
    seen[v]=true
    local keys={}
    for k in pairs(v) do
        if type(k)=="string" or type(k)=="number" then table.insert(keys,k) end
    end
    table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
    local out={}
    for i=1,math.min(16,#keys) do
        local k=keys[i]
        table.insert(out,tostring(k).."="..summary(v[k],depth+1,seen))
    end
    seen[v]=nil
    return "{"..table.concat(out,",")..(#keys>16 and ",..." or "").."}"
end
local function safeSummary(v)
    local ok,text=pcall(summary,v,0,{})
    return ok and tostring(text):sub(1,800) or "<erro>"
end
local gui,panel,statusLabel,logLabel
local function save(force)
    if type(writefile)~="function" or (not state.dirty and not force) then return end
    local ok=pcall(writefile,FILE,table.concat(state.lines,"\n"))
    if ok then state.dirty=false end
end
local function note(tag,value)
    if not state.active then return end
    local line=string.format("%s | server=%.3f | +%.2fs | %s | %s",
        os.date("!%Y-%m-%dT%H:%M:%SZ"),stamp(),os.clock()-state.started,tostring(tag),tostring(value))
    table.insert(state.lines,line)
    if #state.lines>650 then table.remove(state.lines,1) end
    state.dirty=true
    print("[B4N RaidTrace] "..line)
    if logLabel and logLabel.Parent then
        local recent={}
        for i=math.max(1,#state.lines-6),#state.lines do
            table.insert(recent,state.lines[i]:sub(1,220))
        end
        logLabel.Text=table.concat(recent,"\n\n")
    end
    if statusLabel and statusLabel.Parent then
        statusLabel.Text="ATIVO | "..#state.lines.." registros | "..tostring(tag)
    end
end
local function connect(signal,fn)
    if not signal then return false end
    local ok,c=pcall(function() return signal:Connect(fn) end)
    if ok then table.insert(state.connections,c) end
    return ok
end
local function stop()
    if not state.active then return end
    note("ENCERRADO","Monitor desligado")
    state.active=false
    for _,c in ipairs(state.connections) do pcall(function() c:Disconnect() end) end
    save(true)
    if gui then pcall(function() gui:Destroy() end) end
    if env[KEY]==state then env[KEY]=nil end
end
local function createPanel()
    gui=Instance.new("ScreenGui")
    gui.Name="B4N_RaidAllowance_DeepTrace_v1"
    gui.IgnoreGuiInset=true
    gui.ResetOnSpawn=false
    gui.DisplayOrder=100003
    panel=Instance.new("Frame")
    panel.Name="Painel"
    panel.Size=UDim2.fromOffset(515,340)
    panel.Position=UDim2.new(1,-530,0,72)
    panel.BackgroundColor3=Color3.fromRGB(25,22,42)
    panel.BorderSizePixel=0
    panel.Parent=gui
    Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
    local border=Instance.new("UIStroke",panel)
    border.Color=Color3.fromRGB(141,103,219)
    border.Thickness=2
    local function label(text,y,height,size)
        local v=Instance.new("TextLabel")
        v.Position=UDim2.fromOffset(12,y)
        v.Size=UDim2.new(1,-24,0,height)
        v.BackgroundTransparency=1
        v.Text=text
        v.Font=Enum.Font.Code
        v.TextSize=size
        v.TextColor3=Color3.fromRGB(234,230,246)
        v.TextWrapped=true
        v.TextXAlignment=Enum.TextXAlignment.Left
        v.TextYAlignment=Enum.TextYAlignment.Top
        v.Parent=panel
        return v
    end
    local title=label("B4N | RAID ALLOWANCE DEEPTRACE v1",12,28,17)
    title.Font=Enum.Font.GothamBold
    statusLabel=label("INICIANDO...",48,24,12)
    statusLabel.TextColor3=Color3.fromRGB(152,237,177)
    local background=Instance.new("Frame")
    background.BackgroundColor3=Color3.fromRGB(37,32,61)
    background.BorderSizePixel=0
    background.Position=UDim2.fromOffset(9,81)
    background.Size=UDim2.new(1,-18,0,186)
    background.Parent=panel
    Instance.new("UICorner",background).CornerRadius=UDim.new(0,8)
    logLabel=label("Aguardando eventos...",88,175,11)
    local function button(text,x,width,fn)
        local b=Instance.new("TextButton")
        b.Position=UDim2.fromOffset(x,278)
        b.Size=UDim2.fromOffset(width,31)
        b.BackgroundColor3=Color3.fromRGB(86,56,138)
        b.TextColor3=Color3.fromRGB(244,235,255)
        b.Font=Enum.Font.GothamBold
        b.TextSize=11
        b.Text=text
        b.Parent=panel
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
        connect(b.MouseButton1Click,fn)
    end
    button("MARCAR BOSS",12,152,function()
        note("BOSS_MARCA_MANUAL","observacao do usuario; nao confirma evento do servidor")
    end)
    button("SALVAR LOG",174,153,function() note("SALVAR","Solicitado"); save(true) end)
    button("ENCERRAR",338,165,stop)
    local foot=label("Somente leitura | Arquivo: "..FILE,316,20,10)
    foot.TextColor3=Color3.fromRGB(190,182,214)
    local ok,par=pcall(function()
        return (type(gethui)=="function" and gethui()) or game:GetService("CoreGui")
    end)
    local attached=pcall(function() gui.Parent=(ok and par) or player:WaitForChild("PlayerGui") end)
    if not attached or not gui.Parent then gui.Parent=player:WaitForChild("PlayerGui") end
    state.show=function()
        if not gui or not gui.Parent then error("painel inexistente") end
        gui.Enabled=true
        panel.Visible=true
        panel.Position=UDim2.new(1,-530,0,72)
    end
end
local okPanel,panelError=pcall(createPanel)
if not okPanel then warn("[B4N RaidTrace] Painel indisponivel: "..tostring(panelError)) end
local function store()
    if not data or type(data.GetStore)~="function" then return nil end
    local ok,s=pcall(data.GetStore)
    if not ok or s==nil then ok,s=pcall(function() return data:GetStore() end) end
    if not ok or not s then return nil end
    local ok2,snap=pcall(function() return s:get() end)
    return ok2 and type(snap)=="table" and snap or nil
end
local previousItems
local function inventoryCheck()
    local snap=store()
    local items=snap and snap.Items
    if type(items)~="table" then return end
    local current={}
    local visited=0
    for id,v in pairs(items) do
        visited=visited+1
        if visited>5000 then break end
        local amount=type(v)=="number" and v or
            (type(v)=="table" and tonumber(v.amount or v.count or v.qty or v.quantity or v.stack or v.value))
        if amount~=nil and amount~=false then current[tostring(id)]=amount end
    end
    if not previousItems then
        previousItems=current
        note("INVENTARIO_BASE","snapshot Items recebido; entradas="..visited)
        return
    end
    local delta={}
    for id,n in pairs(current) do
        if n~=(previousItems[id] or 0) then
            table.insert(delta,id..":"..tostring(previousItems[id] or 0).."->"..tostring(n))
        end
    end
    for id,n in pairs(previousItems) do
        if current[id]==nil and n~=0 then table.insert(delta,id..":"..tostring(n).."->0") end
    end
    table.sort(delta)
    if #delta>0 then
        note("INVENTARIO_DELTA",table.concat(delta,"; ",1,math.min(14,#delta))..(#delta>14 and " ..." or ""))
    end
    previousItems=current
end
local function rewards(tbl)
    if type(tbl)~="table" then return tostring(tbl) end
    local rows={}
    for k,v in pairs(tbl) do
        local id=type(v)=="table" and (v.itemId or v.id or v.name or v.resourceId or k) or k
        local qty=type(v)=="table" and (v.amount or v.count or v.qty or v.quantity or "?") or v
        table.insert(rows,tostring(id).."="..tostring(qty))
        if #rows>=16 then break end
    end
    table.sort(rows)
    return table.concat(rows,","):sub(1,800)
end
local function watch(name,fn)
    local obj=child(net,name)
    if obj and obj:IsA("RemoteEvent") and connect(obj.OnClientEvent,fn) then
        note("OBSERVANDO",name.." OnClientEvent")
    else
        note("EVENTO_AUSENTE",name)
    end
end
watch("AwardDrops",function(v) note("AWARD_DROPS",rewards(v)) end)
watch("ResourcesGet_Show",function(v,a)
    note("RESOURCES_GET",rewards(v)..(a~=nil and " / extra="..tostring(a):sub(1,80) or ""))
end)
watch("MatchResults_Snapshot",function(v)
    if type(v)~="table" then note("RESULTADO_SNAPSHOT","payload nao estruturado"); return end
    note("RESULTADO_SNAPSHOT","mode="..tostring(v.mode).." outcome="..tostring(v.outcome).." rewards="..rewards(v.rewards))
end)
-- Detecao opcional de HP zero quando o jogo etiqueta o chefe como Boss/RaidBoss.
-- Nao presume que a tag identifica o chefe FINAL; se nao houver tag, use MARCAR BOSS.
local bossHealth=setmetatable({},{__mode="k"})
local function inspectBossTag()
    if workspace:GetAttribute("GamemodeId")~="raid" then return end
    for _,tag in ipairs({"Boss","RaidBoss"}) do
        local ok,objects=pcall(function() return CollectionService:GetTagged(tag) end)
        if ok and type(objects)=="table" then
            for _,obj in ipairs(objects) do
                if obj and obj.Parent then
                    local humanoid=obj:IsA("Humanoid") and obj or obj:FindFirstChildWhichIsA("Humanoid",true)
                    if humanoid then
                        local hp=humanoid.Health
                        local prev=bossHealth[humanoid]
                        if prev~=nil and prev>0 and hp<=0 then
                            note("BOSS_TAG_HP_ZERO","tag="..tag.." name="..tostring(obj.Name).." (nao confirma chefe final)")
                        end
                        bossHealth[humanoid]=hp
                    end
                end
            end
        end
    end
end
local lastAllowance,lastLeft,lastMatch,lastResults
local function check()
    local f=data and data.Fusion
    if f then
        local allowance,available=peek(f.RaidAllowance)
        if available then
            local text=safeSummary(allowance)
            if text~=lastAllowance then
                note("ALLOWANCE_MUDOU","gm="..tostring(workspace:GetAttribute("GamemodeId")).." "..text)
                lastAllowance=text
            end
            if raid and type(raid.allowanceLeft)=="function" then
                local ok,left=pcall(raid.allowanceLeft,allowance,math.floor(stamp()))
                if ok and type(left)=="number" and left~=lastLeft then
                    note("CHANCES_RESTANTES",tostring(lastLeft).." -> "..tostring(left))
                    lastLeft=left
                end
            end
        end
    end
    if results then
        local running,ok=peek(results.MatchOngoing)
        if ok and running~=lastMatch then
            note("MATCH_ONGOING",tostring(lastMatch).." -> "..tostring(running))
            lastMatch=running
        end
        local has,ok2=peek(results.HasMatchResults)
        if ok2 and has~=lastResults then
            note("HAS_MATCH_RESULTS",tostring(lastResults).." -> "..tostring(has))
            lastResults=has
        end
    end
end
note("INICIO","Leitura passiva; MARCAR BOSS registra hora observada manualmente")
note("MODULOS","Fusion="..tostring(fusion~=nil).." RaidRun="..tostring(raid~=nil)..
    " ClientData="..tostring(data~=nil).." MatchResults="..tostring(results~=nil))
local lastInventory,lastSave,lastHeartbeat=0,0,-50
local reportedError=false
task.spawn(function()
    while state.active and env[KEY]==state do
        local ok,err=pcall(check)
        if not ok and not reportedError then
            reportedError=true
            note("ERRO_LEITURA",tostring(err))
        end
        local now=os.clock()
        if now-lastInventory>=1 then
            lastInventory=now
            pcall(inventoryCheck)
            pcall(inspectBossTag)
        end
        if now-lastHeartbeat>=45 then
            lastHeartbeat=now
            note("HEARTBEAT","gm="..tostring(workspace:GetAttribute("GamemodeId")).." chances="..tostring(lastLeft))
        end
        if now-lastSave>=3 then lastSave=now; save(false) end
        task.wait(0.2)
    end
    save(true)
end)
return "B4N RaidAllowance DeepTrace v1 rodando (somente leitura)"