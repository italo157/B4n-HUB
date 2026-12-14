-- B4N HUB ACX v1.3.7-beta23 | INFINITY FARM - ANT INVASION
-- Pinned version. Beta19/20/21 remain available.
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/d92e4498d28fa976c30c63dec01eb4ba05e5cc13/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta23.lua?b4n=137b23"
local function fail(stage,reason)
    local txt="[B4N beta23] "..tostring(stage).." | "..tostring(reason)
    warn(txt)
    if type(writefile)=="function" then pcall(writefile,"B4N_Boot_beta23.txt",txt) end
    error(txt,0)
end
local ok,source=pcall(function() return game:HttpGet(srcUrl) end)
if not ok or type(source)~="string" or #source<500000 then
    fail("download",ok and "arquivo incompleto" or source)
end
local markers={
    "V1.3.7-BETA23  |  NO AMBER DEPOSIT",
    "B4N INFINITY FARM beta23",
    "function state.infinityResolveGemWorld",
    "function state.infinityTeamSwitch",
    "function state.infinityPickGemTarget",
    "infinitySyncTeamOnTeleport",
    "state.infinityIsGemTargetEligible",
    "state.infinityBlockedGemName",
    "B4N  /  INFINITY FARM BETA23",
    "Antecipar ataque dos campeoes",
    "B4N_InfinityFarm_Spots_beta23.json",
    "B4N_InfinityFarm_beta23.txt",
    "state.giftRestorePending",
    "state.spiritUserClaimChestWithDrop",
    "createTab(\"Infinity\",1)",
}
for _,str in ipairs(markers) do
    if not source:find(str,1,true) then fail("integridade","marcador ausente: "..str) end
end
local execute,err=loadstring(source)
if type(execute)~="function" then fail("compilacao Luau",err) end
local ran,result=pcall(execute)
if not ran then fail("execucao",result) end
print("[B4N beta23] Infinity Farm / Ant Invasion carregado")
return result