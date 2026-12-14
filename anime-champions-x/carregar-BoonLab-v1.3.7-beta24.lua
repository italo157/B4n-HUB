-- B4N HUB ACX v1.3.7-beta24 | INFINITY FARM - ANT INVASION
-- Pinned version. Beta19/20/21/22/23 remain available.
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/bed1fa370a2ca6736c78786f0db56a4a68daa7c6/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta24.lua?b4n=137b24"
local function fail(stage,reason)
    local txt="[B4N beta24] "..tostring(stage).." | "..tostring(reason)
    warn(txt)
    if type(writefile)=="function" then pcall(writefile,"B4N_Boot_beta24.txt",txt) end
    error(txt,0)
end
local ok,source=pcall(function() return game:HttpGet(srcUrl) end)
if not ok or type(source)~="string" or #source<500000 then
    fail("download",ok and "arquivo incompleto" or source)
end
local markers={
    "V1.3.7-BETA24  |  SPIRIT CHEST HOLD",
    "B4N INFINITY FARM beta24",
    "function state.infinityResolveGemWorld",
    "function state.infinityTeamSwitch",
    "function state.infinityPickGemTarget",
    "infinitySyncTeamOnTeleport",
    "state.infinityIsGemTargetEligible",
    "state.infinityBlockedGemName",
    "B4N  /  INFINITY FARM BETA24",
    "Antecipar ataque dos campeoes",
    "B4N_InfinityFarm_Spots_beta24.json",
    "B4N_InfinityFarm_beta24.txt",
    "state.giftRestorePending",
    "state.spiritUserClaimChestWithDrop",
    "INFINITY_TRAVA_ATIVADA",
    "BAU_DETECTADO_ANTES_DROP",
    "BAU_COLETA_CONFIRMADA",
    "BAU CONFIRMADO ATRASADO; RESTAURANDO COMBATE",
    "state.infinitySpiritChestHold",
    "createTab(\"Infinity\",1)",
}
for _,str in ipairs(markers) do
    if not source:find(str,1,true) then fail("integridade","marcador ausente: "..str) end
end
local execute,err=loadstring(source)
if type(execute)~="function" then fail("compilacao Luau",err) end
local ran,result=pcall(execute)
if not ran then fail("execucao",result) end
print("[B4N beta24] Infinity Farm / baú Spirit protegido / Ant Invasion carregado")
return result