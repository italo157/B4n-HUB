-- B4N HUB: carregador antigo atualizado para buscar a versao atual
-- O caminho v1.1 foi mantido para evitar quebra de links anteriores.
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/B4N_HUB_ACX_PTBR.lua?b4n=" .. tostring(os.time())
local ok, src = pcall(function() return game:HttpGet(url) end)
assert(ok and type(src) == "string", "[B4N HUB] Falha ao baixar atualizacao: " .. tostring(src))
local run, err = loadstring(src)
assert(type(run) == "function", "[B4N HUB] Erro no carregamento: " .. tostring(err))
run()
