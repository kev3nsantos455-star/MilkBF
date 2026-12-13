-- milk // blox fruits // delta
local function svc(n)
    local s = game:GetService(n)
    local ok, r = pcall(cloneref, s)
    return ok and r or s
end

local Players = svc("Players")
local RunService = svc("RunService")
local TweenService = svc("TweenService")
local VirtualUser = svc("VirtualUser")
local UIS = svc("UserInputService")
local RS = svc("ReplicatedStorage")
local Workspace = svc("Workspace")

local LP = Players.LocalPlayer
local running = true
local connections = {}

local CFG = getgenv().MilkBF or {}
getgenv().MilkBF = CFG
CFG.ESP = CFG.ESP or false
CFG.Farm = CFG.Farm or false
CFG.Fruit = CFG.Fruit or false
CFG.Range = CFG.Range or 350
CFG.Speed = CFG.Speed or 280

local function track(c) table.insert(connections, c) return c end

local function clearESP()
    for _, h in ipairs(Workspace:GetDescendants()) do
        if h.Name == "MilkESP" then pcall(function() h:Destroy() end) end
    end
end

local function cleanup()
    running = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    clearESP()
end
if getgenv().MilkCleanup then pcall(getgenv().MilkCleanup) end
getgenv().MilkCleanup = cleanup

-- hud preto e branco
local parentGui = (gethui and gethui()) or svc("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = "MilkHUD"
gui.ResetOnSpawn = false
gui.Parent = parentGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(230, 330)
frame.Position = UDim2.new(0, 16, 0.5, -165)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Thickness = 1

local layout = Instance.new("UIListLayout", frame)
layout.Padding = UDim.new(0, 6)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
Instance.new("UIPadding", frame).PaddingTop = UDim.new(0, 10)

local function label(text, order, h)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.9, 0, 0, h or 22)
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.fromRGB(255, 255, 255)
    l.Font = Enum.Font.Code
    l.TextSize = 14
    l.Text = text
    l.LayoutOrder = order
    l.Parent = frame
    return l
end

local function box(ph, order)
    local t = Instance.new("TextBox")
    t.Size = UDim2.new(0.9, 0, 0, 26)
    t.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.PlaceholderText = ph
    t.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
    t.Font = Enum.Font.Code
    t.TextSize = 14
    t.Text = ""
    t.ClearTextOnFocus = false
    t.LayoutOrder = order
    t.Parent = frame
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 6)
    return t
end

local function button(text, order, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9, 0, 0, 26)
    b.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.Code
    b.TextSize = 14
    b.Text = text
    b.LayoutOrder = order
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local s = Instance.new("UIStroke", b)
    s.Color = Color3.fromRGB(255, 255, 255)
    s.Thickness = 1
    if onClick then track(b.MouseButton1Click:Connect(onClick)) end
    return b
end

local title = label("MILK // BLOX FRUITS", 0, 24)
title.TextSize = 16
local fpsLabel = label("FPS: --", 1)

local espBtn, farmBtn, fruitBtn
local function refresh()
    espBtn.Text = "ESP: " .. (CFG.ESP and "ON" or "OFF")
    farmBtn.Text = "FARM: " .. (CFG.Farm and "ON" or "OFF")
    fruitBtn.Text = "FRUIT RAIN: " .. (CFG.Fruit and "ON" or "OFF")
end
espBtn = button("", 2, function() CFG.ESP = not CFG.ESP refresh() end)
farmBtn = button("", 3, function() CFG.Farm = not CFG.Farm refresh() end)
fruitBtn = button("", 4, function() CFG.Fruit = not CFG.Fruit refresh() end)
refresh()

local codeBox = box("codigo", 5)
local styleBox = box("estilo de luta", 6)

-- acha remote por palavra no nome
local function findRemote(keyword)
    keyword = keyword:lower()
    for _, v in ipairs(RS:GetDescendants()) do
        if (v:IsA("RemoteEvent") or v:IsA("RemoteFunction")) and v.Name:lower():find(keyword) then
            return v
        end
    end
end

local function fireRemote(r, arg)
    pcall(function()
        if r:IsA("RemoteFunction") then r:InvokeServer(arg) else r:FireServer(arg) end
    end)
end

button("RESGATAR CODIGO", 7, function()
    if codeBox.Text == "" then return end
    local r = findRemote("redeem")
    if r then fireRemote(r, codeBox.Text) end
end)

button("EQUIPAR ESTILO", 8, function()
    if styleBox.Text == "" then return end
    local r = findRemote("style")
    if r then fireRemote(r, styleBox.Text) end
end)

-- cap 60 fps se o delta aceitar
pcall(function() if setfpscap then setfpscap(60) end end)

local frames, acc = 0, 0
track(RunService.RenderStepped:Connect(function(dt)
    frames += 1
    acc += dt
    if acc >= 0.5 then
        fpsLabel.Text = ("FPS: %d"):format(math.floor(frames / acc + 0.5))
        frames, acc = 0, 0
    end
end))

-- esp throttled a 4hz
local function applyESP(model, fill)
    if not model:IsA("Model") or model == LP.Character then return end
    if model:FindFirstChild("MilkESP") then return end
    local h = Instance.new("Highlight")
    h.Name = "MilkESP"
    h.FillColor = fill
    h.FillTransparency = 0.75
    h.OutlineColor = Color3.fromRGB(255, 255, 255)
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = model
end

task.spawn(function()
    local was = false
    while running do
        if CFG.ESP then
            was = true
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character then applyESP(p.Character, Color3.fromRGB(255, 255, 255)) end
            end
            local en = Workspace:FindFirstChild("Enemies")
            if en then
                for _, m in ipairs(en:GetChildren()) do applyESP(m, Color3.fromRGB(120, 120, 120)) end
            end
        elseif was then
            was = false
            clearESP()
        end
        task.wait(0.25)
    end
end)

-- tween pra nao teleportar seco
local function tweenTo(hrp, cf)
    local dist = (hrp.Position - cf.Position).Magnitude
    local t = math.max(dist / CFG.Speed, 0.05)
    local tw = TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), { CFrame = cf })
    tw:Play()
    tw.Completed:Wait()
end

local function nearestEnemy(hrp)
    local en = Workspace:FindFirstChild("Enemies")
    if not en then return nil end
    local best, bestD = nil, CFG.Range
    for _, m in ipairs(en:GetChildren()) do
        local h = m:FindFirstChildOfClass("Humanoid")
        local r = m:FindFirstChild("HumanoidRootPart")
        if h and r and h.Health > 0 then
            local d = (r.Position - hrp.Position).Magnitude
            if d < bestD then best, bestD = m, d end
        end
    end
    return best
end

-- farm
task.spawn(function()
    while running do
        if CFG.Farm then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local target = nearestEnemy(hrp)
                local tr = target and target:FindFirstChild("HumanoidRootPart")
                if tr then
                    tweenTo(hrp, tr.CFrame * CFrame.new(0, 0, 4))
                    pcall(function() VirtualUser:ClickButton1(Vector2.new(0, 0)) end)
                end
            end
        end
        task.wait(0.12)
    end
end)

-- fruit rain: pega frutas que aparecem no workspace
task.spawn(function()
    while running do
        if CFG.Fruit then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, v in ipairs(Workspace:GetChildren()) do
                    if not CFG.Fruit or not running then break end
                    if v.Name:lower():find("fruit") then
                        local part = v:IsA("BasePart") and v or v:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            tweenTo(hrp, part.CFrame)
                            if firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, part, 0)
                                    firetouchinterest(hrp, part, 1)
                                end)
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.3)
    end
end)

track(LP.CharacterAdded:Connect(function()
    task.wait(1)
    refresh()
end))

-- rshift esconde o hud
track(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then gui.Enabled = not gui.Enabled end
end))
