-- B4N HUB: carregador legado v1.3.2 atualizado para a compilacao funcional v1.3.4
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/37bfd039f5698dac8871dda9062168abc55de8f5/anime-champions-x/B4N_HUB_ACX_PTBR.lua?fix=134"
local ok, body=pcall(function() return game:HttpGet(url) end)
assert(ok and type(body)=="string" and body:find("V1.3.4  |  NATAL DETECCAO + CEU",1,true),
    "[B4N HUB] Nao foi possivel baixar a compilacao corrigida")
local fn,err=loadstring(body)
assert(type(fn)=="function","[B4N HUB] Erro na compilacao: "..tostring(err))
fn()
