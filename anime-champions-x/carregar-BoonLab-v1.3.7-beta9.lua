-- B4N HUB | BoonLab v1.3.7-beta9 | Esperar baú secreto aparecer
-- Após o último guardião, aguarda 3.6s na sala; até 5.9s para detectar.
-- Coleta apenas baús reais na posição marcada, sem trocar equipe no meio.
-- Reinicie o Roblox antes do teste para evitar outra instância beta.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/d9b40ebe0bfccfc95d6a74005e0c6e9620944560/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta9.lua?b4n=137b9"
local ok,source=pcall(function()return game:HttpGet(url)end)
assert(ok and type(source)=="string" and #source>415000,"[B4N beta9] Falha ao baixar script")
assert(source:find("b4nHolidayPauseAfterGuards",1,true),"[B4N beta9] Pausa de baú ausente")
assert(source:find("readyAt=now+3.6",1,true),"[B4N beta9] Tempo incorreto")
local f,err=loadstring(source)
assert(type(f)=="function",err)
return f()
