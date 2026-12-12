-- B4N HUB | v1.3.2 | Carregador dedicado - compilacao Luau corrigida
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/9a2de8d36763050ef0c4e0dd218634a149bbc134/anime-champions-x/B4N_HUB_ACX_PTBR.lua?build=132"
local ok, body = pcall(function() return game:HttpGet(url) end)
assert(ok and type(body)=="string" and #body>300000, "[B4N HUB] Falha ao baixar script v1.3.2: " .. tostring(body))
assert(body:find("V1.3.2  |  PAINEL CORRIGIDO",1,true), "[B4N HUB] Arquivo antigo em cache")
local runner, err = loadstring(body)
assert(type(runner)=="function", "[B4N HUB] Falha ao compilar v1.3.2: "..tostring(err))
local ran, runtimeError = xpcall(runner, debug.traceback)
assert(ran, "[B4N HUB] Falha na inicializacao v1.3.2: "..tostring(runtimeError))
