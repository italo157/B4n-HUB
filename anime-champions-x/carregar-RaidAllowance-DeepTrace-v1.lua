-- B4N HUB | Carregador RaidAllowance DeepTrace v1
-- Fixa o monitor a um commit verificado; independente da Beta 19.
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/af26553402a78de425640b14825f064750f05a18/anime-champions-x/B4N_RaidAllowance_DeepTrace_v1.lua"
local ok,source=pcall(function() return game:HttpGet(url) end)
if not ok or type(source)~="string" or #source<12000 then
    error("[B4N RaidTrace] Falha no download do monitor: "..tostring(source),0)
end
for _,marker in ipairs({
    "ALLOWANCE_MUDOU","CHANCES_RESTANTES","INVENTARIO_DELTA",
    "RESULTADO_SNAPSHOT","BOSS_MARCA_MANUAL","BOSS_TAG_HP_ZERO","somente leitura"
}) do
    if not source:find(marker,1,true) then
        error("[B4N RaidTrace] Fonte incompleta; marcador ausente: "..marker,0)
    end
end
local chunk,err=loadstring(source)
if type(chunk)~="function" then error("[B4N RaidTrace] Erro de compilacao: "..tostring(err),0) end
local ran,result=pcall(chunk)
if not ran then error("[B4N RaidTrace] Erro ao iniciar: "..tostring(result),0) end
print("[B4N RaidTrace] Monitor carregado: "..tostring(result))
return result