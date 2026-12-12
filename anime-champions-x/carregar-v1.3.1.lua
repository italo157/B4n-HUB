-- B4N HUB | v1.3.1 - Presentes sao quebrados com equipe de Drop
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/eb71916f932b2af1f25b62806a5e7e1d62e343d0/anime-champions-x/B4N_HUB_ACX_PTBR.lua?b4n=v131"
local ok, source = pcall(function() return game:HttpGet(url) end)
assert(ok and type(source) == "string", "[B4N HUB] Erro ao baixar v1.3.1: " .. tostring(source))
assert(source:find("V1.3.1  |  DROP AO QUEBRAR PRESENTES", 1, true), "[B4N HUB] Versao antiga recebida do cache")
local run, err = loadstring(source)
assert(type(run) == "function", "[B4N HUB] Erro na compilacao: " .. tostring(err))
run()
