-- B4N HUB ACX v1.3.7-beta19 | Retry sem sair após vitória/derrota.
-- Derrota: Repetir dentro da Raid. Sem tentativas: esperar recarga no local.
-- Logs de cooldown: B4N_RaidCooldown_beta19.txt
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/65b94fdf11b736b129af035ca4aea59a0d0df41b/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta19.lua?b4n=137b19"
local function fail(step,why)
    local msg="[B4N beta19] "..tostring(step)..": "..tostring(why)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta19.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function()return game:HttpGet(srcUrl)end)
if not ok or type(source)~="string" or #source<463000 then
    fail("download",ok and "codigo incompleto" or source)
end
local markers={
    "V1.3.7-BETA19  |  RAID DEFEAT RETRY IN-PLACE",
    "raidRetryAfterDefeat = true",
    "DERROTA_DETECTADA",
    "SEM_TEMPO_DE_RECARGA_REPETIR_IMEDIATAMENTE",
    "AGUARDANDO_DENTRO_DA_RAID",
    "OPPORTUNISTIC beta12 path",
    "function state.spiritWatchStep()",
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
print("[B4N beta19] HUB iniciado")
return result
