-- B4N HUB / Anime Champions X -- Inspector de interface v0.1
-- Apenas leitura. Não executa Remotes, não altera o jogo, não acessa TextBoxes/keys.
-- Execute com o Ln HUB aberto para observar mais controles.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local OUTFILE = "B4N_ACX_inspect.txt"
local MAX_GUI_ENTRIES = 220
local MAX_REMOTE_ENTRIES = 130
local terms = {
    "ln hub", "raid", "farm", "quest", "mission", "roll", "upgrade",
    "machine", "boss", "summon", "auto", "teleport", "chest", "trait",
    "pausar", "pause", "lobby", "tier", "wave", "stage", "level",
    "world", "champion", "gem", "fps", "skill", "ability", "drop",
    "reward", "equip", "evolve", "feed", "merchant", "boost",
}
local sensitive = { "password", "secret", "token", "api_key", "license", "webhook", "discord.com/api" }
local rows = {}
local emitted = {}
local function line(s)
    if not emitted[s] then
        emitted[s] = true
        rows[#rows + 1] = s
    end
end
local function clean(s)
    if type(s) ~= "string" then return "" end
    return s:gsub("[\r\n\t]", " "):gsub("%s+", " "):sub(1,100)
end
local function private(s)
    local t = string.lower(s)
    for _, w in ipairs(sensitive) do
        if string.find(t,w,1,true) then return true end
    end
    return false
end
local function matches(s)
    local t = string.lower(s)
    for _, w in ipairs(terms) do
        if string.find(t,w,1,true) then return true end
    end
    return false
end
local function relativePath(obj, root)
    local parts, current, count = {}, obj, 0
    while current and current ~= root and count < 4 do
        table.insert(parts,1,clean(current.Name))
        current = current.Parent
        count += 1
    end
    return table.concat(parts,"/")
end
local function captureGui(root, label)
    if typeof(root) ~= "Instance" then return end
    local ok, descendants = pcall(function() return root:GetDescendants() end)
    if not ok then line("GUI "..label..": nao acessivel"); return end
    line(("GUI %s: %d elementos"):format(label,#descendants))
    local found = 0
    for i, obj in ipairs(descendants) do
        if found >= MAX_GUI_ENTRIES then break end
        if obj:IsA("GuiButton") or obj:IsA("TextLabel") then
            local txt = ""
            if obj:IsA("TextButton") or obj:IsA("TextLabel") then
                local good, value = pcall(function() return obj.Text end)
                if good then txt = clean(value) end
            end
            -- TextBox e conteúdo digitado são intencionalmente ignorados.
            local path = relativePath(obj,root)
            local combined = txt.." "..path
            if matches(combined) and not private(combined) and #txt < 101 then
                line(("UI %s [%s] %s => %s"):format(label,obj.ClassName,path,txt))
                found += 1
            end
        end
        if i % 300 == 0 then task.wait() end
    end
    line(("GUI %s: %d controles relevantes"):format(label,found))
end

line("=== B4N ACX Inspector v0.1 ===")
line("Data UTC: "..os.date("!%Y-%m-%d %H:%M:%S"))
line("Observacao: nomes da interface e de Remotes nao comprovam comportamentos.")
local uniqueRoots = {}
local function root(obj, label)
    if typeof(obj) == "Instance" and not uniqueRoots[obj] then
        uniqueRoots[obj] = true
        captureGui(obj,label)
    end
end
if player then
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if pg then root(pg,"PlayerGui") end
end
if type(gethui) == "function" then
    local ok, ui = pcall(gethui)
    if ok then root(ui,"ExecutorUI") end
end
root(CoreGui,"CoreGui")

local ok, descendants = pcall(function() return ReplicatedStorage:GetDescendants() end)
if ok then
    local all, shown = 0, 0
    for i, obj in ipairs(descendants) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")
            or obj.ClassName == "UnreliableRemoteEvent" then
            all += 1
            local path = relativePath(obj,ReplicatedStorage)
            if shown < MAX_REMOTE_ENTRIES and matches(path) and not private(path) then
                line("REMOTE ["..obj.ClassName.."] "..path)
                shown += 1
            end
        end
        if i % 300 == 0 then task.wait() end
    end
    line(("ReplicatedStorage: %d Remotes totais, %d nomes relevantes"):format(all,shown))
else
    line("ReplicatedStorage: acesso falhou")
end

line("=== FIM ===")
local report = table.concat(rows,"\n")
local env = _G
if type(getgenv) == "function" then
    local okEnv, genv = pcall(getgenv)
    if okEnv and type(genv) == "table" then env = genv end
end
env.__B4N_ACX_INSPECT_REPORT = report
local saved = false
if type(writefile) == "function" then
    saved = pcall(writefile,OUTFILE,report)
end
print(("[B4N] Inspecao concluida: %d linhas. Arquivo: %s (gravado=%s)"):format(#rows,OUTFILE,tostring(saved)))
if not saved then
    print("[B4N] Relatorio disponivel em getgenv().__B4N_ACX_INSPECT_REPORT")
end
