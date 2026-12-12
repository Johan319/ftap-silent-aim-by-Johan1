-- made by johan @2026/12/12
-- AUTO-REPLACE OLD
pcall(function()
    local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and (gui.Name == "SilentAimGui" or gui.Name == "StatsOverlayGui") then
                gui:Destroy()
            end
        end
    end
    if getgenv()._oldHook then
        pcall(function() hookmetamethod(game, "__namecall", getgenv()._oldHook) end)
        getgenv()._oldHook = nil
    end
    getgenv()._token = nil
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera

getgenv()._token = tostring(tick()) .. math.random(1,999999)
local TOK = getgenv()._token

getgenv().Settings = { Fov = 120, Range = 50, Hitbox = {'Head','Torso','Left Leg','Right Leg'} }
_G.SilentAim = false
_G.GradientLine = false
_G.FasterEscape = false
_G.FurtherReach = false
local Target = nil

-- FOV
local function applyFov() Cam.FieldOfView = math.clamp(getgenv().Settings.Fov, 1, 120) end
LP.CharacterAdded:Connect(function() task.wait(1) if getgenv()._token == TOK then applyFov() end end)
RunService.RenderStepped:Connect(function()
    if getgenv()._token ~= TOK then return end
    if math.abs(Cam.FieldOfView - getgenv().Settings.Fov) > 0.01 then applyFov() end
end)

-- Target
local function getTarget()
    local closest, dist = nil, math.huge
    local center = Vector2.new(Cam.ViewportSize.X/2, Cam.ViewportSize.Y/2)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and LP.Character and LP.Character:FindFirstChild('HumanoidRootPart') then
            local hrp = p.Character:FindFirstChild('HumanoidRootPart')
            local hum = p.Character:FindFirstChildOfClass('Humanoid')
            if hrp and hum and hum.Health > 0 then
                local s = Cam:WorldToScreenPoint(hrp.Position)
                if s.Z > 0 then
                    local px = (Vector2.new(s.X,s.Y) - center).Magnitude
                    if px <= getgenv().Settings.Fov then
                        local d = (LP.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                        if d < dist then closest, dist = p, d end
                    end
                end
            end
        end
    end
    return closest
end
RunService.RenderStepped:Connect(function()
    if getgenv()._token ~= TOK then return end
    Target = getTarget()
end)

-- Silent Aim
if hookmetamethod then
    local old
    old = hookmetamethod(game, '__namecall', function(...)
        local a = {...}
        local self, m = a[1], getnamecallmethod()
        if self == workspace and not checkcaller() and m == 'Raycast' and Target
            and Target.Character and Target.Character.HumanoidRootPart
            and LP.Character and LP.Character.HumanoidRootPart
            and Target.Character.Humanoid and Target.Character.Humanoid.Health > 0
            and not Target.InPlot.Value and _G.SilentAim then
            local d = (LP.Character.HumanoidRootPart.Position - Target.Character.HumanoidRootPart.Position).Magnitude
            local i = math.random(1, #getgenv().Settings.Hitbox)
            local hb = Target.Character[getgenv().Settings.Hitbox[i]]
            if d <= getgenv().Settings.Range and hb then
                a[3] = (hb.Position - a[2]).Unit * 1000
                a[4] = RaycastParams.new()
                a[4].FilterDescendantsInstances = {Target.Character}
                a[4].FilterType = Enum.RaycastFilterType.Include
            end
        end
        return old(unpack(a))
    end)
    getgenv()._oldHook = old
end

-- Gradient Line
local GC = {
    Color3.fromRGB(255,0,0), Color3.fromRGB(255,165,0), Color3.fromRGB(255,255,0),
    Color3.fromRGB(0,255,0), Color3.fromRGB(0,255,255), Color3.fromRGB(0,0,255),
    Color3.fromRGB(170,0,255), Color3.fromRGB(255,255,255)
}
task.spawn(function()
    while task.wait(0.5) do
        if getgenv()._token ~= TOK then return end
        if _G.GradientLine then
            local de = RS:FindFirstChild("DataEvents")
            local ev = de and de:FindFirstChild("UpdateLineColorsEvent")
            if ev then
                local keys = {}
                for i, c in ipairs(GC) do
                    keys[i] = ColorSequenceKeypoint.new((i-1)/8, c)
                end
                keys[9] = ColorSequenceKeypoint.new(1, Color3.new(1,1,1))
                pcall(function() ev:FireServer(ColorSequence.new(keys), GC[1],GC[2],GC[3],GC[4],GC[5],GC[6],GC[7],GC[8], Color3.new(1,1,1)) end)
            end
        end
    end
end)

-- Faster Escape
task.spawn(function()
    local ih = LP:FindFirstChild("IsHeld")
    if not ih then return end
    ih:GetPropertyChangedSignal("Value"):Connect(function()
        if getgenv()._token ~= TOK or not _G.FasterEscape or not ih.Value then return end
        local ht = LP:FindFirstChild("HeldTimer")
        local pg = LP:FindFirstChild("PlayerGui")
        local cg = pg and pg:FindFirstChild("ControlsGui")
        local pf = cg and cg:FindFirstChild("PCFrame")
        local esc = pf and pf:FindFirstChild("Escape")
        local ce = RS:FindFirstChild("CharacterEvents")
        local st = ce and ce:FindFirstChild("Struggle")
        if not (ht and st) then return end
        local n = tick() + 4
        while ih.Value and _G.FasterEscape and task.wait() do
            if getgenv()._token ~= TOK then return end
            local v = math.floor(n - tick())
            if v <= 0 then ht.Value = 0; if esc then esc.Visible = true end
            else ht.Value = v end
            if v <= 0 and UIS:IsKeyDown(Enum.KeyCode.Space) then
                pcall(function()
                    st:FireServer(LP)
                    local c = game:GetService("ContextActionService")
                    c:UnbindAction("Escape"); c:UnbindAction("JumpRemover")
                end)
            end
        end
        if esc then esc.Visible = false end
    end)
end)

-- Further Reach
local function setReach(on)
    if on then
        local ge = RS:FindFirstChild("GamepassEvents")
        local mt = RS:FindFirstChild("MenuToys")
        local nt = ge and ge:FindFirstChild("FurtherReachBoughtNotifier")
        local le = mt and mt:FindFirstChild("LimitedTimeToyEvent")
        if not (nt and le) then _G.FurtherReach = false return end
        local fr = LP:FindFirstChild("FartherReach") or Instance.new("BoolValue")
        fr.Name = "FartherReach"; fr.Value = true; fr.Parent = LP
        nt.Parent = WS
        le.Name = "FurtherReachBoughtNotifier"; le.Parent = ge
        task.spawn(function()
            while _G.FurtherReach do
                if getgenv()._token ~= TOK then return end
                pcall(function() le:FireServer() end)
                task.wait(0.5)
            end
        end)
    else
        local gp = WS:FindFirstChild("GrabParts")
        if gp then gp:Destroy() end
    end
end

-- ============================================================
-- FLOATING FPS / PING OVERLAY (with Lock/Unlock)
-- ============================================================
local StatsGui = Instance.new('ScreenGui')
StatsGui.Name = 'StatsOverlayGui'
StatsGui.ResetOnSpawn = false
StatsGui.IgnoreGuiInset = true
StatsGui.DisplayOrder = 1000
StatsGui.Parent = LP:WaitForChild('PlayerGui')

local StatsFrame = Instance.new('Frame')
StatsFrame.AnchorPoint = Vector2.new(1,0)
StatsFrame.Position = UDim2.new(1,-15,0,15)
StatsFrame.Size = UDim2.new(0,150,0,58)
StatsFrame.BackgroundColor3 = Color3.fromRGB(20,20,24)
StatsFrame.BackgroundTransparency = 0.15
StatsFrame.BorderSizePixel = 0
StatsFrame.Active = false
StatsFrame.Draggable = false
StatsFrame.Parent = StatsGui
Instance.new('UICorner', StatsFrame).CornerRadius = UDim.new(0,8)
local sfs = Instance.new('UIStroke', StatsFrame)
sfs.Color = Color3.fromRGB(80,80,90); sfs.Thickness = 1

-- Lock / Unlock button
local LockBtn = Instance.new('TextButton')
LockBtn.AnchorPoint = Vector2.new(1,0)
LockBtn.Position = UDim2.new(1,-6,0,6)
LockBtn.Size = UDim2.new(0,20,0,20)
LockBtn.BackgroundColor3 = Color3.fromRGB(200,160,40)
LockBtn.BorderSizePixel = 0
LockBtn.Text = '🔒'
LockBtn.TextColor3 = Color3.fromRGB(20,20,20)
LockBtn.Font = Enum.Font.GothamBold
LockBtn.TextSize = 11
LockBtn.AutoButtonColor = false
LockBtn.ZIndex = 5
LockBtn.Parent = StatsFrame
Instance.new('UICorner', LockBtn).CornerRadius = UDim.new(0,6)
local lbs = Instance.new('UIStroke', LockBtn)
lbs.Color = Color3.fromRGB(120,120,130); lbs.Thickness = 1

local FpsLabel = Instance.new('TextLabel')
FpsLabel.Position = UDim2.new(0,10,0,6)
FpsLabel.Size = UDim2.new(1,-40,0,22)
FpsLabel.BackgroundTransparency = 1
FpsLabel.Text = 'FPS: --'
FpsLabel.TextColor3 = Color3.fromRGB(80,255,120)
FpsLabel.TextXAlignment = Enum.TextXAlignment.Left
FpsLabel.Font = Enum.Font.GothamBold
FpsLabel.TextSize = 14
FpsLabel.Parent = StatsFrame

local PingLabel = Instance.new('TextLabel')
PingLabel.Position = UDim2.new(0,10,0,30)
PingLabel.Size = UDim2.new(1,-20,0,22)
PingLabel.BackgroundTransparency = 1
PingLabel.Text = 'Ping: --'
PingLabel.TextColor3 = Color3.fromRGB(120,200,255)
PingLabel.TextXAlignment = Enum.TextXAlignment.Left
PingLabel.Font = Enum.Font.GothamBold
PingLabel.TextSize = 14
PingLabel.Parent = StatsFrame

-- Lock state + toggle
local statsLocked = true
local function updateLock()
    StatsFrame.Draggable = not statsLocked
    StatsFrame.Active    = not statsLocked
    LockBtn.Text = statsLocked and '🔒' or '🔓'
    LockBtn.BackgroundColor3 = statsLocked
        and Color3.fromRGB(200,160,40)
        or  Color3.fromRGB(50,200,80)
    sfs.Color = statsLocked
        and Color3.fromRGB(80,80,90)
        or  Color3.fromRGB(50,200,80)
end
LockBtn.MouseButton1Click:Connect(function()
    statsLocked = not statsLocked
    updateLock()
end)
updateLock()

-- FPS counter
local fpsFrames = 0
local fpsTime = 0
RunService.RenderStepped:Connect(function(dt)
    if getgenv()._token ~= TOK then return end
    fpsFrames = fpsFrames + 1
    fpsTime = fpsTime + dt
    if fpsTime >= 0.5 then
        local fps = math.floor(fpsFrames / fpsTime + 0.5)
        FpsLabel.Text = 'FPS: ' .. fps
        FpsLabel.TextColor3 = fps >= 45 and Color3.fromRGB(80,255,120)
            or fps >= 25 and Color3.fromRGB(255,200,60)
            or Color3.fromRGB(255,80,80)
        fpsFrames = 0
        fpsTime = 0
    end
end)

-- Ping counter
local net = game:GetService("Stats").Network
task.spawn(function()
    while task.wait(1) do
        if getgenv()._token ~= TOK then return end
        local ping = 0
        pcall(function() ping = math.floor(net.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
        PingLabel.Text = 'Ping: ' .. ping .. 'ms'
        PingLabel.TextColor3 = ping <= 80 and Color3.fromRGB(120,200,255)
            or ping <= 150 and Color3.fromRGB(255,200,60)
            or Color3.fromRGB(255,80,80)
    end
end)
-- ============================================================

-- GUI
local SG = Instance.new('ScreenGui')
SG.Name = 'SilentAimGui'
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.DisplayOrder = 999
SG.Parent = LP:WaitForChild('PlayerGui')

local Main = Instance.new('Frame')
Main.Position = UDim2.new(0,20,0,20)
Main.Size = UDim2.new(0,260,0,470)
Main.BackgroundColor3 = Color3.fromRGB(20,20,24)
Main.BackgroundTransparency = 0.05
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = SG
Instance.new('UICorner', Main).CornerRadius = UDim.new(0,8)
local st = Instance.new('UIStroke', Main)
st.Color = Color3.fromRGB(80,80,90); st.Thickness = 1

local Title = Instance.new('Frame')
Title.Size = UDim2.new(1,0,0,32)
Title.BackgroundColor3 = Color3.fromRGB(30,30,36)
Title.BorderSizePixel = 0
Title.Parent = Main
Instance.new('UICorner', Title).CornerRadius = UDim.new(0,8)

local TT = Instance.new('TextLabel')
TT.Size = UDim2.new(1,-80,1,0)
TT.BackgroundTransparency = 1
TT.Text = '  Silent Aim + GP'
TT.TextColor3 = Color3.new(1,1,1)
TT.TextXAlignment = Enum.TextXAlignment.Left
TT.Font = Enum.Font.GothamBold
TT.TextSize = 14
TT.Parent = Title

local Min = Instance.new('TextButton')
Min.AnchorPoint = Vector2.new(1,0)
Min.Position = UDim2.new(1,-40,0,4)
Min.Size = UDim2.new(0,24,0,24)
Min.BackgroundColor3 = Color3.fromRGB(200,160,40)
Min.BorderSizePixel = 0
Min.Text = '-'
Min.TextColor3 = Color3.fromRGB(20,20,20)
Min.Font = Enum.Font.GothamBold
Min.TextSize = 16
Min.AutoButtonColor = false
Min.Parent = Title
Instance.new('UICorner', Min).CornerRadius = UDim.new(0,6)

local Cls = Instance.new('TextButton')
Cls.AnchorPoint = Vector2.new(1,0)
Cls.Position = UDim2.new(1,-8,0,4)
Cls.Size = UDim2.new(0,24,0,24)
Cls.BackgroundColor3 = Color3.fromRGB(220,60,60)
Cls.BorderSizePixel = 0
Cls.Text = 'X'
Cls.TextColor3 = Color3.new(1,1,1)
Cls.Font = Enum.Font.GothamBold
Cls.TextSize = 13
Cls.AutoButtonColor = false
Cls.Parent = Title
Instance.new('UICorner', Cls).CornerRadius = UDim.new(0,6)

local Body = Instance.new('Frame')
Body.Position = UDim2.new(0,0,0,32)
Body.Size = UDim2.new(1,0,1,-32)
Body.BackgroundTransparency = 1
Body.Parent = Main

local Tog = Instance.new('TextButton')
Tog.Position = UDim2.new(0,15,0,10)
Tog.Size = UDim2.new(1,-30,0,40)
Tog.BackgroundColor3 = Color3.fromRGB(220,50,50)
Tog.BorderSizePixel = 0
Tog.Text = 'SILENT AIM: OFF'
Tog.TextColor3 = Color3.new(1,1,1)
Tog.Font = Enum.Font.GothamBold
Tog.TextSize = 14
Tog.AutoButtonColor = false
Tog.Parent = Body
Instance.new('UICorner', Tog).CornerRadius = UDim.new(0,6)

local FL = Instance.new('TextLabel')
FL.Position = UDim2.new(0,15,0,60)
FL.Size = UDim2.new(1,-30,0,20)
FL.BackgroundTransparency = 1
FL.Text = '  Camera FOV: 120'
FL.TextColor3 = Color3.fromRGB(200,200,210)
FL.TextXAlignment = Enum.TextXAlignment.Left
FL.Font = Enum.Font.Gotham
FL.TextSize = 13
FL.Parent = Body

local FB = Instance.new('TextBox')
FB.Position = UDim2.new(0,15,0,85)
FB.Size = UDim2.new(1,-30,0,30)
FB.BackgroundColor3 = Color3.fromRGB(30,30,36)
FB.BorderSizePixel = 0
FB.Text = '120'
FB.PlaceholderText = '1-120'
FB.TextColor3 = Color3.new(1,1,1)
FB.Font = Enum.Font.Gotham
FB.TextSize = 13
FB.ClearTextOnFocus = false
FB.Parent = Body
Instance.new('UICorner', FB).CornerRadius = UDim.new(0,6)

local RL = Instance.new('TextLabel')
RL.Position = UDim2.new(0,15,0,120)
RL.Size = UDim2.new(1,-30,0,20)
RL.BackgroundTransparency = 1
RL.Text = '  Aim Range: 50 studs'
RL.TextColor3 = Color3.fromRGB(200,200,210)
RL.TextXAlignment = Enum.TextXAlignment.Left
RL.Font = Enum.Font.Gotham
RL.TextSize = 13
RL.Parent = Body

local RB = Instance.new('TextBox')
RB.Position = UDim2.new(0,15,0,145)
RB.Size = UDim2.new(1,-30,0,30)
RB.BackgroundColor3 = Color3.fromRGB(30,30,36)
RB.BorderSizePixel = 0
RB.Text = '50'
RB.PlaceholderText = 'Search range (studs)'
RB.TextColor3 = Color3.new(1,1,1)
RB.Font = Enum.Font.Gotham
RB.TextSize = 13
RB.ClearTextOnFocus = false
RB.Parent = Body
Instance.new('UICorner', RB).CornerRadius = UDim.new(0,6)
local rs = Instance.new('UIStroke', RB)
rs.Color = Color3.fromRGB(80,80,90); rs.Thickness = 1

local RI = Instance.new('ImageLabel')
RI.Size = UDim2.new(0,16,0,16)
RI.Position = UDim2.new(1,-24,0,7)
RI.BackgroundTransparency = 1
RI.Image = 'rbxassetid://7733765976'
RI.ImageColor3 = Color3.fromRGB(150,150,160)
RI.Parent = RB

RB:GetPropertyChangedSignal("Text"):Connect(function()
    local n = tonumber(RB.Text)
    if n and n > 0 then RL.Text = '  Aim Range: ' .. math.floor(n) .. ' studs' end
end)
RB.FocusLost:Connect(function()
    local n = tonumber(RB.Text)
    if n then
        n = math.clamp(math.floor(n), 1, 500)
        getgenv().Settings.Range = n
        RB.Text = tostring(n)
        RL.Text = '  Aim Range: ' .. n .. ' studs'
    end
end)

local Div = Instance.new('TextLabel')
Div.Position = UDim2.new(0,15,0,185)
Div.Size = UDim2.new(1,-30,0,20)
Div.BackgroundTransparency = 1
Div.Text = '— Unlocked Gamepasses —'
Div.TextColor3 = Color3.fromRGB(120,200,255)
Div.Font = Enum.Font.GothamBold
Div.TextSize = 12
Div.Parent = Body

local GR = Instance.new('TextButton')
GR.Position = UDim2.new(0,15,0,210)
GR.Size = UDim2.new(1,-30,0,32)
GR.BackgroundColor3 = Color3.fromRGB(60,60,70)
GR.BorderSizePixel = 0
GR.Text = 'Further Reach Line: OFF'
GR.TextColor3 = Color3.new(1,1,1)
GR.Font = Enum.Font.Gotham
GR.TextSize = 12
GR.AutoButtonColor = false
GR.Parent = Body
Instance.new('UICorner', GR).CornerRadius = UDim.new(0,6)

local GG = Instance.new('TextButton')
GG.Position = UDim2.new(0,15,0,247)
GG.Size = UDim2.new(1,-30,0,32)
GG.BackgroundColor3 = Color3.fromRGB(60,60,70)
GG.BorderSizePixel = 0
GG.Text = 'Gradient Line: OFF'
GG.TextColor3 = Color3.new(1,1,1)
GG.Font = Enum.Font.Gotham
GG.TextSize = 12
GG.AutoButtonColor = false
GG.Parent = Body
Instance.new('UICorner', GG).CornerRadius = UDim.new(0,6)

local GE = Instance.new('TextButton')
GE.Position = UDim2.new(0,15,0,284)
GE.Size = UDim2.new(1,-30,0,32)
GE.BackgroundColor3 = Color3.fromRGB(60,60,70)
GE.BorderSizePixel = 0
GE.Text = 'Faster Escape (3s): OFF'
GE.TextColor3 = Color3.new(1,1,1)
GE.Font = Enum.Font.Gotham
GE.TextSize = 12
GE.AutoButtonColor = false
GE.Parent = Body
Instance.new('UICorner', GE).CornerRadius = UDim.new(0,6)

local Hint = Instance.new('TextLabel')
Hint.Position = UDim2.new(0,10,1,-22)
Hint.Size = UDim2.new(1,-20,0,16)
Hint.BackgroundTransparency = 1
Hint.Text = 'M = show/hide GUI'
Hint.TextColor3 = Color3.fromRGB(120,120,130)
Hint.Font = Enum.Font.Gotham
Hint.TextSize = 11
Hint.Parent = Body

local FULL = UDim2.new(0,260,0,470)
local MIN = UDim2.new(0,260,0,32)
local mini, close = false, false

local function refresh()
    Tog.BackgroundColor3 = _G.SilentAim and Color3.fromRGB(50,200,80) or Color3.fromRGB(220,50,50)
    Tog.Text = _G.SilentAim and 'SILENT AIM: ON' or 'SILENT AIM: OFF'
    FL.Text = '  Camera FOV: ' .. tostring(getgenv().Settings.Fov)
    RL.Text = '  Aim Range: ' .. tostring(getgenv().Settings.Range) .. ' studs'
    GR.BackgroundColor3 = _G.FurtherReach and Color3.fromRGB(50,200,80) or Color3.fromRGB(60,60,70)
    GR.Text = _G.FurtherReach and 'Further Reach Line: ON' or 'Further Reach Line: OFF'
    GG.BackgroundColor3 = _G.GradientLine and Color3.fromRGB(50,200,80) or Color3.fromRGB(60,60,70)
    GG.Text = _G.GradientLine and 'Gradient Line: ON' or 'Gradient Line: OFF'
    GE.BackgroundColor3 = _G.FasterEscape and Color3.fromRGB(50,200,80) or Color3.fromRGB(60,60,70)
    GE.Text = _G.FasterEscape and 'Faster Escape (3s): ON' or 'Faster Escape (3s): OFF'
end

Tog.MouseButton1Click:Connect(function() _G.SilentAim = not _G.SilentAim; refresh() end)
FB.FocusLost:Connect(function()
    local n = tonumber(FB.Text)
    if n then
        n = math.clamp(math.floor(n), 1, 120)
        getgenv().Settings.Fov = n
        FB.Text = tostring(n)
        applyFov()
    end
    refresh()
end)
GR.MouseButton1Click:Connect(function() _G.FurtherReach = not _G.FurtherReach; setReach(_G.FurtherReach); refresh() end)
GG.MouseButton1Click:Connect(function() _G.GradientLine = not _G.GradientLine; refresh() end)
GE.MouseButton1Click:Connect(function() _G.FasterEscape = not _G.FasterEscape; refresh() end)

local function setMini(s)
    mini = s
    if mini then Body.Visible = false; Main.Size = MIN; Min.Text = '+'
    else Body.Visible = true; Main.Size = FULL; Min.Text = '-' end
end
Min.MouseButton1Click:Connect(function() if close then return end setMini(not mini) end)

local SB = Instance.new('TextButton')
SB.Size = UDim2.new(0,44,0,44)
SB.Position = UDim2.new(0,20,0,20)
SB.BackgroundColor3 = Color3.fromRGB(30,30,36)
SB.BorderSizePixel = 0
SB.Text = 'SA'
SB.TextColor3 = Color3.new(1,1,1)
SB.Font = Enum.Font.GothamBold
SB.TextSize = 14
SB.AutoButtonColor = false
SB.Visible = false
SB.Active = true
SB.Draggable = true
SB.Parent = SG
Instance.new('UICorner', SB).CornerRadius = UDim.new(0,8)
local ss = Instance.new('UIStroke', SB)
ss.Color = Color3.fromRGB(80,80,90); ss.Thickness = 1

Cls.MouseButton1Click:Connect(function() close = true; Main.Visible = false; SB.Visible = true end)
SB.MouseButton1Click:Connect(function() close = false; Main.Visible = true; SB.Visible = false; setMini(false) end)
UIS.InputBegan:Connect(function(i, g)
    if g then return end
    if i.KeyCode == Enum.KeyCode.M then
        if close then close = false; Main.Visible = true; SB.Visible = false; setMini(false)
        else close = true; Main.Visible = false; SB.Visible = false end
    end
end)

refresh()
applyFov()
