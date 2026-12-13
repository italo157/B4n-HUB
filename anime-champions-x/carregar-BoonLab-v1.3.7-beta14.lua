-- B4N HUB | ACX v1.3.7-beta14 | beta12 coleta rapida + beta13 espera na sala.
-- A beta14 preserva a coleta opportunistica de ChestId mesmo sem guard Died,
-- e tenta esperar 3.6s quando identifica o fim dos guardioes da sala.
-- Logs: B4N_HolidayRaid_beta14.txt / B4N_Boot_beta14.txt
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/ad646a1770e64a1c4181d42305cd624cdbc81faf/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta14.lua?b4n=137b14"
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
    or not source:find("readyAt=now+3.6",1,true) then fail("integridade","faltam marcadores da beta14") end
local fn,err=loadstring(source)
if type(fn)~="function" then fail("compilacao",err) end
local success,result=pcall(fn)
if not success then fail("inicializacao",result) end
print("[B4N beta14] HUB executado")
return result
