-- B4N HUB v1.3.4 | Natal detecta presentes no mapa | Ceu cinza sem mapa cinza
local url = "https://raw.githubusercontent.com/italo157/B4n-HUB/37bfd039f5698dac8871dda9062168abc55de8f5/anime-champions-x/B4N_HUB_ACX_PTBR.lua?build=134"
local ok, body = pcall(function() return game:HttpGet(url) end)
assert(ok and type(body)=="string" and #body>300000,
    "[B4N HUB] Falha no download v1.3.4: "..tostring(body))
assert(body:find("V1.3.4  |  NATAL DETECCAO + CEU",1,true),
    "[B4N HUB] Cache desatualizado. Verifique o carregador v1.3.4.")
local run,err=loadstring(body)
assert(type(run)=="function", "[B4N HUB] Compilacao falhou: "..tostring(err))
run()
