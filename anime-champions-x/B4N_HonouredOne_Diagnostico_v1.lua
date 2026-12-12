-- B4N HUB | Honoured One Diagnostic v1 | SOMENTE LEITURA
-- Consulta modulos compartilhados e estado replicado; nao altera time, traits ou remotes.
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function say(k,v)
    local line = "[B4N-HON] " .. tostring(k) .. ": " .. tostring(v)
    table.insert(out,line)
    print(line)
end
local function getChild(parent, child)
    return parent and parent:FindFirstChild(child) or nil
end
local function tryRequire(mod)
    if not mod then return nil,"modulo ausente" end
    local ok,val=pcall(require,mod)
    if ok and type(val)=="table" then return val end
    local getId=getthreadidentity or getidentity or (syn and syn.get_thread_identity)
    local setId=setthreadidentity or setidentity or (syn and syn.set_thread_identity)
    if type(setId)=="function" then
        local idOk,old=pcall(function() return getId and getId() end)
        pcall(setId,2)
        local ok2,v2=pcall(require,mod)
        if idOk and type(old)=="number" then pcall(setId,old) end
        if ok2 and type(v2)=="table" then return v2 end
    end
    return nil,tostring(val)
end
local shared=getChild(RS,"Shared")
local cfg=getChild(RS,"Config")
local client=getChild(RS,"Client")
local services=getChild(client,"services")
local trait,terr=tryRequire(getChild(shared,"TraitDefs"))
local data,derr=tryRequire(getChild(services,"ClientDataService"))
local equip, eerr=tryRequire(getChild(cfg,"EquipSlotsConfig"))
local ranking,rerr=tryRequire(getChild(shared,"ChampionRanking"))
say("TraitDefs",trait and "carregado" or ("indisponivel: " .. tostring(terr)))
say("ClientDataService",data and "carregado" or ("indisponivel: " .. tostring(derr)))
say("EquipSlotsConfig",equip and "carregado" or ("indisponivel: " .. tostring(eerr)))
say("ChampionRanking",ranking and "carregado" or ("indisponivel: " .. tostring(rerr)))
local net=getChild(RS,"Network")
local equipRemote=getChild(net,"SetEquippedChampions")
say("SetEquippedChampions",equipRemote and equipRemote.ClassName or "ausente")
say("Fluxo",equipRemote and equipRemote:IsA("RemoteEvent") and "cliente envia equipe por RemoteEvent unidirecional" or "tipo precisa ser conferido")
local function reportScalars(tbl,prefix)
    if type(tbl)~="table" then return end
    local keys={}
    for k,v in pairs(tbl) do
        if type(k)=="string" and (#k < 90) and (type(v)=="string" or type(v)=="number" or type(v)=="boolean") then
            table.insert(keys,k)
        end
    end
    table.sort(keys)
    for _,k in ipairs(keys) do
        if #tostring(tbl[k])<130 then say(prefix.."."..k,tbl[k]) end
    end
end
if trait then
    say("TraitDefs.get",type(trait.get))
    local ok,def=pcall(function() return type(trait.get)=="function" and trait.get("HonouredOne") end)
    if ok and type(def)=="table" then
        say("HonouredOne.definicao","encontrada")
        reportScalars(def,"HonouredOne")
        local keys={}
        for k in pairs(def) do table.insert(keys,tostring(k)) end
        table.sort(keys)
        say("HonouredOne.campos",table.concat(keys,", "))
    else
        say("HonouredOne.definicao",ok and "nao encontrada" or "erro ao consultar")
    end
    local traitKeys={}
    for k in pairs(trait) do
        local s=tostring(k):lower()
        if s:find("team") or s:find("limit") or s:find("unique") or s:find("stack") or s:find("equip") or s:find("trait") then
            table.insert(traitKeys,tostring(k))
        end
    end
    table.sort(traitKeys)
    say("TraitDefs.metodos_relevantes",table.concat(traitKeys,", "))
end
for _,item in ipairs({{"EquipSlotsConfig",equip},{"ChampionRanking",ranking}}) do
    local ks={}
    if type(item[2])=="table" then
        for k in pairs(item[2]) do
            local s=tostring(k):lower()
            if s:find("team") or s:find("limit") or s:find("trait") or s:find("equip") or s:find("pick") or s:find("resolve") then
                table.insert(ks,tostring(k))
            end
        end
    end
    table.sort(ks)
    say(item[1]..".metodos_relevantes",table.concat(ks,", "))
end
local snap
if data and type(data.GetStore)=="function" then
    local ok,store=pcall(data.GetStore)
    if ok and store and type(store.get)=="function" then
        local ok2,s=pcall(function() return store:get() end)
        if ok2 and type(s)=="table" then snap=s end
    end
end
if snap then
    local eq=snap.EquippedChampions or {}
    local champs=snap.Champions or {}
    local equippedHon,ownedHon,total=0,0,0
    for _,ch in pairs(champs) do
        local t=type(ch)=="table" and ch.traits or nil
        if type(t)=="table" and (t[1]=="HonouredOne" or t[2]=="HonouredOne" or t["1"]=="HonouredOne" or t["2"]=="HonouredOne") then ownedHon+=1 end
    end
    for _,uid in pairs(eq) do
        total+=1
        local ch=champs[uid]
        local t=ch and ch.traits or nil
        if type(t)=="table" and (t[1]=="HonouredOne" or t[2]=="HonouredOne" or t["1"]=="HonouredOne" or t["2"]=="HonouredOne") then equippedHon+=1 end
    end
    say("Campeoes_equipados",total)
    say("HonouredOne_no_inventario",ownedHon)
    say("HonouredOne_no_time",equippedHon)
else
    say("Estado_do_time","indisponivel nesta sessao/ambiente")
end
say("Conclusao","metadados locais nao provam se o servidor limita o equipamento ou o efeito; nao houve alteracao ou tentativa de burlar restricoes")
if type(writefile)=="function" then
    local ok,err=pcall(function() writefile("B4N_HonouredOne_Diagnostico.txt",table.concat(out,"\n")) end)
    say("Relatorio",ok and "B4N_HonouredOne_Diagnostico.txt" or ("sem arquivo: "..tostring(err)))
end
return out