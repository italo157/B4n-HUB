-- B4N HUB ACX v1.3.7-beta15 | Auto Raid persistente + rotação diária + Spirit Drop.
-- Confere código antes de executar. Re-injeção após teleporte usa esta versão.
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/dc61b20de2da6cbed65062cfdf8ae855ea115887/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta15.lua?b4n=137b15"
local function fail(step,reason)
    local msg="[B4N beta15] "..tostring(step)..": "..tostring(reason)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta15.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function()return game:HttpGet(srcUrl)end)
if not ok or type(source)~="string" or #source<440000 then
    fail("download",ok and "codigo incompleto" or source)
end
if not source:find("V1.3.7-BETA15  |  RAID 24H + SPIRIT DROP",1,true)
    or not source:find("spiritUserClaimChestWithDrop",1,true)
    or not source:find("raidQueuePendingAt",1,true)
    or not source:find("OPPORTUNISTIC beta12 path",1,true)
    or not source:find("ABERTA_INDICIOS",1,true) then
    fail("integridade","marcadores da beta15 ausentes")
end
local fn,compileError=loadstring(source)
if type(fn)~="function" then fail("compilacao Luau",compileError) end
local runOk,result=pcall(fn)
if not runOk then fail("inicializacao",result) end
print("[B4N beta15] HUB iniciado")
return result
