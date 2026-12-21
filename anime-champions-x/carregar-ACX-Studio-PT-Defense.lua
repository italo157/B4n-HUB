-- B4N HUB / ACX Studio PT / Defesa (19-12-2026)
-- Entrada separada da beta 19 original.
local sourceUrl = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/ACX_Studio_PT_Defense.lua"
local ok, source = pcall(function() return game:HttpGet(sourceUrl .. "?b4n=studio-pt-defense-8") end)
if not ok or type(source) ~= "string" or #source < 100000 then
    warn("[B4N HUB] Falha ao baixar o ACX Studio PT: " .. tostring(source))
    return
end
local fn, err = loadstring(source)
if not fn then
    warn("[B4N HUB] Erro ao compilar o ACX Studio PT: " .. tostring(err))
    return
end
local started, reason = pcall(fn)
if not started then warn("[B4N HUB] Erro ao iniciar o ACX Studio PT: " .. tostring(reason)) end
