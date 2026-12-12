-- B4N HUB | v1.3 - Natal coordenado com Raid + Potato Extremo
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/19a8ad653683f198b19978f2d0c2ce64f7ea39fa/anime-champions-x/B4N_HUB_ACX_PTBR.lua?b4n=v13"
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string", "[B4N HUB] Erro ao baixar v1.3: " .. tostring(source))
assert(source:find("V1.3  |  NATAL + POTATO EXTREMO", 1, true), "[B4N HUB] Download desatualizado (cache).")
local execute, err = loadstring(source)
assert(type(execute) == "function", "[B4N HUB] Erro de compilacao: " .. tostring(err))
execute()
