-- B4N HUB | Boon Lab v1.3.7-beta4 | Holiday Raid hidden chest test
-- Test build; leaves stable v1.3.6 untouched.
-- Close the previous B4N panel before loading a different build.
local sourceUrl = "https://raw.githubusercontent.com/italo157/B4n-HUB/bcdf446b3af7ceb7c59693faaa013f8bd0ba9edc/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta4.lua?b4n=137b4"
local ok, source = pcall(function() return game:HttpGet(sourceUrl) end)
assert(ok and type(source) == "string" and #source > 390000,
    "B4N beta4: download falhou")
assert(source:find("b4nTryHolidaySecretChest",1,true),
    "B4N beta4: rotina do bau secreto ausente")
assert(source:find("b4nFindRunningGui",1,true),
    "B4N beta4: controle de instancia ausente")
local runner, err = loadstring(source)
assert(type(runner)=="function", err)
return runner()
