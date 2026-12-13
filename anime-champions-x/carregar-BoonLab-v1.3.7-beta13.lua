-- B4N HUB ACX v1.3.7-beta13 | Fim dos guardioes por despawn/ECS, nao so Died.
-- Registros: B4N_HolidayRaid_beta13.txt e B4N_Boot_beta13.txt
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/e85005fcdad03382a1e173ebd115b6807d07d3f7/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta13.lua?b4n=137b13"
local function report(phase,msg)
    local line="[B4N beta13] "..tostring(phase)..": "..tostring(msg)
    warn(line)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta13.txt",line)
    end
    error(line,0)
end
local ok,source=pcall(function() return game:HttpGet(url) end)
if not ok then report("download",source) end
if type(source)~="string" or #source<423000 then report("integridade","source incompleto") end
if not source:find("V1.3.7-BETA13  |  SALAS + BAUS NATAL",1,true)
    or not source:find("b4nHolidayRememberEnemy",1,true)
    or not source:find("readyAt=now+3.6",1,true) then
    report("integridade","marcadores beta13 ausentes")
end
local fn,compileError=loadstring(source)
if type(fn)~="function" then report("compilacao",compileError) end
local ran,result=pcall(fn)
if not ran then report("inicializacao",result) end
print("[B4N beta13] script executado")
return result
