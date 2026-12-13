-- B4N HUB | BoonLab v1.3.7-beta8 | Mapped holiday secret chest (false wall).
-- Uses coordinates independently verified from B4N_HolidayChest_Map_v3.json.
-- Cave location is loaded automatically from the same JSON after user marks it.
-- Never attempts mid-raid team switching; tries only real eligible chest objects.
-- Restart the Roblox client before testing this script to avoid old worker instances.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/cfacfde82ad44bccb8c03aa22992c1951f178175/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta8.lua?b4n=137b8"
local ok,source=pcall(function()return game:HttpGet(url)end)
assert(ok and type(source)=="string" and #source>408000,"[B4N beta8] Falha ao baixar o script")
assert(source:find("b4nMappedChestAnchors",1,true),"[B4N beta8] Localizacao ausente")
assert(source:find("b4nFindMappedSecretChest",1,true),"[B4N beta8] Coleta de baus ausente")
local f,err=loadstring(source)
assert(type(f)=="function",err)
return f()
