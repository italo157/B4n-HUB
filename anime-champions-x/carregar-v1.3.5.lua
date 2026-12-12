-- B4N HUB | v1.3.5 | Natal em varios mundos
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/6c9c2f4c2accce9182a6cc4ba72ff728e69430b0/anime-champions-x/B4N_HUB_ACX_PTBR.lua?build=135"
local ok, src=pcall(function() return game:HttpGet(url) end)
assert(ok and type(src)=="string" and #src>300000,"[B4N HUB] Falha ao baixar v1.3.5: "..tostring(src))
assert(src:find("V1.3.5  |  NATAL ENTRE MUNDOS",1,true),"[B4N HUB] Recebido arquivo antigo do cache")
local run,err=loadstring(src)
assert(type(run)=="function","[B4N HUB] Erro de compilacao: "..tostring(err))
run()
