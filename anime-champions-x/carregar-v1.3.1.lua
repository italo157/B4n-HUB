-- B4N HUB: URL v1.3.1 antiga redirecionada para release atual.
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/9a2de8d36763050ef0c4e0dd218634a149bbc134/anime-champions-x/B4N_HUB_ACX_PTBR.lua?fix=132"
local ok, body = pcall(function() return game:HttpGet(url) end)
assert(ok and type(body)=="string" and body:find("V1.3.2  |  PAINEL CORRIGIDO",1,true),
    "[B4N HUB] Falha ao baixar versão corrigida")
local runner,err = loadstring(body)
assert(type(runner)=="function","[B4N HUB] Erro na compilacao: "..tostring(err))
runner()
