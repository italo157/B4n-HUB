-- B4N HUB | Boon Lab v1.3.7-beta2 | Experimental | Pinned build
-- Fixes the Auto Raid quick toggle, keeps both switches synchronized and improves vote reporting.
-- Stable v1.3.6 and initial Boon Lab beta are untouched.
local sourceUrl = "https://raw.githubusercontent.com/italo157/B4n-HUB/91473cd491c6527ea11e6b51d406cc3da9c2f1a3/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta2.lua?b4n=137b2"
local ok, source = pcall(function() return game:HttpGet(sourceUrl) end)
assert(ok and type(source) == "string", "B4N Boon Lab beta2: download falhou")
assert(source:find("boonLabForceUnlisted", 1, true), "B4N Boon Lab beta2: codigo experimental nao encontrado")
assert(source:find("lastRaidToggleValue", 1, true), "B4N Boon Lab beta2: correcao de Auto Raid nao encontrada")
local runner, err = loadstring(source)
assert(runner, err)
return runner()