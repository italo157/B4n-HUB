-- B4N HUB | antigo carregador v1.2 atualizado para versão mais recente
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/main/anime-champions-x/B4N_HUB_ACX_PTBR.lua?b4n=" .. tostring(os.time())
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source)=="string", "[B4N HUB] Falha ao obter codigo mais recente: " .. tostring(source))
local execute, err = loadstring(source)
assert(type(execute)=="function", "[B4N HUB] Erro de compilacao: " .. tostring(err))
execute()
