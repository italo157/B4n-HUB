-- B4N HUB ACX v1.3.7-beta21 | Infinity Farm hotfix
-- Separate version; beta19 and beta20 remain untouched.
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/bed44d84ca624df4ee2942eb070e43ce75cfcccf/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta21.lua?b4n=137b21"
local function fail(step,reason)
    local msg="[B4N beta21] "..tostring(step)..": "..tostring(reason)
    warn(msg)
    if type(writefile)=="function" then pcall(writefile,"B4N_Boot_beta21.txt",msg) end
    error(msg,0)
end
local ok,source=pcall(function() return game:HttpGet(srcUrl) end)
if not ok or type(source)~="string" or #source<490000 then
    fail("download",ok and "codigo incompleto" or source)
end
local markers={
    "V1.3.7-BETA21  |  INFINITY FARM FIX",
    "B4N INFINITY FARM beta21",
    "state.infinityPickGemTarget",
    "state.infinityToggle",
    "state.infinityStep",
    "state.infinityTeamSwitch",
    "state.giftRestorePending",
    "B4N_InfinityTeam_beta21.txt",
    "B4N_InfinityFarm_beta21.txt",
    "createTab(\"Infinity\",1)",
    "state.spiritUserClaimChestWithDrop",
    "state.giftDoCycle",
}
for _,marker in ipairs(markers) do
    if not source:find(marker,1,true) then
        fail("integridade","marcador ausente: "..marker)
    end
end
local chunk,compileError=loadstring(source)
if type(chunk)~="function" then fail("compilacao",compileError) end
local ran,result=pcall(chunk)
if not ran then fail("inicializacao",result) end
print("[B4N beta21] Infinity Farm reparado; logs ativos")
return result