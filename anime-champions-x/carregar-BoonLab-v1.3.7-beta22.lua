-- B4N HUB ACX v1.3.7-beta22 | INFINITY FARM - ANT INVASION
-- Pinned version. Beta19/20/21 remain available.
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/663f3870250bfeea667ad86dbfb17a41eed3e814/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta22.lua?b4n=137b22"
local function fail(stage,reason)
    local txt="[B4N beta22] "..tostring(stage).." | "..tostring(reason)
    warn(txt)
    if type(writefile)=="function" then pcall(writefile,"B4N_Boot_beta22.txt",txt) end
    error(txt,0)
end
local ok,source=pcall(function() return game:HttpGet(srcUrl) end)
if not ok or type(source)~="string" or #source<500000 then
    fail("download",ok and "arquivo incompleto" or source)
end
local markers={
    "V1.3.7-BETA22  |  ANT INVASION GEM FARM",
    "B4N INFINITY FARM beta22",
    "function state.infinityResolveGemWorld",
    "function state.infinityTeamSwitch",
    "function state.infinityPickGemTarget",
    "infinitySyncTeamOnTeleport",
    "Antecipar ataque dos campeoes",
    "B4N_InfinityFarm_Spots_beta22.json",
    "B4N_InfinityFarm_beta22.txt",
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
print("[B4N beta22] Infinity Farm / Ant Invasion carregado")
return result