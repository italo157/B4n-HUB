-- B4N GEM RATE INSPECTOR v1
-- Read-only: no remotes, no movement, no equipped-team changes.
-- Designed to run beside the stable Infinity Farm beta24.
local env=type(getgenv)=="function" and getgenv() or _G
if type(env.__B4N_GemRate_Inspector_v1)=="table" then
    local old=env.__B4N_GemRate_Inspector_v1
    if type(old.stop)=="function" then pcall(old.stop) end
end
local R=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local localPlayer=Players.LocalPlayer
local filename="B4N_GemRate_Inspector_v1.txt"
local inspector={running=true,startedAt=os.time(),events={},lines={},lastBalance=nil,
    totalEarned=0,totalSpent=0,lastPrint=0,firstValidAt=nil,readFailures=0}
function inspector.stop()
    inspector.running=false
    warn("[B4N GemRate] Inspector encerrado. Farm principal intacto.")
end
env.__B4N_GemRate_Inspector_v1=inspector
local function record(message)
    local line=os.date("%Y-%m-%d %H:%M:%S").." | "..tostring(message)
    table.insert(inspector.lines,line)
    while #inspector.lines>450 do table.remove(inspector.lines,1) end
    warn("[B4N GemRate] "..line)
    if type(writefile)=="function" then
        pcall(writefile,filename,table.concat(inspector.lines,"\n"))
    end
end
local dataService,store=nil,nil
local function tryStore()
    if store then return store end
    local client=R:FindFirstChild("Client")
    local services=client and client:FindFirstChild("services")
    local inst=services and services:FindFirstChild("ClientDataService")
    if not inst then return nil end
    if not dataService then
        local ok,result=pcall(require,inst)
        if ok then dataService=result end
    end
    if not dataService or type(dataService.GetStore)~="function" then return nil end
    local ok,result=pcall(dataService.GetStore)
    if ok then store=result end
    return store
end
local function getBalance()
    local db=tryStore()
    if not db or type(db.get)~="function" then return nil end
    local ok,snap=pcall(function()return db:get()end)
    if not ok or type(snap)~="table" then return nil end
    local items=snap.Items
    if type(items)~="table" then return nil end
    return tonumber(items.gems)
end
local function worldId()
    local val=localPlayer and localPlayer:GetAttribute("OverworldWorldId")
    if type(val)=="string" and #val>0 then return val end
    return "desconhecido"
end
local function earnedWithin(now,seconds,onlyAnt)
    local sum=0
    for i=#inspector.events,1,-1 do
        local e=inspector.events[i]
        if now-e.t>seconds then break end
        if e.delta>0 and (not onlyAnt or e.world=="ant" or e.world=="ant_invasion") then
            sum=sum+e.delta
        end
    end
    return sum
end
local function cleanOld(now)
    while #inspector.events>0 and now-inspector.events[1].t>3800 do
        table.remove(inspector.events,1)
    end
end
local function age(now)
    return math.max(1,now-(inspector.firstValidAt or now))
end
record("INICIADO: amostragem a cada 10s; relatorio a cada 60s. Valores sao saldo recebido, NAO uma leitura de cap do servidor.")
task.spawn(function()
    local failedNoticeAt=0
    while inspector.running do
        local now=os.time()
        local balance=getBalance()
        if balance then
            if not inspector.firstValidAt then
                inspector.firstValidAt=now
                record("PRIMEIRA_LEITURA saldo="..tostring(balance).." mundo="..worldId())
            end
            inspector.readFailures=0
            if inspector.lastBalance~=nil then
                local delta=balance-inspector.lastBalance
                if delta~=0 then
                    table.insert(inspector.events,{t=now,delta=delta,world=worldId()})
                    if delta>0 then inspector.totalEarned=inspector.totalEarned+delta
                    else inspector.totalSpent=inspector.totalSpent-delta end
                end
            end
            inspector.lastBalance=balance
            cleanOld(now)
            if now-inspector.lastPrint>=60 then
                inspector.lastPrint=now
                local mins=math.floor(age(now)/60)
                local five=earnedWithin(now,300,false)
                local fifteen=earnedWithin(now,900,false)
                local sixty=earnedWithin(now,3600,false)
                local antSixty=earnedWithin(now,3600,true)
                local pace=age(now)>=300 and math.floor((five/300)*3600+0.5) or 0
                record(string.format("AMOSTRA t=%dm saldo=%d +%d -%d | 5min=%d 15min=%d 60min=%d ant60min=%d | ritmo_5min=%d_gemas_h | mundo=%s",
                    mins,balance,inspector.totalEarned,inspector.totalSpent,
                    five,fifteen,sixty,antSixty,pace,worldId()))
            end
        else
            inspector.readFailures=inspector.readFailures+1
            if now-failedNoticeAt>=120 then
                failedNoticeAt=now
                record("SEM_LEITURA: ClientDataService/GetStore indisponivel. O Infinity Farm nao foi afetado.")
            end
        end
        task.wait(10)
    end
    record("ENCERRADO")
end)
return inspector