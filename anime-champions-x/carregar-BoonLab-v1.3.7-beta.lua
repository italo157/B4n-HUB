-- B4N HUB | Boon Lab v1.3.7-beta | Experimental | Pinned build
-- Use only for testing. Stable B4N HUB v1.3.6 remains unchanged.
local sourceUrl = "https://raw.githubusercontent.com/italo157/B4n-HUB/d5113924a44ab3500ce86a99c140102201bdeab1/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta.lua?b4n=137b"
local ok, source = pcall(function() return game:HttpGet(sourceUrl) end)
assert(ok and type(source) == "string", "B4N Boon Lab: download falhou")
assert(source:find("boonLabForceUnlisted", 1, true), "B4N Boon Lab: codigo experimental nao encontrado")
local runner, err = loadstring(source)
assert(runner, err)
return runner()
