-- B4N HUB | BoonLab v1.3.7-beta7 | ChestId / OpenChest + raid combat watchdog
-- Run in a fresh Roblox instance to avoid reusing the previous B4N GUI.
-- Stable v1.3.6 is untouched.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/f6a9e3b1b479f948d9d02fecd460531c910597a8/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta7.lua?b4n=137b7"
local ok,source=pcall(function() return game:HttpGet(url) end)
assert(ok and type(source)=="string" and #source>400000,"[B4N beta7] Falha no download")
assert(source:find("b4nTryTaggedHolidayChest",1,true),"[B4N beta7] Rotina ChestId ausente")
assert(source:find("ATTACK STALLED mob=",1,true),"[B4N beta7] Protecao de combate ausente")
local runner,err=loadstring(source)
assert(type(runner)=="function",err)
return runner()
