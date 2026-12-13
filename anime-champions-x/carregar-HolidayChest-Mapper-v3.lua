-- B4N HUB | Holiday Chest Position Mapper v3 | 1 local por Raid
-- Detecta morte dos guardas, ativacao, ChestId e XYZ.
-- A caverna e a parede falsa sao variantes mutuamente exclusivas.
-- Mapeador passivo; usa junto do B4N HUB, sem trocar equipes.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/ea7a75886a266c36271230fd4365ea33f32a56f4/anime-champions-x/B4N_HolidayChest_Mapper_v3.lua?map=3"
local ok,source=pcall(function()return game:HttpGet(url)end)
assert(ok and type(source)=="string" and #source>27000,"[B4N Mapper v3] Falha ao baixar")
assert(source:find("VARIANTE ATIVA",1,true),"[B4N Mapper v3] Logica de variantes ausente")
assert(source:find("post-guard death",1,true),"[B4N Mapper v3] Observacao apos morte ausente")
local runner,err=loadstring(source)
assert(type(runner)=="function",err)
return runner()
