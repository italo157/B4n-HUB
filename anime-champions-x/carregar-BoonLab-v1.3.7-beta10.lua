-- B4N HUB | Anime Champions X | v1.3.7-beta10
-- Ambas as salas da Raid de Natal mapeadas e recarga apos teleport corrigida.
-- Parede falsa [-613.8,297,-108.4] / Caverna [-275.2,49.3,-224.2]
-- Guarda 3.6 segundos apos os guardioes morrerem, tenta abrir e retoma o combate.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/1853c55ee25413369d5b2670594342fda3300a2c/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta10.lua?b4n=137b10"
local ok,source=pcall(function()return game:HttpGet(url)end)
assert(ok and type(source)=="string" and #source>416000,"[B4N beta10] Erro ao baixar source")
assert(source:find("V1.3.7-BETA10",1,true),"[B4N beta10] Versao inesperada")
assert(source:find("b4nHolidayPauseAfterGuards",1,true),"[B4N beta10] Logica de espera ausente")
assert(source:find('["Caverna"]=Vector3.new(-275.2,49.3,-224.2)',1,true),"[B4N beta10] Coordenadas da caverna ausentes")
local chunk,err=loadstring(source)
assert(type(chunk)=="function",tostring(err))
return chunk()
