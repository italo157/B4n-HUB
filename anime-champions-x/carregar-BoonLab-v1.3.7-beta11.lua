-- B4N HUB | ACX v1.3.7-beta11 | Entrada condicional na caverna.
-- Sinal positivo: mob ECS hostil targetable sem selo dentro do esconderijo,
-- ou baú local com ProximityPrompt habilitado; caverna fechada nunca forcada.
-- Usa marcacoes reais e aguarda 3.6s apos ultimo guardiao.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/3ac9141b76fd49f229ccc3a76db38fa522e48384/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta11.lua?b4n=137b11"
local ok,source=pcall(function() return game:HttpGet(url) end)
assert(ok and type(source)=="string" and #source>420000,"[B4N beta11] Download incompleto")
assert(source:find("V1.3.7-BETA11  |  CAVERNA + BAUS NATAL",1,true),"[B4N beta11] Versao inesperada")
assert(source:find("b4nCaveRouteStep",1,true),"[B4N beta11] Rota da caverna ausente")
assert(source:find("b4nHolidayPauseAfterGuards",1,true),"[B4N beta11] Aguardo dos baus ausente")
local fn,err=loadstring(source)
assert(type(fn)=="function",tostring(err))
return fn()
