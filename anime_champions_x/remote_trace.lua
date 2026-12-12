-- B4N ACX Remote Trace v1.0
-- Observa somente nomes, horarios e frequencia de RemoteEvent/RemoteFunction.
-- Nao registra argumentos, retornos, chaves, tokens ou dados de conta.
-- Dependente de hookmetamethod/getnamecallmethod no Real Executor.
-- Monitorar altera o hook __namecall; desligar desativa a coleta, mas nao remove o hook.
local ENV = _G
if type(getgenv) == "function" then
    local ok, e = pcall(getgenv)
    if ok and type(e) == "table" then ENV = e end
end

local prior = ENV.__B4N_ACX_REMOTE_TRACE
if type(prior) == "table" and type(prior.Stop) == "function" then
    if prior.active then print("[B4N TRACE] Ja esta ativo: nada foi reiniciado."); return end
    print("[B4N TRACE] Instancia anterior desligada. Reinicie o Roblox para instalar novamente.")
    return
end

if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
    warn("[B4N TRACE] Executor sem hookmetamethod/getnamecallmethod. Nao instalado.")
    return
end

local S = {
    active = true, started = os.clock(), startUTC = os.date("!%Y-%m-%d %H:%M:%S"),
    total = 0, dropped = 0, counts = {}, queue = {},
    filename = "B4N_ACX_RemoteTrace.csv",
    maxQueue = 18000, flushEvery = 8, maxSeconds = 600,
}
ENV.__B4N_ACX_REMOTE_TRACE = S

local function safeName(obj)
    local ok, name = pcall(function() return obj:GetFullName() end)
    if not ok or type(name) ~= "string" then return "<remote desconhecido>" end
    name = name:gsub("[\r\n,]", "_")
    if #name > 180 then name = name:sub(-180) end
    return name
end

local function observe(obj, method)
    if not S.active then return end
    if method ~= "FireServer" and method ~= "InvokeServer" then return end
    if typeof(obj) ~= "Instance" then return end
    if not (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj.ClassName == "UnreliableRemoteEvent") then return end
    local name = safeName(obj)
    S.total += 1
    S.counts[name .. "|" .. method] = (S.counts[name .. "|" .. method] or 0) + 1
    if #S.queue < S.maxQueue then
        local elapsed = math.floor((os.clock() - S.started) * 1000)
        S.queue[#S.queue + 1] = tostring(elapsed) .. "," .. method .. ',"' .. name:gsub('"', '""') .. '"'
    else
        S.dropped += 1
    end
end

local existing = nil
local function wrapped(obj, ...)
    local method = getnamecallmethod()
    if S.active and (method == "FireServer" or method == "InvokeServer") then
        pcall(observe, obj, method)
    end
    return existing(obj, ...)
end
local callback = type(newcclosure) == "function" and newcclosure(wrapped) or wrapped
local okHook, previous = pcall(hookmetamethod, game, "__namecall", callback)
if not okHook or type(previous) ~= "function" then
    ENV.__B4N_ACX_REMOTE_TRACE = nil
    warn("[B4N TRACE] Hook nao instalado: " .. tostring(previous))
    return
end
existing = previous

local canAppend = type(appendfile) == "function"
local canWrite = type(writefile) == "function"
if canWrite and canAppend then
    pcall(writefile, S.filename, "# B4N ACX Remote Trace v1.0; startUTC=" .. S.startUTC .. "\nelapsed_ms,method,remote_path\n")
end
local function flush()
    if #S.queue == 0 then return end
    local rows = S.queue
    S.queue = {}
    if canAppend and canWrite then
        pcall(appendfile, S.filename, table.concat(rows, "\n") .. "\n")
    end
end
local function summary()
    local order = {}
    for name, count in pairs(S.counts) do
        order[#order + 1] = {name=name,count=count}
    end
    table.sort(order, function(a,b) return a.count>b.count end)
    print(("[B4N TRACE] total=%d; diferentes=%d; descartadas=%d; tempo=%.0fs"):format(
        S.total,#order,S.dropped,os.clock()-S.started))
    for i = 1, math.min(12,#order) do
        print(("[B4N TRACE] %5dx %s"):format(order[i].count,order[i].name))
    end
end
function S:Snapshot()
    flush()
    summary()
end
function S:Stop()
    if not self.active then return end
    self.active = false
    flush()
    summary()
    print("[B4N TRACE] Captura parada. Hook permanece instalado ate reiniciar o Roblox.")
end

task.spawn(function()
    while S.active do
        task.wait(S.flushEvery)
        flush()
        summary()
        if os.clock() - S.started >= S.maxSeconds then
            S:Stop()
        end
    end
end)

print("[B4N TRACE] Iniciado. 10 minutos; logs sem argumentos ou chaves.")
print("[B4N TRACE] Para parar: getgenv().__B4N_ACX_REMOTE_TRACE:Stop()")
if canWrite and canAppend then
    print("[B4N TRACE] Saida CSV no workspace do executor: " .. S.filename)
else
    print("[B4N TRACE] Executor sem gravacao CSV; saida no console Roblox Output.")
end
