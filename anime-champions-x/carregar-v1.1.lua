-- B4N HUB | carregador exclusivo v1.1 para evitar cache da v0.9
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/4786d037253371fd5e3be31768a4874eb09e708f/anime-champions-x/B4N_HUB_ACX_PTBR.lua?versao=1.1"
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string", "[B4N HUB] Falha no download da v1.1: " .. tostring(source))
assert(source:find("V1.1  |  TORRE ELEMENTAL DROP", 1, true), "[B4N HUB] Cache antigo detectado; v1.1 nao recebida.")
local run, err = loadstring(source)
assert(type(run) == "function", "[B4N HUB] Falha ao carregar: " .. tostring(err))
run()
