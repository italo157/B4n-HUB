-- B4N HUB ACX v1.3.7-beta20 | INFINITY FARM
-- Versao separada, codigo fixado em commit; nao substitui a Beta 19.
local srcUrl="https://raw.githubusercontent.com/italo157/B4n-HUB/a8c43e5e7b057668d9fc5a93c65d3da1ce61e5d1/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta20.lua?b4n=137b20"
local function fail(step,reason)
    local message="[B4N beta20] "..tostring(step)..": "..tostring(reason)
    warn(message)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta20.txt",message)
    end
    error(message,0)
end
local ok,source=pcall(function() return game:HttpGet(srcUrl) end)
if not ok or type(source)~="string" or #source<480000 then
    fail("download",ok and "codigo incompleto" or source)
end
local markers={
    "V1.3.7-BETA20  |  INFINITY FARM",
    "B4N INFINITY FARM beta20",
    "state.infinityPickGemTarget",
    "state.infinityToggle",
    "state.infinityStep",
    "B4N_InfinityFarm_Spots_beta20.json",
    "state.infinityExportProfile",
    "B4N_InfinityFarm_beta20.txt",
    "createTab(\"Infinity\",1)",
    "B4N Raid Cooldown",
    "state.spiritUserClaimChestWithDrop",
    "state.giftDoCycle",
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
print("[B4N beta20] Infinity Farm carregado")
return result