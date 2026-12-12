-- B4N HUB | carregador anterior redirecionado para v1.3.6 sem remoção de folhas
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/688010157aecc24a68b4c29e3d89b7290d919684/anime-champions-x/B4N_HUB_ACX_PTBR.lua?fix=136"
local ok,src=pcall(function() return game:HttpGet(url) end)
assert(ok and type(src)=="string" and src:find("V1.3.6  |  FASTFLAGS PERMITIDAS",1,true),"[B4N HUB] Falha ao carregar correção")
local run,err=loadstring(src)
assert(type(run)=="function","[B4N HUB] Erro ao compilar: "..tostring(err))
run()
