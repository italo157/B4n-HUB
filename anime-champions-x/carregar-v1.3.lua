-- B4N HUB | carregador v1.3 redirecionado para a compilacao atual
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/B4N_HUB_ACX_PTBR.lua?b4n=" .. tostring(os.time())
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source)=="string", "[B4N HUB] Erro ao buscar atualizacao: " .. tostring(source))
local run, err=loadstring(source)
assert(type(run)=="function", "[B4N HUB] Erro de compilacao: " .. tostring(err))
run()
