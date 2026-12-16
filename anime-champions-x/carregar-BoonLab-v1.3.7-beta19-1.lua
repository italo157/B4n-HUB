-- B4N HUB ACX v1.3.7-beta19.1 | Boss Curse King primeiro; retry beta19 preservado.
-- Derrota: Repetir dentro da Raid. Sem tentativas: esperar recarga no local.
-- Logs de cooldown: B4N_RaidCooldown_beta19_1.txt
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/995ba4728d79255e543277bdac74210684952732/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta19-1.lua?b4n=137b191"
local function fail(step,why)
    local msg="[B4N beta19.1] "..tostring(step)..": "..tostring(why)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta19_1.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function()return game:HttpGet(srcUrl)end)
if not ok or type(source)~="string" or #source<466000 then
    fail("download",ok and "codigo incompleto" or source)
end
local markers={
    "V1.3.7-BETA19.1  |  CURSE KING FIRST",
    "raidRetryAfterDefeat = true",
    "DERROTA_DETECTADA",
    "SEM_TEMPO_DE_RECARGA_REPETIR_IMEDIATAMENTE",
    "AGUARDANDO_DENTRO_DA_RAID",
    "OPPORTUNISTIC beta12 path",
    "function state.spiritWatchStep()",
    "CURSE_BOSS_FOCUS_BETA19_1",
    "state._b4nCurseBossLastClickAt",
    "local focusInterval=(state._b4nCurseBossLock==model) and 0.8 or 1.5",
    "B4N_HolidayRaid_beta19_1.txt",
}
for _,marker in ipairs(markers) do
    if not source:find(marker,1,true) then
        fail("integridade","marcador ausente: "..marker)
    end
end
local chunk,compileError=loadstring(source)
if type(chunk)~="function" then fail("compilacao Luau",compileError) end
local ran,result=pcall(chunk)
if not ran then fail("inicializacao",result) end
print("[B4N beta19.1] HUB iniciado")
return result
