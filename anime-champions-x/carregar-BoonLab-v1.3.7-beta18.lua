-- B4N HUB / Anime Champions X / v1.3.7-beta18
-- Revisao noturna: cooldown dentro da Raid, Retry apos recarga,
-- defesa contra contador visual congelado e resultado invisivel.
-- Log: B4N_RaidCooldown_beta18.txt
local sourceUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/c1f7acee9232c2f9930ec7c37d4891ce460fde4e/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta18.lua?b4n=137b18"
local function fail(stage,reason)
    local msg="[B4N beta18] "..tostring(stage)..": "..tostring(reason)
    warn(msg)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta18.txt",msg)
    end
    error(msg,0)
end
local ok,source=pcall(function()return game:HttpGet(sourceUrl)end)
if not ok or type(source)~="string" or #source<460000 then
    fail("download",ok and "fonte incompleta" or source)
end
local marks={
    "V1.3.7-BETA18  |  RAID NIGHT RELIABILITY",
    "raidStayInRaidOnCooldown = true",
    "AGUARDANDO_DENTRO_DA_RAID",
    "TENTANDO_REPETIR_SEM_SINAL_DE_COOLDOWN",
    "Resultado oculto: Retry enviado=",
    "if state.raidFinalChestCompleted then return false end",
    "OPPORTUNISTIC beta12 path",
    "function state.spiritWatchStep()",
}
for _,mark in ipairs(marks) do
    if not source:find(mark,1,true) then fail("integridade","marcador ausente: "..mark) end
end
local run,compileError=loadstring(source)
if type(run)~="function" then fail("compilacao Luau",compileError) end
local worked,result=pcall(run)
if not worked then fail("inicializacao",result) end
print("[B4N beta18] HUB executado")
return result
