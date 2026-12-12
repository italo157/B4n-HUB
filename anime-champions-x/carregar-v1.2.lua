-- B4N HUB | carregador dedicado v1.2 (icones corrigidos)
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/95279b27b7deb66057af438e444aff74e351a55d/anime-champions-x/B4N_HUB_ACX_PTBR.lua?b4n=icons-v12"
local ok, src = pcall(function() return game:HttpGet(url) end)
assert(ok and type(src) == "string", "[B4N HUB] Falha ao baixar versao 1.2: " .. tostring(src))
assert(src:find("V1.2  |  ICONES CORRIGIDOS", 1, true), "[B4N HUB] Versao antiga detectada no cache")
local run, err = loadstring(src)
assert(type(run) == "function", "[B4N HUB] Erro no carregamento: " .. tostring(err))
run()
