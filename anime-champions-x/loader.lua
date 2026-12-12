-- B4N HUB | carregador online sempre atualizado (evita cache antigo)
local sourceUrl = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/B4N_HUB_ACX_PTBR.lua"
local freshUrl = sourceUrl .. "?b4n=" .. tostring(os.time())
local ok, source = pcall(function() return game:HttpGet(freshUrl) end)
assert(ok and type(source) == "string", "[B4N HUB] Erro ao obter o codigo atualizado: " .. tostring(source))
local run, err = loadstring(source)
assert(type(run) == "function", "[B4N HUB] Erro ao compilar: " .. tostring(err))
run()
