-- B4N HUB | v1.3.6 | Otimizacao sem remocao de folhas ou alteracao forcada do ceu
-- O ceu cinza depende da FastFlag permitida no cliente Roblox apos reiniciar.
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/688010157aecc24a68b4c29e3d89b7290d919684/anime-champions-x/B4N_HUB_ACX_PTBR.lua?build=136"
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string" and #source > 300000,
    "[B4N HUB] Erro ao baixar v1.3.6: " .. tostring(source))
assert(source:find("V1.3.6  |  FASTFLAGS PERMITIDAS",1,true),
    "[B4N HUB] Versao antiga retornada por cache")
local fn,err=loadstring(source)
assert(type(fn)=="function","[B4N HUB] Erro de compilacao: "..tostring(err))
fn()
