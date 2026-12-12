-- B4N HUB | BoonLab v1.3.7-beta6 | Secret chest without mid-raid team switching
-- Keep the stable v1.3.6 and previous betas unchanged.
-- Close any older B4N HUB instance before starting this test version.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/6a560e4b5b11276d5933821d8211c2cd00c6a31b/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta6.lua?b4n=137b6"
local ok,source=pcall(function() return game:HttpGet(url) end)
assert(ok and type(source)=="string" and #source>390000,"[B4N beta6] Falha no download")
assert(source:find("b4nHolidayChestStep",1,true),"[B4N beta6] Coletor intermediario ausente")
assert(source:find("Mid-raid switches are not accepted",1,true),"[B4N beta6] Protecao de troca ausente")
local runner,err=loadstring(source)
assert(type(runner)=="function",err)
return runner()
