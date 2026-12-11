--[[
  b4n hub | HARD FPS v2.0 | Roblox / Real Executor
  FastFlags permitidas + painel independente.
  Perfis selecionaveis: Low, Medium, Hard, Desligado.
  Fechar painel nao desliga os ajustes. Clique em DESATIVAR TUDO para restaurar.

  OBS: FastFlags mudam conforme o Roblox. Algumas exigem reiniciar o jogo;
  nem toda escrita confirmada produz mudanca visual ou aumento de FPS.
  Nenhum RemoteEvent, hook, loop de objetos do mapa ou modificacao de personagens.
]]

local VERSION = "2.0.0"
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
if not player then return warn("[b4n hub] LocalPlayer indisponivel") end

local ENV
if type(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then ENV = result end
end
ENV = ENV or _G

local prior = rawget(ENV, "__B4N_HUB_INSTANCE")
if type(prior) == "table" and type(prior.Show) == "function" and prior.Alive then
    if prior.Version == VERSION then
        prior:Show()
        return
    end
    -- Atualiza uma instancia anterior do proprio b4n sem afetar outros scripts.
    if type(prior.Destroy) == "function" then
        pcall(function() prior:Destroy() end)
    else
        pcall(function() prior:Hide() end)
    end
end

local C = {
    bg = Color3.fromRGB(12, 14, 22), panel = Color3.fromRGB(20, 23, 35),
    card = Color3.fromRGB(29, 33, 49), edge = Color3.fromRGB(53, 60, 81),
    primary = Color3.fromRGB(144, 106, 255), light = Color3.fromRGB(220, 210, 255),
    text = Color3.fromRGB(240, 243, 250), muted = Color3.fromRGB(159, 169, 192),
    ok = Color3.fromRGB(82, 217, 160), warn = Color3.fromRGB(255, 198, 93),
    fail = Color3.fromRGB(250, 111, 122), off = Color3.fromRGB(79, 86, 111)
}

-- Cada nivel define VALORES diferentes, nao apenas conjuntos de flags.
-- Low/Medium/Hard indicam intensidade de otimizacao, nao qualidade grafica.
local FLAG_DATA = {
    { id="quality", name="Qualidade grafica", flag="DFIntDebugFRMQualityLevelOverride", values={Low="5",Medium="3",Hard="1"}, group="Graficos", note="Pode exigir reinicio" },
    { id="texon", name="Controle de texturas", flag="DFFlagTextureQualityOverrideEnabled", values={Low="True",Medium="True",Hard="True"}, group="Graficos", note="Habilita override de texturas" },
    { id="tex", name="Resolucao de texturas", flag="DFIntTextureQualityOverride", values={Low="2",Medium="1",Hard="0"}, group="Graficos", note="Valor menor = qualidade menor" },
    { id="aa", name="Antialiasing", flag="FIntDebugForceMSAASamples", values={Low="4",Medium="2",Hard="1"}, group="Graficos", note="Menos amostras pode reduzir custo" },
    { id="grassmax", name="Distancia maxima da grama", flag="FIntFRMMaxGrassDistance", values={Low="100",Medium="25",Hard="0"}, group="Cenario", note="Reduz grama visivel" },
    { id="grassmin", name="Distancia minima da grama", flag="FIntFRMMinGrassDistance", values={Low="50",Medium="10",Hard="0"}, group="Cenario", note="Reduz grama proxima" },
    { id="grassmov", name="Animacao da grama", flag="FIntGrassMovementReducedMotionFactor", values={Low="1",Medium="0",Hard="0"}, group="Cenario", note="Ajuste visual" },
    { id="csg0", name="LOD de geometria principal", flag="DFIntCSGLevelOfDetailSwitchingDistance", values={Low="250",Medium="75",Hard="0"}, group="Cenario", note="Simplifica elementos distantes" },
    { id="csg1", name="LOD de geometria L12", flag="DFIntCSGLevelOfDetailSwitchingDistanceL12", values={Low="250",Medium="75",Hard="0"}, group="Cenario", note="Simplifica elementos distantes" },
    { id="csg2", name="LOD de geometria L23", flag="DFIntCSGLevelOfDetailSwitchingDistanceL23", values={Low="250",Medium="75",Hard="0"}, group="Cenario", note="Simplifica elementos distantes" },
    { id="csg3", name="LOD de geometria L34", flag="DFIntCSGLevelOfDetailSwitchingDistanceL34", values={Low="250",Medium="75",Hard="0"}, group="Cenario", note="Simplifica elementos distantes" },
    { id="sky", name="Ceu simplificado", flag="FFlagDebugSkyGray", values={Hard="True"}, group="Cenario", note="Somente Hard" },
    { id="voxel", name="Pausar iluminacao voxel", flag="DFFlagDebugPauseVoxelizer", values={Hard="True"}, group="Experimental", note="Manual: pode provocar artefatos de luz" },
    { id="d3d", name="Preferir DirectX 11", flag="FFlagDebugGraphicsPreferD3D11", values={Hard="True"}, group="Inicializacao", note="Manual: so costuma surtir efeito no inicio" },
}
local INDEX = {}
for _, item in ipairs(FLAG_DATA) do INDEX[item.id] = item end
local PROFILES = {
    Low = {"quality", "texon", "tex", "aa", "grassmax", "grassmin"},
    Medium = {"quality", "texon", "tex", "aa", "grassmax", "grassmin", "grassmov", "csg0", "csg1", "csg2", "csg3"},
    Hard = {"quality", "texon", "tex", "aa", "grassmax", "grassmin", "grassmov", "csg0", "csg1", "csg2", "csg3", "sky"},
}

local state = {
    Alive = true, enabled = {}, original = {}, lastWritten = {},
    results = {}, connections = {}, rows = {}, actions = {}, profileButtons = {},
    Version = VERSION, profile = "Desligado", activeLevel="Hard", fpsCap = nil, originalFpsCap = nil,
    lastMessage = "Iniciando...", gui = nil, open = true, count = 0,
}
ENV.__B4N_HUB_INSTANCE = state

local function cleanupConnection(conn)
    table.insert(state.connections, conn)
    return conn
end
local function colorText(o, text, size, clr, font)
    o.Text = text or ""
    o.TextSize = size or 14
    o.TextColor3 = clr or C.text
    o.Font = font or Enum.Font.Gotham
    o.TextWrapped = false
    o.TextXAlignment = Enum.TextXAlignment.Left
end
local function make(class, props, parent)
    local obj = Instance.new(class)
    if props then for property, value in pairs(props) do obj[property] = value end end
    if parent then obj.Parent = parent end
    return obj
end
local function round(obj, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, obj)
end
local function outline(obj, color, width)
    return make("UIStroke", { Color = color or C.edge, Thickness = width or 1, Transparency = 0.2 }, obj)
end
local function pad(obj, l, r, t, b)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0,l or 0), PaddingRight = UDim.new(0,r or 0),
        PaddingTop = UDim.new(0,t or 0), PaddingBottom = UDim.new(0,b or 0)
    }, obj)
end
local function label(parent, text, size, color, bold)
    local o = make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.new(1,0,0,size+10)
    }, parent)
    colorText(o, text, size, color, bold and Enum.Font.GothamBold or Enum.Font.Gotham)
    return o
end
local function button(parent, text, bg, height)
    local o = make("TextButton", {
        AutoButtonColor = true, BackgroundColor3 = bg or C.card,
        BorderSizePixel = 0, Text = text or "", Size = UDim2.new(1,0,0,height or 39),
        TextColor3 = C.text, TextSize = 13, Font = Enum.Font.GothamBold
    }, parent)
    round(o, 8)
    return o
end
local function hstack(parent, gap, height)
    local frame = make("Frame", { BackgroundTransparency=1, Size=UDim2.new(1,0,0,height) }, parent)
    make("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,gap), SortOrder=Enum.SortOrder.LayoutOrder }, frame)
    return frame
end
local function vstack(parent, gap)
    local layout = make("UIListLayout", { SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,gap or 8) }, parent)
    return layout
end
local function canonical(v)
    if v == nil then return nil end
    if type(v) == "boolean" then return v and "true" or "false" end
    return string.lower(tostring(v))
end
local function flagType(name)
    if type(getfflagtype) ~= "function" then return nil, "getfflagtype indisponivel" end
    local ok, value = pcall(getfflagtype, name)
    if not ok or value == nil or value == "unknown" then return nil, "flag desconhecida" end
    return value, nil
end
local function readFlag(name)
    if type(getfflag) ~= "function" then return nil end
    local ok, value = pcall(getfflag, name)
    if ok and value ~= nil then return tostring(value) end
    return nil
end
local function writeFlag(item, value)
    if type(setfflag) ~= "function" then return false, "setfflag indisponivel" end
    local kind, err = flagType(item.flag)
    if not kind then return false, err end
    if kind ~= "bool" and kind ~= "int" and kind ~= "string" then return false, "tipo nao suportado" end
    local v = tostring(value)
    if kind == "bool" and canonical(v) ~= "true" and canonical(v) ~= "false" then return false, "booleano invalido" end
    if kind == "int" and tonumber(v) == nil then return false, "numero invalido" end
    local ok, result = pcall(setfflag, item.flag, v)
    if not ok or result == false then return false, "escrita rejeitada" end
    local current = readFlag(item.flag)
    if current ~= nil and canonical(current) ~= canonical(v) then
        return false, "leitura nao confirmou"
    end
    return true, current ~= nil and "confirmada" or "enviada sem leitura"
end
local function updateMessage(msg)
    state.lastMessage = msg
    if state.message then state.message.Text = msg end
end
local function updateIndicators()
    local n = 0
    for _, f in ipairs(FLAG_DATA) do
        if state.enabled[f.id] then n = n + 1 end
        local row = state.rows[f.id]
        if row and row.Parent then
            row.toggle.Text = state.enabled[f.id] and "ON" or "OFF"
            row.toggle.BackgroundColor3 = state.enabled[f.id] and C.primary or C.off
            row.state.Text = state.results[f.id] or "Sem alteracao"
            row.state.TextColor3 = (state.results[f.id] or ""):find("erro") and C.fail or C.muted
        end
    end
    state.count = n
    if state.mainCounter then state.mainCounter.Text = string.format("%d/%d flags ativas", n, #FLAG_DATA) end
    if state.profileName then state.profileName.Text = "PERFIL: " .. state.profile end
    for name, btn in pairs(state.profileButtons) do
        btn.BackgroundColor3 = state.profile == name and C.primary or C.off
        btn.Text = state.profile == name and (name .. "  ✓") or name
    end
    if state.openButton then state.openButton.Text = "b4n\n" .. tostring(n) end
    if state.capLabel then state.capLabel.Text = "CAP: " .. (state.fpsCap and tostring(state.fpsCap) or "padrao") end
end
local function releaseTracking(id)
    state.enabled[id] = nil
    state.original[id] = nil
    state.lastWritten[id] = nil
end
local function setOne(id, enable, wantedValue)
    local item = INDEX[id]
    if not item then return false end
    if enable then
        local level = state.activeLevel
        local value = wantedValue or item.values[level] or item.values.Hard
        if value == nil then
            state.results[id] = "Sem valor para esse nivel"
            return false
        end
        local current = readFlag(item.flag)
        if current == nil then
            state.results[id] = "erro: getfflag indisponivel"
            return false
        end
        if state.enabled[id] then
            -- Nunca atropela outro script que reescreveu a mesma flag.
            if canonical(current) ~= canonical(state.lastWritten[id]) then
                releaseTracking(id)
                state.results[id] = "Alterada externamente; preservada"
                return false
            end
            if canonical(current) == canonical(value) then
                state.results[id] = "ja configurada: " .. tostring(value)
                return true
            end
        end
        local ok, msg = writeFlag(item, value)
        state.results[id] = ok and ("valor " .. tostring(value) .. " (" .. msg .. ")") or ("erro: " .. msg)
        if ok then
            if state.original[id] == nil then state.original[id] = current end
            state.lastWritten[id] = value
            state.enabled[id] = true
        end
        return ok
    end
    if not state.enabled[id] then return true end
    local original = state.original[id]
    if original == nil then
        state.results[id] = "erro: original indisponivel"
        return false
    end
    local current = readFlag(item.flag)
    if current ~= nil and canonical(current) ~= canonical(state.lastWritten[id]) then
        releaseTracking(id)
        state.results[id] = "Alterada externamente; preservada"
        return true
    end
    local ok, msg = writeFlag(item, original)
    state.results[id] = ok and "valor original restaurado" or ("erro ao restaurar: " .. msg)
    if ok then releaseTracking(id) end
    return ok
end
local function applyProfile(profile)
    local wanted = {}
    local entries = PROFILES[profile]
    if entries then
        for _, id in ipairs(entries) do wanted[id] = true end
        state.activeLevel = profile
    end
    local good, bad = 0, 0
    for _, item in ipairs(FLAG_DATA) do
        local ok
        if wanted[item.id] then
            ok = setOne(item.id, true, item.values[profile])
        else
            ok = setOne(item.id, false)
        end
        if ok then good = good + 1 else bad = bad + 1 end
    end
    state.profile = profile
    updateIndicators()
    updateMessage(string.format("Perfil %s | %d operacoes OK, %d falhas. Pode exigir reinicio.", profile, good, bad))
end
local function setCap(cap)
    if type(setfpscap) ~= "function" then
        updateMessage("setfpscap nao disponivel neste executor")
        return
    end
    if state.originalFpsCap == nil and type(getfpscap) == "function" then
        local ok, old = pcall(getfpscap)
        if ok and type(old) == "number" and old > 0 then state.originalFpsCap = old end
    end
    local ok, err = pcall(setfpscap, cap)
    if ok then
        state.fpsCap = cap
        updateMessage("Limite de FPS solicitado: " .. tostring(cap))
    else
        updateMessage("Falha ao alterar FPS cap: " .. tostring(err))
    end
    updateIndicators()
end
local function restoreCap()
    if state.originalFpsCap and type(setfpscap) == "function" then
        local current
        if type(getfpscap) == "function" then
            local ok, v = pcall(getfpscap)
            if ok then current = v end
        end
        if not current or current == state.fpsCap then pcall(setfpscap, state.originalFpsCap) end
    end
    state.fpsCap = nil
end
local function disableAll()
    applyProfile("Desligado")
    restoreCap()
    updateIndicators()
    updateMessage("b4n desativado. Flags restantes sinalizadas no painel.")
end

local parent
if type(gethui) == "function" then
    local ok, result = pcall(gethui)
    if ok and typeof(result) == "Instance" then parent = result end
end
if not parent then
    local ok = pcall(function() return CoreGui.Name end)
    parent = ok and CoreGui or player:WaitForChild("PlayerGui")
end
local gui = make("ScreenGui", {
    Name = "B4N_HUB_UI", ResetOnSpawn = false, DisplayOrder = 9000,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true
}, parent)
state.gui = gui
local root = make("Frame", {
    Name="Panel", Active=true, BorderSizePixel=0, BackgroundColor3=C.panel,
    Position=UDim2.new(0.5,-250,0.5,-205), Size=UDim2.fromOffset(500,410)
}, gui)
round(root, 14); outline(root, C.edge, 1)
local screenSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
if screenSize and screenSize.X < 650 then
    root.Size = UDim2.fromOffset(math.min(410, screenSize.X-18), math.min(440, screenSize.Y-65))
    root.Position = UDim2.new(0.5,-root.Size.X.Offset/2,0.5,-root.Size.Y.Offset/2)
end

local header = make("Frame", { Name="Barra", Size=UDim2.new(1,0,0,62), BackgroundTransparency=1, Active=true }, root)
local headTitle = label(header, "b4n hub", 22, C.light, true)
headTitle.Position=UDim2.fromOffset(18,6); headTitle.Size=UDim2.fromOffset(200,30)
local headSub = label(header, "FPS PROFILES  •  LOW / MEDIUM / HARD", 10, C.muted)
headSub.Position=UDim2.fromOffset(19,35); headSub.Size=UDim2.new(0.65,0,0,16)
local xButton = make("TextButton", { Text="×", TextSize=24, TextColor3=C.muted,
    BackgroundColor3=C.card, BorderSizePixel=0, Position=UDim2.new(1,-44,0,13), Size=UDim2.fromOffset(30,30) }, header)
round(xButton, 8)
local collapse = make("TextButton", { Text="−", TextSize=24, TextColor3=C.muted,
    BackgroundColor3=C.card, BorderSizePixel=0, Position=UDim2.new(1,-82,0,13), Size=UDim2.fromOffset(30,30) }, header)
round(collapse, 8)
make("Frame", { BackgroundColor3=C.edge, BorderSizePixel=0,
    Position=UDim2.new(0,12,0,62), Size=UDim2.new(1,-24,0,1) }, root)

local tabs = make("Frame", { BackgroundTransparency=1, Position=UDim2.new(0,12,0,72), Size=UDim2.new(1,-24,0,34) }, root)
make("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder }, tabs)
local pagesHost = make("Frame", { BackgroundTransparency=1, Position=UDim2.new(0,12,0,112), Size=UDim2.new(1,-24,1,-152) }, root)
local footer = make("Frame", { BackgroundColor3=C.bg, BorderSizePixel=0, Position=UDim2.new(0,12,1,-33), Size=UDim2.new(1,-24,0,24) }, root)
round(footer, 7)
local message = label(footer, "Carregando...", 10, C.muted)
message.Position=UDim2.new(0,8,0,2); message.Size=UDim2.new(1,-16,1,-4)
message.TextTruncate=Enum.TextTruncate.AtEnd
state.message=message

local pages, tabButtons = {}, {}
local function page(name)
    local container = make("ScrollingFrame", { Name=name, BackgroundTransparency=1,
        BorderSizePixel=0, Visible=false, Size=UDim2.fromScale(1,1),
        AutomaticCanvasSize=Enum.AutomaticSize.Y, CanvasSize=UDim2.new(0,0,0,0),
        ScrollBarThickness=3, ScrollBarImageColor3=C.primary, ScrollingDirection=Enum.ScrollingDirection.Y
    }, pagesHost)
    pad(container, 0, 5, 0, 8); vstack(container, 8)
    pages[name]=container
    local b=button(tabs, name, C.card, 32)
    b.Size=UDim2.new(0.25,-4,0,32); tabButtons[name]=b
    cleanupConnection(b.MouseButton1Click:Connect(function()
        for n, p in pairs(pages) do p.Visible=(name==n) end
        for n, t in pairs(tabButtons) do t.BackgroundColor3=(name==n) and C.primary or C.card end
    end))
    return container
end
local home=page("Inicio")
local visual=page("FastFlags")
local fpsPage=page("FPS")
local infoPage=page("Info")
local function card(parent, height)
    local c=make("Frame", { BackgroundColor3=C.card, Size=UDim2.new(1,0,0,height), BorderSizePixel=0 }, parent)
    round(c, 10); return c
end
local summary=card(home, 72)
local mainStat=label(summary, "PERFIL: Desligado", 15, C.light, true)
mainStat.Position=UDim2.fromOffset(12,10); mainStat.Size=UDim2.new(1,-24,0,22)
local mainCount=label(summary, "0 flags ativas", 12, C.muted)
mainCount.Position=UDim2.fromOffset(12,37); mainCount.Size=UDim2.new(1,-24,0,20)
state.profileName=mainStat; state.mainCounter=mainCount
local profileTitle=label(home, "NIVEIS DE OTIMIZACAO (LOW / MEDIUM / HARD)", 11, C.muted, true)
local function addProfile(name, description, color)
    local frame=card(home, 56)
    local btn=button(frame, name, color, 34)
    btn.Size=UDim2.fromOffset(112,33); btn.Position=UDim2.new(1,-121,0,11)
    local caption=label(frame, name, 14, C.text, true)
    caption.Position=UDim2.fromOffset(12,6); caption.Size=UDim2.new(1,-142,0,22)
    local desc=label(frame, description, 10, C.muted)
    desc.Position=UDim2.fromOffset(12,30); desc.Size=UDim2.new(1,-142,0,17)
    state.profileButtons[name] = btn
    cleanupConnection(btn.MouseButton1Click:Connect(function() applyProfile(name) end))
end
addProfile("Low", "Leve: graficos 5, texturas 2", C.off)
addProfile("Medium", "Medio: graficos 3, texturas 1, LOD", C.off)
addProfile("Hard", "Maximo: graficos 1, texturas 0, grama 0", C.primary)
local offBtn=button(home, "DESATIVAR TUDO / RESTAURAR", C.fail, 37)
cleanupConnection(offBtn.MouseButton1Click:Connect(disableAll))

local tag=label(visual, "CONTROLE INDIVIDUAL DAS FLAGS", 11, C.muted, true)
local section
for _, item in ipairs(FLAG_DATA) do
    if section~=item.group then
        section=item.group
        label(visual, string.upper(section), 11, C.light, true)
    end
    local row=card(visual, 60)
    local title=label(row, item.name, 12, C.text, true)
    title.Position=UDim2.fromOffset(10,6); title.Size=UDim2.new(1,-96,0,20)
    local status=label(row, "Sem alteracao", 10, C.muted)
    status.Position=UDim2.fromOffset(10,27); status.Size=UDim2.new(1,-94,0,16)
    local toggle=button(row, "OFF", C.off, 30)
    toggle.Size=UDim2.fromOffset(62,30); toggle.Position=UDim2.new(1,-72,0,15)
    state.rows[item.id]={toggle=toggle,state=status}
    local id=item.id
    cleanupConnection(toggle.MouseButton1Click:Connect(function()
        setOne(id, not state.enabled[id], item.values[state.activeLevel] or item.values.Hard)
        state.profile="Personalizado"
        updateIndicators()
        updateMessage(item.name .. ": " .. (state.results[id] or "sem resultado"))
    end))
end

local capCard=card(fpsPage, 66)
local capTitle=label(capCard, "FPS UNLOCKER", 16, C.light, true)
capTitle.Position=UDim2.fromOffset(12,8); capTitle.Size=UDim2.new(0.65,0,0,26)
local capValue=label(capCard, "CAP: padrao", 12, C.muted)
capValue.Position=UDim2.fromOffset(12,33); capValue.Size=UDim2.new(0.65,0,0,20)
state.capLabel=capValue
label(fpsPage, "ESCOLHA O LIMITE", 11, C.muted, true)
local capRow=hstack(fpsPage, 6, 42)
for _, cap in ipairs({60,100,144,240}) do
    local val=cap
    local b=button(capRow, tostring(cap), cap==240 and C.primary or C.card, 40)
    b.Size=UDim2.new(0.25,-5,0,40)
    cleanupConnection(b.MouseButton1Click:Connect(function() setCap(val) end))
end
local fpsBox=card(fpsPage, 72)
local currentFps=label(fpsBox, "-- FPS", 25, C.ok, true)
currentFps.Position=UDim2.fromOffset(12,10); currentFps.Size=UDim2.new(0.7,0,0,33)
local fpsInfo=label(fpsBox, "Monitor local, sem alterar objetos do jogo", 10, C.muted)
fpsInfo.Position=UDim2.fromOffset(12,44); fpsInfo.Size=UDim2.new(1,-18,0,18)
local restoreBtn=button(fpsPage, "RESTAURAR FPS CAP ORIGINAL", C.off, 38)
cleanupConnection(restoreBtn.MouseButton1Click:Connect(function()
    restoreCap(); updateIndicators(); updateMessage("FPS cap original solicitado, quando disponivel")
end))
local help1=card(fpsPage, 86)
local msg1=label(help1, "240 e apenas o limite. Em GPUs fracas, um cap menor pode produzir FPS mais estavel e temperaturas melhores.", 12, C.muted)
msg1.TextWrapped=true; msg1.Size=UDim2.new(1,-18,1,-12); msg1.Position=UDim2.fromOffset(9,7)

local device=card(infoPage, 110)
local info=label(device, "b4n hub  |  v"..VERSION.."\n\nCompatibilidade: Real Executor\nExecucao repetida: apenas reabre o painel\nNao usa hooks globais nem modifica outros scripts.", 11, C.text)
info.TextWrapped=true; info.Size=UDim2.new(1,-20,1,-16); info.Position=UDim2.fromOffset(10,6)
local extra=card(infoPage, 138)
local extraLabel=label(extra,
    "AVISOS\n\n"..
    "• Algumas flags so funcionam antes de iniciar o jogo.\n"..
    "• Outro script pode escrever na mesma flag.\n"..
    "• Desativar restaura apenas valores capturados.\n"..
    "• Low, Medium e Hard mudam valores das flags.\n" ..
    "• Fechar o painel nao desativa as flags.", 11, C.muted)
extraLabel.TextWrapped=true; extraLabel.Size=UDim2.new(1,-20,1,-12); extraLabel.Position=UDim2.fromOffset(10,6)
local destroyBtn=button(infoPage, "ENCERRAR HUB + RESTAURAR", C.fail, 40)

local launcher=make("TextButton", {
    Name="ReabrirB4N", Text="b4n", TextSize=16, Font=Enum.Font.GothamBold,
    TextColor3=C.text, BackgroundColor3=C.primary, BorderSizePixel=0,
    Size=UDim2.fromOffset(56,56), Position=UDim2.new(0,18,0.58,0),
    Visible=false, Active=true, ZIndex=25
}, gui)
round(launcher, 28); outline(launcher, C.light, 1)
state.openButton=launcher

function state:Show()
    if not self.Alive then return end
    self.open = true
    root.Visible = true
    launcher.Visible = false
end
function state:Hide()
    if not self.Alive then return end
    self.open = false
    root.Visible = false
    launcher.Visible = true
end
function state:Destroy()
    if not self.Alive then return end
    disableAll()
    self.Alive = false
    for _, conn in ipairs(self.connections) do pcall(function() conn:Disconnect() end) end
    if self.gui then self.gui:Destroy() end
    if rawget(ENV,"__B4N_HUB_INSTANCE")==self then ENV.__B4N_HUB_INSTANCE=nil end
end
cleanupConnection(xButton.MouseButton1Click:Connect(function() state:Hide() end))
cleanupConnection(collapse.MouseButton1Click:Connect(function() state:Hide() end))
cleanupConnection(launcher.MouseButton1Click:Connect(function() state:Show() end))
cleanupConnection(destroyBtn.MouseButton1Click:Connect(function() state:Destroy() end))
cleanupConnection(UIS.InputBegan:Connect(function(input, blocked)
    if not blocked and input.KeyCode == Enum.KeyCode.RightShift then
        if state.open then state:Hide() else state:Show() end
    end
end))

local dragging, dragAt, oldPosition = false, nil, nil
cleanupConnection(header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragAt=input.Position; oldPosition=root.Position
        local ended; ended=input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then
                dragging=false
                if ended then ended:Disconnect() end
            end
        end)
        cleanupConnection(ended)
    end
end))
cleanupConnection(UIS.InputChanged:Connect(function(input)
    if dragging and dragAt and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local d=input.Position-dragAt
        root.Position=UDim2.new(oldPosition.X.Scale,oldPosition.X.Offset+d.X,oldPosition.Y.Scale,oldPosition.Y.Offset+d.Y)
    end
end))

local tickCount, lastTime, avgFPS=0, os.clock(), 0
cleanupConnection(RunService.RenderStepped:Connect(function()
    tickCount=tickCount+1
    local now=os.clock()
    if now-lastTime >= 0.75 then
        avgFPS=math.floor(tickCount/(now-lastTime)+0.5)
        currentFps.Text=tostring(avgFPS).." FPS"
        currentFps.TextColor3=(avgFPS >= 55 and C.ok or (avgFPS >= 30 and C.warn or C.fail))
        tickCount=0; lastTime=now
    end
end))

pages.Inicio.Visible=true
for n, tab in pairs(tabButtons) do tab.BackgroundColor3=(n=="Inicio") and C.primary or C.card end
updateIndicators()
-- Perfil Hard ao iniciar; ajuste experimental de voxel e renderizador ficam manuais.
applyProfile("Hard")
setCap(240)
updateMessage("HARD aplicado | troque para Low ou Medium na aba Inicio")
print("[b4n hub] v" .. VERSION .. " carregado. Perfil Hard solicitado; verifique contagem de flags.")
