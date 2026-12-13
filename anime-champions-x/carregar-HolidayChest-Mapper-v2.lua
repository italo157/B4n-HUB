-- B4N HUB | Holiday Chest Position Mapper v2 | Passivo
-- Executar dentro da Raid de Natal, junto do B4N HUB.
-- Coordenadas XYZ reais salvas em B4N_HolidayChest_Map_v2.json.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/a9be6222ba1452e53a151495c86dd94690c1e71b/anime-champions-x/B4N_HolidayChest_Mapper_v2.lua?map=2"
local ok,source=pcall(function()return game:HttpGet(url)end)
assert(ok and type(source)=="string" and #source>17000,"[B4N Mapper] Falha no download")
assert(source:find("B4N_HolidayChest_Map_v2.json",1,true),"[B4N Mapper] Arquivo inesperado")
assert(source:find("workspace.DescendantAdded:Connect(watch)",1,true),"[B4N Mapper] Mapeamento de spawn ausente")
local f,err=loadstring(source)
assert(type(f)=="function",err)
return f()
