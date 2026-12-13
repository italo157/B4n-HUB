-- B4N HUB ACX v1.3.7-beta16 | Spirit User observador de morte independente.
-- Time 2 derrota Boss -> Time 3 abre baú -> Time 2 volta.
-- Diagnóstico: B4N_SpiritDrop_beta16.txt
local sourceUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/d85db38905f380aee498062c46efa8f196253d8f/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta16.lua?b4n=137b16"
local function fail(stage,reason)
    local msg="[B4N beta16] "..tostring(stage)..": "..tostring(reason)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta16.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function()return game:HttpGet(sourceUrl)end)
if not ok or type(source)~="string" or #source<447000 then
    fail("Download",ok and "source incompleto" or source)
end
if not source:find("V1.3.7-BETA16  |  SPIRIT WATCH + RAID 24H",1,true)
    or not source:find("function state.spiritWatchStep()",1,true)
    or not source:find("spiritUserClaimChestWithDrop",1,true)
    or not source:find("OPEN_CHEST_SOLICITADO",1,true)
    or not source:find("OPPORTUNISTIC beta12 path",1,true)
    or not source:find("ABERTA_INDICIOS",1,true) then
    fail("Integridade","marcadores da beta16 nao encontrados")
end
local chunk,why=loadstring(source)
if type(chunk)~="function" then fail("Compilacao",why) end
local success,result=pcall(chunk)
if not success then fail("Inicializacao",result) end
print("[B4N beta16] HUB iniciado")
return result
