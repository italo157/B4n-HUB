-- B4N HUB - Boon/Buff DeepTrace v3.2 | Singleton + monitor rapido
-- Somente leitura: procura configuracao, interfaces, estado replicado e pistas de bonus ativos.
-- Execute em uma Raid. Console: F9 / executor; log local opcional.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer=Players.LocalPlayer
-- Singleton v3.2: retain the existing inspector and its sampling session.
local function b4nDeepTraceExistingGui()
    local containers={LocalPlayer:FindFirstChildOfClass("PlayerGui")}
    local okCore,core=pcall(function() return game:GetService("CoreGui") end)
    if okCore then table.insert(containers,core) end
    local okHui,hui=pcall(function() if type(gethui)=="function" then return gethui() end end)
    if okHui and hui then table.insert(containers,hui) end
    for _,parent in ipairs(containers) do
        if parent then
            local ok,old=pcall(function() return parent:FindFirstChild("B4N_BoonBuff_DeepTrace_v3_2") end)
            if ok and old and old:IsA("ScreenGui") and old.Parent then return old end
        end
    end
end
local b4nExistingInspector=b4nDeepTraceExistingGui()
if b4nExistingInspector then
    local pane=b4nExistingInspector:FindFirstChild("Painel")
    if pane and pane:IsA("GuiObject") then
        pcall(function()
            b4nExistingInspector.Enabled=true
            b4nExistingInspector.DisplayOrder=100000
            pane.Visible=true
            pane.Position=UDim2.new(1,-486,0,62)
        end)
        print("[B4N DeepTrace] Painel antigo restaurado e coleta preservada.")
        return
    end
    -- An incomplete old GUI must not hide the newly loaded inspector.
    pcall(function() b4nExistingInspector:Destroy() end)
end
local b4nInspectorBootEnv=(type(getgenv)=="function" and getgenv()) or _G
local b4nInspectorNow=os.clock()
if type(b4nInspectorBootEnv.__B4N_DEEPTRACE_V32_BOOT_AT)=="number"
   and b4nInspectorNow-b4nInspectorBootEnv.__B4N_DEEPTRACE_V32_BOOT_AT<12 then
    print("[B4N DeepTrace] Inicializacao anterior em andamento.")
    return
end
b4nInspectorBootEnv.__B4N_DEEPTRACE_V32_BOOT_AT=b4nInspectorNow
local out={}
local inspectorRunning=true
local globalState=(type(getgenv)=="function" and getgenv()) or _G
globalState.__B4N_DeepTraceV32_Token=(tonumber(globalState.__B4N_DeepTraceV32_Token) or 0)+1
local currentToken=globalState.__B4N_DeepTraceV32_Token
-- Painel independente do console do Real Executor. Sem alterar jogo ou executar remotes.
local uiText, uiStatus, gui
local uiErrors={}
local function initPanel()
    local existing=game:GetService("CoreGui"):FindFirstChild("B4N_BoonBuff_DeepTrace_v3_2")
    if existing then existing:Destroy() end
    gui=Instance.new("ScreenGui")
    gui.Name="B4N_BoonBuff_DeepTrace_v3_2"
    gui.ResetOnSpawn=false
    gui.IgnoreGuiInset=true
    gui.DisplayOrder=99999
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local base=Instance.new("Frame")
    base.Name="Painel"
    base.Size=UDim2.new(0,470,0,286)
    base.Position=UDim2.new(1,-486,0,62)
    base.BackgroundColor3=Color3.fromRGB(25,21,43)
    base.BorderSizePixel=0
    base.Parent=gui
    local corner=Instance.new("UICorner",base)
    corner.CornerRadius=UDim.new(0,12)
    local border=Instance.new("UIStroke",base)
    border.Color=Color3.fromRGB(142,96,238)
    border.Thickness=2
    local title=Instance.new("TextLabel")
    title.Size=UDim2.new(1,-80,0,36)
    title.Position=UDim2.fromOffset(12,6)
    title.Text="B4N | DEEPTRACE DE BUFFS"
    title.Font=Enum.Font.GothamBold
    title.TextSize=17
    title.TextColor3=Color3.fromRGB(229,215,255)
    title.TextXAlignment=Enum.TextXAlignment.Left
    title.BackgroundTransparency=1
    title.Parent=base
    local close=Instance.new("TextButton")
    close.Size=UDim2.fromOffset(33,29)
    close.Position=UDim2.new(1,-43,0,10)
    close.Text="X"
    close.TextSize=15
    close.Font=Enum.Font.GothamBold
    close.TextColor3=Color3.new(1,1,1)
    close.BackgroundColor3=Color3.fromRGB(92,50,122)
    close.Parent=base
    Instance.new("UICorner",close).CornerRadius=UDim.new(0,7)
    close.MouseButton1Click:Connect(function() inspectorRunning=false if gui then gui:Destroy() end end)
    uiStatus=Instance.new("TextLabel")
    uiStatus.Position=UDim2.fromOffset(12,46)
    uiStatus.Size=UDim2.new(1,-24,0,25)
    uiStatus.Text="INICIANDO INSPECAO... (sem modificar o jogo)"
    uiStatus.TextSize=12
    uiStatus.Font=Enum.Font.GothamBold
    uiStatus.TextXAlignment=Enum.TextXAlignment.Left
    uiStatus.TextColor3=Color3.fromRGB(128,230,164)
    uiStatus.BackgroundTransparency=1
    uiStatus.Parent=base
    uiText=Instance.new("TextLabel")
    uiText.Name="Resultados"
    uiText.Position=UDim2.fromOffset(12,79)
    uiText.Size=UDim2.new(1,-24,1,-123)
    uiText.Text="Aguardando..."
    uiText.Font=Enum.Font.Code
    uiText.TextSize=12
    uiText.TextWrapped=true
    uiText.TextXAlignment=Enum.TextXAlignment.Left
    uiText.TextYAlignment=Enum.TextYAlignment.Top
    uiText.TextColor3=Color3.fromRGB(234,232,247)
    uiText.BackgroundColor3=Color3.fromRGB(37,32,61)
    uiText.BackgroundTransparency=.13
    uiText.Parent=base
    Instance.new("UICorner",uiText).CornerRadius=UDim.new(0,8)
    local footer=Instance.new("TextLabel")
    footer.Size=UDim2.new(1,-24,0,25)
    footer.Position=UDim2.new(0,12,1,-33)
    footer.Text="Prints do executor NAO sao necessarios | log: B4N_BoonBuff_DeepTrace_v3_2.txt"
    footer.TextColor3=Color3.fromRGB(197,190,220)
    footer.BackgroundTransparency=1
    footer.TextSize=10
    footer.TextXAlignment=Enum.TextXAlignment.Left
    footer.Parent=base
    local ok=pcall(function() gui.Parent=(type(gethui)=="function" and gethui()) or game:GetService("CoreGui") end)
    if not ok or gui.Parent==nil then
        gui.Parent=LocalPlayer:WaitForChild("PlayerGui",3)
    end
end
local hasPanel,panelErr=pcall(initPanel)
-- Release launch latch after initialization even if the GUI could not be shown.
b4nInspectorBootEnv.__B4N_DEEPTRACE_V32_BOOT_AT=nil
if not hasPanel then warn("[B4N-BUFF] Painel nao carregou: "..tostring(panelErr)) end
local function note(tag,msg)
    local line="[B4N-BUFF] "..tag.." = "..tostring(msg)
    table.insert(out,line)
    print(line)
    if uiText and uiText.Parent then
        local recent={}
        for i=math.max(1,#out-6),#out do
            local ln=out[i]:gsub("%[B4N%-BUFF%] ","")
            if #ln>190 then ln=ln:sub(1,187).."..." end
            table.insert(recent,ln)
        end
        uiText.Text=table.concat(recent,"\n\n")
        if uiStatus then uiStatus.Text="INSPETOR ATIVO | "..tostring(#out).." registros | "..tostring(tag) end
    end
    if type(writefile)=="function" then
        pcall(writefile,"B4N_BoonBuff_DeepTrace_v3_2.txt",table.concat(out,"\n"))
    end
end
local function child(p,n) return p and p:FindFirstChild(n) end
local function load(m)
    if not m then return nil end
    local ok,v=pcall(require,m)
    if ok and type(v)=="table" then return v end
    return nil
end
local function sortedKeys(t,filter)
    if type(t)~="table" then return "" end
    local keys={}
    for k in pairs(t) do
        local s=tostring(k)
        if not filter or s:lower():find(filter) then table.insert(keys,s) end
    end
    table.sort(keys)
    return table.concat(keys,", ")
end
local function filteredKeys(t)
    if type(t)~="table" then return "" end
    local keys={}
    for k in pairs(t) do
        local s=tostring(k)
        if s:lower():match("boon") or s:lower():match("buff") or s:lower():match("effect") or s:lower():match("modifier") or s:lower():match("card") or s:lower():match("raid") or s:lower():match("status") then
            table.insert(keys,s)
        end
    end
    table.sort(keys)
    return table.concat(keys,", ")
end
note("start",os.date("!%Y-%m-%dT%H:%M:%SZ"))
local config=child(RS,"Config")
local shared=child(RS,"Shared")
local clients=child(RS,"Client")
local network=child(RS,"Network")
local raid=load(child(config,"RaidRun"))
note("RaidRun module",raid and "available" or "not readable in this executor")
note("RaidRun functions/keys",filteredKeys(raid))
if raid then
    local ids
    if type(raid.getBoonIds)=="function" then
        local ok,result=pcall(raid.getBoonIds)
        if ok and type(result)=="table" then ids=result end
    end
    note("RaidRun.getBoonIds",ids and table.concat(ids,", ") or "unavailable")
    if ids and type(raid.getBoon)=="function" then
        for i=1,#ids do
            local bid=ids[i]
            local ok,def=pcall(raid.getBoon,bid)
            note("boon.definition."..tostring(bid),ok and sortedKeys(def) or "unavailable")
            if ok and type(def)=="table" then
                local props={}
                for _,key in ipairs({"id","name","line","pool","restores","addsSeconds","bossOnly"}) do
                    local val=def[key]
                    if val~=nil and type(val)~="table" then
                        table.insert(props,key..":"..tostring(val):sub(1,140))
                    end
                end
                if type(def.modifiers)=="table" then
                    local mods={}
                    for key,val in pairs(def.modifiers) do
                        table.insert(mods,tostring(key).."="..tostring(val))
                    end
                    table.sort(mods)
                    table.insert(props,"modifiers:{"..table.concat(mods,", "):sub(1,600).."}")
                end
                note("boon.details."..tostring(bid),table.concat(props," | "):sub(1,1000))
            end
        end
    end
end
if network then
    local names={}
    for _,c in ipairs(network:GetChildren()) do
        local l=c.Name:lower()
        if l:find("raid") or l:find("buff") or l:find("boon") or l:find("effect") or l:find("card") or l:find("modifier") then
            table.insert(names,c.Name.."["..c.ClassName.."]")
        end
    end
    table.sort(names)
    note("Network candidate remotes",table.concat(names,", "))
end
if shared then
    local comps=load(child(shared,"Components"))
    note("Shared.Components buff related keys",filteredKeys(comps))
    local matches={}
    for _,obj in ipairs(shared:GetDescendants()) do
        if obj:IsA("ModuleScript") then
            local l=obj.Name:lower()
            if l:find("boon") or l:find("buff") or l:find("modifier") or l:find("effect") or l:find("raid") then
                table.insert(matches,obj:GetFullName())
            end
        end
    end
    table.sort(matches)
    note("Shared candidate modules",table.concat(matches," | "))
end
if clients then
    local mods={}
    for _,obj in ipairs(clients:GetDescendants()) do
        if obj:IsA("ModuleScript") then
            local l=obj.Name:lower()
            if l:find("boon") or l:find("buff") or l:find("modifier") or l:find("effect") or l:find("raid") then
                table.insert(mods,obj:GetFullName())
            end
        end
    end
    table.sort(mods)
    note("Client candidate modules",table.concat(mods," | "))
end
local clientServices=child(clients,"services")
local uiService=child(clientServices,"ClientUIService")
local fusion=load(child(child(RS,"Packages"),"Fusion"))
local uiGlobals=load(child(uiService,"UIGlobals"))
local clientData=load(child(clientServices,"ClientDataService"))
note("Fusion / UIGlobals",(fusion and uiGlobals) and "modules readable" or "UI modules unavailable")
if clientData then
    note("ClientDataService buff-related keys",filteredKeys(clientData))
end
local function describeIntermission(dec)
    if type(dec)~="table" then return "" end
    local ids={}
    for _,card in ipairs(dec.cards or dec.options or dec.choices or {}) do
        local v=type(card)=="table" and (card.id or card.cardId or card.boonId) or card
        table.insert(ids,tostring(v))
    end
    return string.format("stage=%s cards=%s chosen=%s voted=%s fields=%s",
        tostring(dec.nextStage or dec.stage),table.concat(ids,","),tostring(dec.chosen),
        type(dec.votes)=="table" and tostring(dec.votes[tostring(LocalPlayer.UserId)]) or "?",sortedKeys(dec))
end
-- Inspecao adicional somente de leitura, sem chamar remotes ou metodos de alteracao.
local function probeModule(label, moduleObj)
    if not moduleObj then note("module."..label,"nao encontrado") return end
    local tbl=load(moduleObj)
    if type(tbl)~="table" then note("module."..label,"require indisponivel") return end
    local keyList={}
    for k,v in pairs(tbl) do
        if type(k)=="string" then
            table.insert(keyList,k.."["..type(v).."]")
        end
    end
    table.sort(keyList)
    note("module."..label,table.concat(keyList,", "):sub(1,1600))
    for k,v in pairs(tbl) do
        local kl=tostring(k):lower()
        if type(v)=="table" and (kl:find("buff") or kl:find("boon") or kl:find("modifier") or kl:find("effect") or kl:find("raid") or kl:find("state")) then
            note("nested."..label.."."..tostring(k),sortedKeys(v):sub(1,900))
        end
    end
end
local sharedCombat=child(shared,"combat")
for _,x in ipairs({
    {"RaidRunRules",child(shared,"RaidRunRules")},
    {"RunModifiers",child(shared,"RunModifiers")},
    {"ModifierDefs",child(shared,"ModifierDefs")},
    {"EffectTypes",child(shared,"EffectTypes")},
    {"ModelModifiers",child(shared,"ModelModifiers")},
    {"ResolveEffect",child(sharedCombat,"ResolveEffect")},
    {"ClientRaidRunService",child(clientServices,"ClientRaidRunService")},
    {"ClientRaidOfferService",child(clientServices,"ClientRaidOfferService")},
    {"ClientEffectsService",child(clientServices,"ClientEffectsService")},
    {"ClientRaidSelectService",child(clientServices,"ClientRaidSelectService")},
    {"ClientDataService",child(clientServices,"ClientDataService")},
}) do
    local ok,err=pcall(probeModule,x[1],x[2])
    if not ok then note("audit_error."..x[1],tostring(err)) end
end
if type(uiGlobals)=="table" then
    local uiKeys={}
    for k,v in pairs(uiGlobals) do
        local kl=tostring(k):lower()
        if kl:find("raid") or kl:find("buff") or kl:find("boon") or kl:find("card") or kl:find("modifier") then
            table.insert(uiKeys,tostring(k).."["..type(v).."]")
        end
    end
    table.sort(uiKeys)
    note("UIGlobals.fields",table.concat(uiKeys,", "):sub(1,1500))
end
-- v3.2: collect compact read-only snapshots of the live Raid state.
local snapshotKeys={"RaidIntermission","RaidCardsTaken","ChampionRunModifiers","StageModifiers","TooltipCards"}
local previousSnapshots={}
local function valueSummary(v,depth,visited)
    local k=type(v)
    if k=="string" then return string.format("%q",v:sub(1,100)) end
    if k=="number" or k=="boolean" or k=="nil" then return tostring(v) end
    if k~="table" then return "<"..k..">" end
    if visited[v] then return "<cycle>" end
    if depth>=3 then return "{...}" end
    visited[v]=true
    local keys={}
    for key in pairs(v) do
        if type(key)=="string" or type(key)=="number" then table.insert(keys,key) end
    end
    table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
    local pieces={}
    for n=1,math.min(14,#keys) do
        local key=keys[n]
        table.insert(pieces,tostring(key).."="..valueSummary(v[key],depth+1,visited))
    end
    visited[v]=nil
    return "{"..table.concat(pieces,",")..(#keys>14 and ",..." or "").."}"
end
local function inspectUiState()
    if type(uiGlobals)~="table" then return end
    for _,key in ipairs(snapshotKeys) do
        local observable=uiGlobals[key]
        if observable~=nil then
            local current=observable
            if fusion and type(fusion.peek)=="function" then
                local ok,v=pcall(fusion.peek,observable)
                if ok then current=v end
            end
            local ok,text=pcall(valueSummary,current,0,{})
            if ok and type(text)=="string" then
                text=text:sub(1,1200)
                if previousSnapshots[key]~=text then
                    previousSnapshots[key]=text
                    note("UI."..key,text)
                end
            end
        end
    end
end

local lastPhase=""
local t0=os.clock()
note("watch","observando Raid/boons a cada 0.12s, por ate 12 minutos")
task.spawn(function()
    while inspectorRunning and globalState.__B4N_DeepTraceV32_Token == currentToken and os.clock()-t0 < 720 do
        local gm=tostring(workspace:GetAttribute("GamemodeId") or "")
        local uiStr=""
        local attr=LocalPlayer:GetAttribute("RaidIntermission")
        if type(attr)=="string" and #attr>0 then
            local ok,dec=pcall(function() return game:GetService("HttpService"):JSONDecode(attr) end)
            if ok and type(dec)=="table" then
                local ids={}
                for _,card in ipairs(dec.cards or dec.options or dec.choices or {}) do
                    local v=type(card)=="table" and (card.id or card.cardId or card.boonId) or card
                    table.insert(ids,tostring(v))
                end
                uiStr=string.format("stage=%s cards=%s chosen=%s votes=%s keys=%s",tostring(dec.nextStage or dec.stage),table.concat(ids,","),tostring(dec.chosen),filteredKeys(dec.votes),filteredKeys(dec))
            else
                uiStr="RaidIntermission JSON available, parse failed"
            end
        end
        if fusion and uiGlobals and uiGlobals.RaidIntermission and type(fusion.peek)=="function" then
            local ok,dec=pcall(fusion.peek,uiGlobals.RaidIntermission)
            if ok and type(dec)=="table" then
                uiStr="UIGlobals: "..describeIntermission(dec)
            end
        end
        local state=gm.." | "..uiStr
        if state~=lastPhase then
            note("phase",state)
            lastPhase=state
            local attrs={}
            for k in pairs(LocalPlayer:GetAttributes()) do
                local s=tostring(k)
                if s:lower():find("buff") or s:lower():find("boon") or s:lower():find("raid") or s:lower():find("effect") then table.insert(attrs,s) end
            end
            table.sort(attrs)
            note("player attribute names",table.concat(attrs,", "))
        end
        inspectUiState()
        task.wait(0.12)
    end
    note("watch",inspectorRunning and "completed / replaced" or "stopped by close button")
    if type(writefile)=="function" then pcall(writefile,"B4N_BoonBuff_DeepTrace_v3_2.txt",table.concat(out,"\n")) end
end)
return "B4N_BoonBuff_Painel_v2 running (read-only)"
