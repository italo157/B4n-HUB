-- B4N HUB - Boon/Buff Inspector v1
-- Somente leitura: procura configuracao, interfaces, estado replicado e pistas de bonus ativos.
-- Execute em uma Raid. Console: F9 / executor; log local opcional.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer=Players.LocalPlayer
local out={}
local function note(tag,msg)
    local line="[B4N-BUFF] "..tag.." = "..tostring(msg)
    table.insert(out,line)
    print(line)
    if #out%10==0 and type(writefile)=="function" then
        pcall(writefile,"B4N_BoonBuff_Inspector.txt",table.concat(out,"\n"))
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
        for i=1,math.min(#ids,3) do
            local bid=ids[i]
            local ok,def=pcall(raid.getBoon,bid)
            note("boon.definition."..tostring(bid),ok and sortedKeys(def) or "unavailable")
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
local lastPhase=""
local t0=os.clock()
note("watch","watching Raid mode, local attributes, UI and replicated fields for up to 12 minutes")
task.spawn(function()
    while os.clock()-t0 < 720 do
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
        task.wait(2)
    end
    note("watch","completed")
    if type(writefile)=="function" then pcall(writefile,"B4N_BoonBuff_Inspector.txt",table.concat(out,"\n")) end
end)
return "B4N_BoonBuff_Inspector running (read-only)"