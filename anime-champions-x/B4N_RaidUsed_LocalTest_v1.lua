-- B4N HUB | TESTE LOCAL RaidAllowance used=1 v1
-- Experimento temporario no cliente: nao chama remotes e nao altera o servidor.
-- Execute com o Auto Raid pausado, de preferencia no lobby.
local RS=game:GetService("ReplicatedStorage")
local env=(type(getgenv)=="function" and getgenv()) or _G
local KEY="__B4N_RAID_USED_LOCAL_TEST"
if env[KEY] then
    warn("[B4N RaidUsed] Ja existe um teste em andamento.")
    return
end
env[KEY]=true
local file="B4N_RaidUsed_LocalTest_v1.txt"
local lines={}
local function log(tag,value)
    local line=string.format("%s | %s | %s",os.date("!%Y-%m-%dT%H:%M:%SZ"),tag,tostring(value))
    table.insert(lines,line)
    print("[B4N RaidUsed] "..line)
    if type(writefile)=="function" then
        pcall(writefile,file,table.concat(lines,"\n"))
    end
end
local function readModule(parent,name)
    local obj=parent and parent:FindFirstChild(name)
    if not obj then return nil end
    local ok,result=pcall(require,obj)
    return ok and result or nil
end
local function done()
    env[KEY]=nil
end
local function run()
    if workspace:GetAttribute("GamemodeId")=="raid" then
        log("TESTE_CANCELADO","Dentro de Raid: teste local desativado para nao afetar o farm. Execute no lobby com Auto Raid pausado.")
        return
    end
    local client=RS:FindFirstChild("Client")
    local services=client and client:FindFirstChild("services")
    local cds=readModule(services,"ClientDataService")
    local fusion=readModule(RS:FindFirstChild("Packages"),"Fusion")
    if type(cds)~="table" or type(fusion)~="table" or type(fusion.peek)~="function" then
        log("RESULTADO","ClientDataService ou Fusion indisponivel")
        return
    end
    local obs=cds.Fusion and cds.Fusion.RaidAllowance
    if not obs then
        log("RESULTADO","RaidAllowance indisponivel")
        return
    end
    local ok,snapshot=pcall(fusion.peek,obs)
    if not ok or type(snapshot)~="table" then
        log("RESULTADO","observable inacessivel: "..tostring(snapshot))
        return
    end
    local initial=snapshot.used
    local period=snapshot.period
    if type(initial)~="number" then
        log("RESULTADO","Campo used nao numerico: "..tostring(initial))
        return
    end
    log("ANTES","used="..initial.." period="..tostring(period))
    if initial==1 then
        log("TESTE_CANCELADO","used ja e 1; mudanca nao revelaria nenhum efeito")
        return
    end
    local okWrite,err=pcall(function() snapshot.used=1 end)
    if not okWrite then
        log("ALTERACAO_BLOQUEADA","tabela imutavel: "..tostring(err))
        return
    end
    local readOk,after=pcall(fusion.peek,obs)
    local localUsed=readOk and type(after)=="table" and after.used or nil
    log("DEPOIS_LOCAL","used="..tostring(localUsed).." | alteracao de objeto cliente; nao prova estado do servidor")
    task.wait(2)
    local liveOk,current=pcall(fusion.peek,obs)
    if liveOk and type(current)=="table" then
        log("APOS_2_SEGUNDOS","used="..tostring(current.used).." | refIgual="..tostring(current==snapshot))
    end
    -- Restaurar APENAS a tabela original, se ainda contem o valor artificial.
    -- Nunca sobrepor uma atualizacao nova ou dados de outro objeto.
    local restored=false
    if snapshot.used==1 then
        local restoreOk=pcall(function() snapshot.used=initial end)
        restored=restoreOk
    end
    log("RESTAURACAO","valorOriginal="..tostring(initial).." restaurado="..tostring(restored))
    local finalOk,final=pcall(fusion.peek,obs)
    log("FIM","usedObservado="..tostring(finalOk and type(final)=="table" and final.used or "indisponivel")..
        " | sem transmissao intencional ao servidor")
end
local ok,err=pcall(run)
if not ok then log("ERRO",tostring(err)) end
done()
return "B4N RaidUsed LocalTest v1 finalizado; log "..file