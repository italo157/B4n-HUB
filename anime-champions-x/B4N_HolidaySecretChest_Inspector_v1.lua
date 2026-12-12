-- B4N HUB | Holiday Raid Hidden Chest Inspector v1.0
-- Read only. No FireServer, InvokeServer or interaction with chests.
local Players=game:GetService("Players")
local CollectionService=game:GetService("CollectionService")
local RS=game:GetService("ReplicatedStorage")
local LocalPlayer=Players.LocalPlayer
local PlayerGui=LocalPlayer:WaitForChild("PlayerGui")
local NAME="B4N_HolidaySecretChest_Inspector_v1"
local global=(type(getgenv)=="function" and getgenv()) or _G
if global.__B4N_HOLIDAY_CHEST_SCAN_RUNNING then
    local p=PlayerGui:FindFirstChild(NAME) or game:GetService("CoreGui"):FindFirstChild(NAME)
    if p and p.Parent then
        p.Enabled=true
        local b=p:FindFirstChild("Panel")
        if b then b.Visible=true b.Position=UDim2.fromScale(0.5,0.5) end
        print("[B4N] Inspetor ja rodando; coletor preservado.")
        return
    end
    global.__B4N_HOLIDAY_CHEST_SCAN_RUNNING=nil
end
local gui=Instance.new("ScreenGui")
gui.Name=NAME
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.DisplayOrder=100000
gui.Parent=PlayerGui
local frame=Instance.new("Frame")
frame.Name="Panel"
frame.AnchorPoint=Vector2.new(.5,.5)
frame.Position=UDim2.fromScale(.5,.5)
frame.Size=UDim2.fromOffset(540,210)
frame.BackgroundColor3=Color3.fromRGB(28,24,42)
frame.Parent=gui
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,12)
local title=Instance.new("TextLabel",frame)
title.Size=UDim2.new(1,-50,0,42)
title.Position=UDim2.fromOffset(12,8)
title.BackgroundTransparency=1
title.TextColor3=Color3.fromRGB(238,224,255)
title.Font=Enum.Font.GothamBold
title.TextSize=17
title.TextXAlignment=Enum.TextXAlignment.Left
title.Text="B4N | Inspetor de baus secretos - Natal"
local close=Instance.new("TextButton",frame)
close.Size=UDim2.fromOffset(32,28)
close.Position=UDim2.new(1,-43,0,10)
close.Text="X"
close.BackgroundColor3=Color3.fromRGB(118,62,122)
close.TextColor3=Color3.new(1,1,1)
local status=Instance.new("TextLabel",frame)
status.Position=UDim2.fromOffset(12,56)
status.Size=UDim2.new(1,-24,0,110)
status.TextWrapped=true
status.TextYAlignment=Enum.TextYAlignment.Top
status.TextXAlignment=Enum.TextXAlignment.Left
status.TextColor3=Color3.fromRGB(208,231,209)
status.Font=Enum.Font.Code
status.TextSize=13
status.BackgroundTransparency=1
status.Text="Iniciando leitura em ambiente da Raid..."
local save=Instance.new("TextButton",frame)
save.Position=UDim2.fromOffset(12,167)
save.Size=UDim2.fromOffset(245,30)
save.Text="Salvar relatorio e encerrar"
save.BackgroundColor3=Color3.fromRGB(83,57,153)
save.TextColor3=Color3.new(1,1,1)
local filename="B4N_HolidaySecretChest_Inspector_v1.txt"
local rows={}
local seen={}
local live=true
local counts={samples=0,objects=0,prompts=0}
local function note(s)
    local l="[B4N-CHEST] "..s
    table.insert(rows,l)
    print(l)
end
local function saveReport()
    if type(writefile)=="function" then
        local ok,err=pcall(writefile,filename,table.concat(rows,"\n"))
        if not ok then warn("[B4N-CHEST] Erro no arquivo: "..tostring(err)) end
    end
end
local function stop()
    live=false
    global.__B4N_HOLIDAY_CHEST_SCAN_RUNNING=nil
    note("stop samples="..counts.samples.." objects="..counts.objects.." prompts="..counts.prompts)
    saveReport()
    if gui then gui:Destroy() end
end
close.MouseButton1Click:Connect(stop)
save.MouseButton1Click:Connect(stop)
gui.Destroying:Connect(function() live=false global.__B4N_HOLIDAY_CHEST_SCAN_RUNNING=nil end)
local function stringify(v)
    local kind=typeof(v)
    if kind=="Vector3" then return string.format("(%.1f,%.1f,%.1f)",v.X,v.Y,v.Z) end
    local s=tostring(v)
    return s:sub(1,90)
end
local function detail(inst)
    local bits={}
    table.insert(bits,"path="..inst:GetFullName():sub(1,200))
    table.insert(bits,"class="..inst.ClassName)
    local tags=CollectionService:GetTags(inst)
    if #tags>0 then table.insert(bits,"tags="..table.concat(tags,","):sub(1,140)) end
    local attrs=inst:GetAttributes()
    local sorted={}
    for k in pairs(attrs) do table.insert(sorted,k) end
    table.sort(sorted)
    for i=1,math.min(#sorted,14) do
        local k=sorted[i]
        table.insert(bits,"@"..k.."="..stringify(attrs[k]))
    end
    if inst:IsA("Model") then
        local ok,p=pcall(function() return inst:GetPivot().Position end)
        if ok then table.insert(bits,"pos="..stringify(p)) end
        local h=inst:FindFirstChildOfClass("Humanoid")
        if h then table.insert(bits,"humanoidHP="..math.floor(h.Health)) end
    elseif inst:IsA("BasePart") then
        table.insert(bits,"pos="..stringify(inst.Position))
    end
    return table.concat(bits," | ")
end
local function relevant(inst)
    local n=inst.Name:lower()
    return n:find("chest",1,true) or n:find("secret",1,true)
        or n:find("treasure",1,true) or n:find("gift",1,true)
        or n:find("present",1,true) or n:find("crate",1,true)
        or n:find("loot",1,true)
        or CollectionService:HasTag(inst,"Chest")
end
local function capture(inst,kind)
    if not live or #rows>=500 then return end
    local ok,line=pcall(detail,inst)
    if not ok then return end
    local key=kind.."|"..line
    if seen[key] then return end
    seen[key]=true
    note(kind.." | "..line)
    if kind=="OBJECT" then counts.objects=counts.objects+1 else counts.prompts=counts.prompts+1 end
end
global.__B4N_HOLIDAY_CHEST_SCAN_RUNNING=true
note("start="..os.date("!%Y-%m-%dT%H:%M:%SZ"))
note("gamePlace="..tostring(game.PlaceId))
local net=RS:FindFirstChild("Network")
if net then
    for _,obj in ipairs(net:GetChildren()) do
        local name=obj.Name:lower()
        if name:find("chest") or name:find("secret") or name:find("treasure") or name:find("loot") then
            note("REMOTE | "..obj:GetFullName().." ["..obj.ClassName.."]")
        end
    end
end
task.spawn(function()
    local start=os.clock()
    while live and os.clock()-start<240 and #rows<500 do
        counts.samples=counts.samples+1
        local gm=tostring(workspace:GetAttribute("GamemodeId") or "")
        local objCount=0
        for _,obj in ipairs(workspace:GetDescendants()) do
            if not live then break end
            if (obj:IsA("Model") or obj:IsA("BasePart")) and relevant(obj) then
                objCount=objCount+1
                capture(obj,"OBJECT")
            elseif obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
                local parent=obj.Parent
                local action=obj:IsA("ProximityPrompt") and (obj.ActionText.." "..obj.ObjectText):lower() or ""
                if (parent and relevant(parent)) or action:find("chest") or action:find("open")
                    or action:find("claim") or action:find("secret") or action:find("loot") then
                    capture(obj,"PROMPT")
                    if parent then capture(parent,"PROMPT_PARENT") end
                end
            end
        end
        status.Text=string.format("Fase: %s | Amostra: %d | Objetos: %d\nCandidatos nesta leitura: %d\nArquivo: %s\nClique em X para interromper e salvar.",gm,counts.samples,counts.objects,objCount,filename)
        saveReport()
        task.wait(8)
    end
    if live then stop() end
end)
return "B4N Holiday Secret Chest Inspector v1 ativo"
