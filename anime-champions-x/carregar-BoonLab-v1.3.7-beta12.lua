-- B4N HUB | ACX v1.3.7-beta12 | Correcao do limite de registradores Luau
-- Relatorio de erro: Real/workspace/B4N_Boot_beta12.txt
local url="https://raw.githubusercontent.com/italo157/B4n-HUB/4321d0833908e7095976b372f787df855df4acd7/anime-champions-x/B4N_HUB_ACX_BoonLab_v1.3.7-beta12.lua?b4n=137b12"
local function report(phase,message)
    local entry="[B4N beta12] "..tostring(phase)..": "..tostring(message)
    warn(entry)
    if type(writefile)=="function" then
        pcall(writefile,"B4N_Boot_beta12.txt",entry)
    end
    error(entry,0)
end
local ok,source=pcall(function()return game:HttpGet(url)end)
if not ok then report("Download",source) end
if type(source)~="string" or #source<421000 then
    report("Integridade","Fonte nao encontrada ou incompleta")
end
if not source:find("V1.3.7-BETA12  |  CAVERNA + BAUS NATAL",1,true)
    or not source:find("state._b4nHolidayChestStep=b4nHolidayChestStep",1,true) then
    report("Integridade","Arquivo inesperado")
end
local chunk,compilerError=loadstring(source)
if type(chunk)~="function" then report("Compilacao Luau",compilerError) end
local ran,result=pcall(chunk)
if not ran then report("Inicializacao",result) end
print("[B4N beta12] Script executado; painel v1.3.7-beta12")
return result
