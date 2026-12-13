-- B4N HUB | ACX v1.3.7-beta14 | beta12 coleta rapida + beta13 espera na sala.
-- A beta14 preserva a coleta opportunistica de ChestId mesmo sem guard Died,
-- e tenta esperar 3.6s quando identifica o fim dos guardioes da sala.
-- Logs: B4N_HolidayRaid_beta14.txt / B4N_Boot_beta14.txt
-- Cave diagnostics: ABERTA_INDICIOS, FECHADA_OU_INDETERMINADA, ENTRADA_OBSERVADA.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/21dad6c2769bf716bc46bbde1a4e837b94193848/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta14.lua?b4n=137b14"
local function fail(phase,why)
    local msg="[B4N beta14] "..tostring(phase)..": "..tostring(why)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta14.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function() return game:HttpGet(url) end)
if not ok or type(source)~="string" or #source<424000 then fail("download",source) end
if not source:find("V1.3.7-BETA14  |  COLETA + ESPERA NATAL",1,true)
    or not source:find("OPPORTUNISTIC beta12 path",1,true)
    or not source:find("readyAt=now+3.6",1,true)
    or not source:find("CAVERNA ABERTA_INDICIOS",1,true) then fail("integridade","faltam marcadores da beta14") end
local fn,err=loadstring(source)
if type(fn)~="function" then fail("compilacao",err) end
local success,result=pcall(fn)
if not success then fail("inicializacao",result) end
print("[B4N beta14] HUB executado")
return result
