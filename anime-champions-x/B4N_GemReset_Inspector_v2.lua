-- B4N GEM RESET INSPECTOR v2
-- Read only. Observa quedas e recuperacoes em Ant Invasion -> Curse City -> Ant Invasion.
-- Nao interfere no B4N Infinity Farm beta24, equipes, teleporte ou ataques.
local env=(type(getgenv)=="function" and getgenv()) or _G
if type(env.__B4N_GemReset_Inspector_v2)=="table" then
    local old=env.__B4N_GemReset_Inspector_v2
    if type(old.stop)=="function" then pcall(old.stop) end
end
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
local LOG="B4N_GemReset_Inspector_v2.txt"
local DATA="B4N_GemReset_Inspector_v2.json"
local WINDOW=180
local OFFSET=10
local POLL=2
local inspector={running=true,start=os.time(),balance=nil,world=nil,
    antEntry=nil,visit=nil,cycles={},samples={},logs={},
    totalGained=0,totalSpent=0,balanceUnavailable=0,lastReport=0,
    service=nil,store=nil,writeAt=0}
function inspector.stop()
    inspector.running=false
end
env.__B4N_GemReset_Inspector_v2=inspector
local function log(message)
    local line=os.date("%Y-%m-%d %H:%M:%S").." | "..tostring(message)
    table.insert(inspector.logs,line)
    while #inspector.logs>400 do table.remove(inspector.logs,1) end
    warn("[B4N ResetTest] "..line)
end
local function save(now)
    if type(writefile)~="function" then return end
    if now-(inspector.writeAt or 0)<10 then return end
    inspector.writeAt=now
    pcall(writefile,LOG,table.concat(inspector.logs,"\n"))
    local payload={version=2,time=os.date("%Y-%m-%d %H:%M:%S"),
        cycles=inspector.cycles,samples=inspector.samples,
        totalGained=inspector.totalGained,totalSpent=inspector.totalSpent}
    local ok,encoded=pcall(function()return HttpService:JSONEncode(payload)end)
    if ok then pcall(writefile,DATA,encoded) end
end
local function findBalance()
    local store=inspector.store
    if not store then
        local client=ReplicatedStorage:FindFirstChild("Client")
        local services=client and client:FindFirstChild("services")
        local mod=services and services:FindFirstChild("ClientDataService")
        if mod and not inspector.service then
            local ok,service=pcall(require,mod)
            if ok then inspector.service=service end
        end
        local service=inspector.service
        if service and type(service.GetStore)=="function" then
            local ok,newStore=pcall(service.GetStore)
            if ok then inspector.store=newStore store=newStore end
        end
    end
    if not store or type(store.get)~="function" then return nil end
    local ok,data=pcall(function() return store:get() end)
    if not ok or type(data)~="table" or type(data.Items)~="table" then return nil end
    return tonumber(data.Items.gems)
end
local function currentWorld()
    local w=player and player:GetAttribute("OverworldWorldId")
    return type(w)=="string" and w or "desconhecido"
end
local function isAnt(w)
    w=tostring(w or ""):lower()
    return w=="ant" or w=="ant_invasion" or w=="ant invasion"
end
local function isCity(w)
    w=tostring(w or ""):lower()
    return w=="city" or w=="curse_city"
end
local function windowEarned(startAt,endAt)
    local sum,count=0,0
    for _,item in ipairs(inspector.samples) do
        if item.time>=startAt and item.time<=endAt and item.delta>0 and isAnt(item.world) then
            sum=sum+item.delta
            count=count+1
        end
    end
    return sum,count
end
local function estimate(startAt,endAt)
    local amount,n=windowEarned(startAt,endAt)
    local seconds=math.max(1,endAt-startAt)
    return {gems=amount,events=n,seconds=seconds,
        gemsPerMin=math.floor(amount*60/seconds+0.5),
        gemsPerHour=math.floor(amount*3600/seconds+0.5)}
end
local function beginCycle(t)
    local entry=inspector.antEntry or t
    local startAt=math.max(entry,t-WINDOW)
    local endAt=t-OFFSET
    local valid=(endAt-startAt)>=120
    local baseline=estimate(startAt,endAt)
    inspector.visit={leaveAt=t,pre=baseline,valid=valid,
        lastWorld="ant",citySeen=false,returnAt=nil,postDone=false}
    log(string.format("SAIDA_ANT pre=%d gemas / %.0fs (%d gem/min); valido=%s",
        baseline.gems,baseline.seconds,baseline.gemsPerMin,tostring(valid)))
end
local function finishCycle(t)
    local cycle=inspector.visit
    if not cycle or not cycle.returnAt or cycle.postDone then return end
    local from=cycle.returnAt+OFFSET
    local upto=cycle.returnAt+WINDOW
    local post=estimate(from,upto)
    cycle.postDone=true
    cycle.post=post
    cycle.ratio=cycle.pre.gemsPerMin>0 and post.gemsPerMin/cycle.pre.gemsPerMin or nil
    cycle.differencePct=cycle.ratio and math.floor((cycle.ratio-1)*100+0.5) or nil
    cycle.valid=cycle.valid and post.seconds>=120 and cycle.pre.events>=3 and post.events>=3
    cycle.completedAt=t
    local verdict="INCONCLUSIVO"
    if cycle.valid and cycle.ratio then
        if cycle.ratio>=1.20 then verdict="GANHO_MAIOR_APOS_VOLTA"
        elseif cycle.ratio<=0.80 then verdict="GANHO_MENOR_APOS_VOLTA"
        else verdict="SEM_MUDANCA_RELEVANTE" end
    end
    cycle.verdict=verdict
    table.insert(inspector.cycles,cycle)
    log(string.format("COMPARACAO_%d antes=%d gem/min (%d eventos); depois=%d gem/min (%d eventos); delta=%s%%; resultado=%s",
        #inspector.cycles,cycle.pre.gemsPerMin,cycle.pre.events,
        post.gemsPerMin,post.events,tostring(cycle.differencePct or "?"),verdict))
    inspector.visit=nil
end
local function transition(previous,new,t)
    log("MUDANCA_MAPA "..tostring(previous).." -> "..tostring(new))
    if isAnt(previous) and not isAnt(new) then
        -- Do not overwrite an already pending cycle on a gift or brief detour.
        if not inspector.visit then beginCycle(t) end
        inspector.antEntry=nil
    end
    local cycle=inspector.visit
    if cycle and isCity(new) then
        cycle.citySeen=true
    end
    if isAnt(new) and not isAnt(previous) then
        inspector.antEntry=t
        if cycle and cycle.citySeen and not cycle.returnAt then
            cycle.returnAt=t
            log("RETORNO_ANT: coletando 3 minutos para comparacao.")
        elseif cycle and not cycle.citySeen then
            log("CICLO_DESCARTADO: troca sem passagem confirmada por Curse City")
            inspector.visit=nil
        end
    end
    if cycle and cycle.returnAt and not isAnt(new) then
        log("CICLO_INCOMPLETO: saiu do Ant Invasion antes de medir 3min de retorno")
        inspector.visit=nil
    end
end
log("ATIVO. Coleta saldo a cada 2s, sem modificar o farm. Compare Ant -> Curse City -> Ant.")
task.spawn(function()
    while inspector.running do
        local t=os.time()
        local world=currentWorld()
        if not inspector.world then
            inspector.world=world
            if isAnt(world) then inspector.antEntry=t end
            log("MUNDO_INICIAL="..world.." | aguardar pelo menos 3min antes do proximo Spirit.")
        elseif world~=inspector.world then
            transition(inspector.world,world,t)
            inspector.world=world
        end
        local balance=findBalance()
        if balance then
            if inspector.balance~=nil then
                local delta=balance-inspector.balance
                if delta~=0 then
                    if delta>0 then inspector.totalGained=inspector.totalGained+delta
                    else inspector.totalSpent=inspector.totalSpent-delta end
                    table.insert(inspector.samples,{time=t,world=world,delta=delta})
                end
            else
                log("PRIMEIRA_LEITURA_GEMAS="..tostring(balance))
            end
            inspector.balance=balance
            inspector.balanceUnavailable=0
        else
            inspector.balanceUnavailable=inspector.balanceUnavailable+1
            if inspector.balanceUnavailable==1 or inspector.balanceUnavailable%60==0 then
                log("SEM_SALDO: aguardando ClientDataService.GetStore")
            end
        end
        if inspector.visit and inspector.visit.returnAt
            and isAnt(world) and t>=inspector.visit.returnAt+WINDOW then
            finishCycle(t)
        end
        if t-(inspector.lastReport or 0)>=60 then
            inspector.lastReport=t
            local last3=estimate(t-180,t)
            log(string.format("RESUMO mundo=%s saldo=%s ant_ultimos_3min=%d gem/min total_recebido=%d ciclos=%d",
                world,tostring(balance or "?"),last3.gemsPerMin,
                inspector.totalGained,#inspector.cycles))
        end
        -- Keep at most 2h of samples so long AFK sessions stay lightweight.
        while #inspector.samples>0 and inspector.samples[1].time<t-7200 do
            table.remove(inspector.samples,1)
        end
        save(t)
        task.wait(POLL)
    end
    log("ENCERRADO; Beta24 segue independente")
    inspector.writeAt=0
    save(os.time())
end)
return inspector