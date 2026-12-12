-- B4N HUB | Boon Lab v1.3.7-beta3 | Instancia unica + mostrar painel existente
-- Nao reinicia o Auto Raid se a interface ja estiver aberta.
-- Mantem a v1.3.6 estavel intacta.
local sourceUrl = "https://raw.githubusercontent.com/italo157/B4n-HUB/42bd31b3347606f414d3b62395aef4b13bd88916/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta3.lua?b4n=137b3"
local ok, source = pcall(function() return game:HttpGet(sourceUrl) end)
assert(ok and type(source) == "string", "B4N beta3: download falhou")
assert(source:find("b4nFindRunningGui", 1, true), "B4N beta3: singleton nao encontrado")
assert(source:find("__ACX_SHOW_PANEL", 1, true), "B4N beta3: restauracao visual nao encontrada")
local runner, err = loadstring(source)
assert(runner, err)
return runner()