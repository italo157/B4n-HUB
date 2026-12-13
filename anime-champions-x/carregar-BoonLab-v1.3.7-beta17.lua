-- B4N HUB Anime Champions X v1.3.7-beta17
-- Mantem personagem dentro da Raid enquanto aguarda chances renovarem.
-- Depois da recarga, vota Retry no mesmo resultado sem sair para o lobby.
-- Logs: B4N_RaidCooldown_beta17.txt, B4N_HolidayRaid_beta17.txt.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/1a344c88b774615dadd166ed8f32ca56d86ab25a/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta17.lua?b4n=137b17"
local function fail(stage,reason)
    local msg="[B4N beta17] "..tostring(stage)..": "..tostring(reason)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta17.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function()return game:HttpGet(url)end)
if not ok or type(source)~="string" or #source<453000 then
    fail("download",ok and "codigo incompleto" or source)
end
if not source:find("V1.3.7-BETA17  |  RAID COOLDOWN IN-PLACE",1,true)
    or not source:find("raidStayInRaidOnCooldown = true",1,true)
    or not source:find("AGUARDANDO_DENTRO_DA_RAID",1,true)
    or not source:find("CHANCES_LIBERADAS_TENTAR_REPETIR",1,true)
    or not source:find("OPPORTUNISTIC beta12 path",1,true)
    or not source:find("function state.spiritWatchStep()",1,true) then
    fail("integridade","marcadores beta17 ausentes")
end
local fn,compileError=loadstring(source)
if type(fn)~="function" then fail("compilacao Luau",compileError) end
local ran,result=pcall(fn)
if not ran then fail("inicializacao",result) end
print("[B4N beta17] HUB iniciado")
return result
