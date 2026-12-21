-- MurderHub Testerka 2.5 + upgrades
-- log + search + fling + crosshair + aura + farm + emotes

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local LogService = game:GetService("LogService")
local ScriptContext = game:GetService("ScriptContext")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local KEY_CORRECT = "testrhisscriptpls"
local LOAD_TIME = 4
local HUB_NAME = "MurderHub"

local CONFIG = {
    Key = "",
    Lang = "Russia",
    MenuColor = "Blue",
    Speed = 16,
    Noclip = false,
    Fullbright = false,
    AntiAfk = false,
    AntiFling = false,
    GlobalEsp = false,
    KillAura = false,
    KillAuraRange = 18,
    AutoFarm = false,
    AntiStomp = true,
    Fly = false,
    InfiniteJump = false,
    Crosshair = false,
    AutoCopy = true,
    SheriffAimbot = false,
    SilentAim = false,
    Aimlock = false,
}

-- ========== LOG ==========
local logBuffer = {}
local logMax = 150
local autoCopyEnabled = true
local lastAutoCopy = 0
local autoCopyCooldown = 2
local logTextLabel, rfLabel

local function getCopyFn()
    if setclipboard then return setclipboard end
    if toclipboard then return toclipboard end
    if copy_to_clipboard then return copy_to_clipboard end
    if syn and syn.clipboard_set then return function(t) syn.clipboard_set(t) end end
    if writeclipboard then return writeclipboard end
    return nil
end

local function getLogText()
    if #logBuffer == 0 then return "нету" end
    return table.concat(logBuffer, "\n")
end

local function doCopy(text)
    local fn = getCopyFn()
    if fn then
        local ok = pcall(fn, text)
        if ok then return true end
    end
    if writefile then
        pcall(writefile, "MurderHub_log.txt", text)
        return true
    end
    return false
end

local function pushLog(kind, msg)
    local line = string.format("[%s] %s: %s", os.date("%H:%M:%S"), kind, tostring(msg))
    table.insert(logBuffer, line)
    if #logBuffer > logMax then table.remove(logBuffer, 1) end
    local full = getLogText()
    if logTextLabel then logTextLabel.Text = full end
    if rfLabel then rfLabel.Text = full end
    if autoCopyEnabled and (kind == "ERROR" or kind == "WARN") then
        local now = tick()
        if now - lastAutoCopy >= autoCopyCooldown then
            lastAutoCopy = now
            pcall(function()
                local fn = getCopyFn()
                if fn then fn(full) end
                if writefile then writefile("MurderHub_log.txt", full) end
            end)
        end
    end
end

local function MH_print(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring(select(i, ...)) end
    local s = table.concat(t, " ")
    pushLog("INFO", s)
    print("[MH] " .. s)
end

local function MH_err(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring(select(i, ...)) end
    local s = table.concat(t, " ")
    pushLog("ERROR", s)
    warn("[MH] " .. s)
end

pcall(function()
    ScriptContext.Error:Connect(function(msg, stack)
        pushLog("ERROR", tostring(msg) .. "\n" .. tostring(stack or ""))
    end)
end)

pcall(function()
    LogService.MessageOut:Connect(function(msg, msgType)
        if msg and (string.find(string.lower(msg), "error") or msgType == Enum.MessageType.MessageError) then
            pushLog("ERROR", tostring(msg))
        end
    end)
end)

-- ========== CONFIG SAVE ==========
local function SaveConfig()
    if writefile then
        pcall(function()
            writefile("MurderHub_Config.json", HttpService:JSONEncode(CONFIG))
        end)
    end
end

local function LoadConfig()
    if isfile and isfile("MurderHub_Config.json") then
        pcall(function()
            local data = HttpService:JSONDecode(readfile("MurderHub_Config.json"))
            for k, v in pairs(data) do
                if CONFIG[k] ~= nil then CONFIG[k] = v end
            end
        end)
    end
end
LoadConfig()
autoCopyEnabled = CONFIG.AutoCopy ~= false

-- ========== CLEAN OLD ==========
pcall(function()
    for _, n in ipairs({"MurderHubUI", "MurderHubToggle", "MurderHubDH"}) do
        local o = CoreGui:FindFirstChild(n)
        if o then o:Destroy() end
    end
end)

-- ========== LANG ==========
local L = {
    Russia = {
        Loading = "MurderHub загружается...",
        WriteKey = "Введи ключ сюда",
        Use = "Использовать",
        Global = "Общее",
        Troll = "Троллинг",
        Sheriff = "Шериф",
        Settings = "Настройки",
        Language = "Язык",
        Speed = "Скорость",
        Noclip = "Ноклип",
        Fullbright = "Яркий свет",
        AntiAfk = "Анти-АФК",
        AntiFling = "Анти-флинг",
        GlobalEsp = "ESP",
        KillAura = "Kill Aura",
        AutoFarm = "AutoFarm",
        AntiStomp = "AntiStomp",
        Fly = "Fly",
        InfJump = "Infinite Jump",
        Crosshair = "Прицел",
        PlayersList = "Игроки",
        TP = "ТП",
        Fling = "Fling",
        Invis = "Невидимость",
        Emotes = "Эмоции",
        Search = "Поиск...",
        Selected = "Выбран",
        Stop = "Стоп",
        autoCopy = "Авто-копирование",
        Save = "Сохранить",
        Copy = "Копировать",
        ClearLog = "Очистить лог",
        CreatedBy = "Создано @MurderHubInfo",
    },
    English = {
        Loading = "MurderHub is loading...",
        WriteKey = "Write key here",
        Use = "Use",
        Global = "Global",
        Troll = "Troll",
        Sheriff = "Sheriff",
        Settings = "Settings",
        Language = "Language",
        Speed = "Speed",
        Noclip = "Noclip",
        Fullbright = "Fullbright",
        AntiAfk = "Anti-AFK",
        AntiFling = "Anti-Fling",
        GlobalEsp = "ESP",
        KillAura = "Kill Aura",
        AutoFarm = "AutoFarm",
        AntiStomp = "AntiStomp",
        Fly = "Fly",
        InfJump = "Infinite Jump",
        Crosshair = "Crosshair",
        PlayersList = "Players",
        TP = "TP",
        Fling = "Fling",
        Invis = "Invisibility",
        Emotes = "Emotes",
        Search = "Search...",
        Selected = "Selected",
        Stop = "Stop",
        autoCopy = "Auto-copy",
        Save = "Save",
        Copy = "Copy",
        ClearLog = "Clear log",
        CreatedBy = "Created By @MurderHubInfo",
    }
}
local function T(key)
    local t = L[CONFIG.Lang] or L.Russia
    return t[key] or key
end

local THEME = {
    Blue = { Main = Color3.fromRGB(10, 15, 30), Bg = Color3.fromRGB(20, 40, 80), Accent = Color3.fromRGB(80, 130, 255) },
    Red = { Main = Color3.fromRGB(25, 5, 5), Bg = Color3.fromRGB(60, 10, 10), Accent = Color3.fromRGB(220, 40, 40) },
}
local function GetTheme()
    return THEME[CONFIG.MenuColor] or THEME.Blue
end

-- ========== STATE ==========
local selectedTarget = nil
local activeFling = false
local invisState = false
local flyBV = nil
local crosshair = nil
local ScreenGui = nil

-- ========== HELPERS ==========
local function ToggleNoclip(state)
    if state then
        if not _G.MH_Noclip then
            _G.MH_Noclip = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if char then
                    for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
            end)
        end
    else
        if _G.MH_Noclip then
            _G.MH_Noclip:Disconnect()
            _G.MH_Noclip = nil
        end
    end
end

local function ApplySpeed(v)
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
end

local function setInvis(on)
    invisState = on
    local char = LocalPlayer.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") then
                p.Transparency = on and 1 or 0
            end
        end
    end
end

local function tpTo(target)
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local troot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if root and troot then
        root.CFrame = troot.CFrame + Vector3.new(0, 3, 0)
        MH_print("tp → " .. target.Name)
    end
end

local function startFling(target)
    if not target then return end
    activeFling = true
    task.spawn(function()
        while activeFling and target and target.Parent and target.Character do
            local root = target.Character:FindFirstChild("HumanoidRootPart")
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root and myRoot then
                local ang = tick() * 9
                myRoot.CFrame = CFrame.new(root.Position + Vector3.new(math.cos(ang)*7, 4, math.sin(ang)*7), root.Position)
                root.AssemblyLinearVelocity = Vector3.new(math.random(-300,300), math.random(50,250), math.random(-300,300))
            end
            task.wait(0.06)
        end
        activeFling = false
    end)
end

-- KillAura
task.spawn(function()
    while true do
        task.wait(0.12)
        if CONFIG.KillAura and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local myRoot = LocalPlayer.Character.HumanoidRootPart
            local closest, dist = nil, CONFIG.KillAuraRange
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local hum = p.Character:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        local d = (p.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                        if d < dist then dist = d closest = p end
                    end
                end
            end
            if closest then
                local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then pcall(function() tool:Activate() end) end
                myRoot.CFrame = CFrame.new(myRoot.Position, closest.Character.HumanoidRootPart.Position)
            end
        end
    end
end)

-- AutoFarm
task.spawn(function()
    while true do
        task.wait(1.15)
        if CONFIG.AutoFarm and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local closest, dist = nil, 130
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local d = (p.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if d < dist then dist = d closest = p end
                end
            end
            if closest then
                LocalPlayer.Character.HumanoidRootPart.CFrame = closest.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3.5)
                local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then pcall(function() tool:Activate() end) end
            end
        end
    end
end)

-- AntiStomp
RunService.Heartbeat:Connect(function()
    if CONFIG.AntiStomp and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hum and root and hum:GetState() == Enum.HumanoidStateType.Freefall then
            if root.AssemblyLinearVelocity.Y < -50 then
                root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, -12, root.AssemblyLinearVelocity.Z)
            end
        end
    end
end)

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if CONFIG.InfiniteJump then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Fly
local function updateFly()
    if flyBV then pcall(function() flyBV:Destroy() end) flyBV = nil end
    if CONFIG.Fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = LocalPlayer.Character.HumanoidRootPart
    end
end

RunService.RenderStepped:Connect(function()
    if CONFIG.Fly and flyBV and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local cam = Camera
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
        if dir.Magnitude > 0.1 then
            flyBV.Velocity = dir.Unit * 55
        else
            flyBV.Velocity = Vector3.zero
        end
    end
end)

task.spawn(function()
    local old = false
    while true do
        task.wait(0.3)
        if CONFIG.Fly ~= old then
            old = CONFIG.Fly
            updateFly()
        end
    end
end)

-- Crosshair
local function createCrosshair()
    if crosshair then crosshair:Destroy() end
    crosshair = Instance.new("ImageLabel")
    crosshair.Name = "MH_Crosshair"
    crosshair.Size = UDim2.fromOffset(256, 256)
    crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
    crosshair.Position = UDim2.fromScale(0.5, 0.5)
    crosshair.BackgroundTransparency = 1
    crosshair.Image = "rbxassetid://124717456300998"
    crosshair.Visible = CONFIG.Crosshair
    crosshair.Parent = ScreenGui
end

RunService.RenderStepped:Connect(function()
    if crosshair and CONFIG.Crosshair then
        local m = UserInputService:GetMouseLocation()
        local vp = Camera.ViewportSize
        crosshair.Position = UDim2.fromScale(m.X / vp.X, m.Y / vp.Y)
    end
end)

-- Emotes
local EMOTES = {
    {name = "Wave", id = 507770239},
    {name = "Laugh", id = 507770818},
    {name = "Dance", id = 507771019},
    {name = "Kick", id = 507777826},
    {name = "Sit", id = 507768133},
    {name = "18+ Grind", id = 5918726674},
    {name = "18+ Twerk", id = 3333499508},
}

local function playEmote(id)
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. tostring(id)
    local track = hum:LoadAnimation(anim)
    track:Play()
    MH_print("emote " .. tostring(id))
end

-- ========== UI ==========
ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MurderHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = CoreGui

createCrosshair()

-- Loading
local LoadFrame = Instance.new("Frame")
LoadFrame.Size = UDim2.new(0, 380, 0, 90)
LoadFrame.Position = UDim2.new(0.5, -190, 0.5, -45)
LoadFrame.BackgroundColor3 = GetTheme().Main
LoadFrame.BorderSizePixel = 0
LoadFrame.Parent = ScreenGui
Instance.new("UICorner", LoadFrame).CornerRadius = UDim.new(0, 12)
local LoadLabel = Instance.new("TextLabel")
LoadLabel.Size = UDim2.new(1, 0, 1, 0)
LoadLabel.BackgroundTransparency = 1
LoadLabel.Text = T("Loading")
LoadLabel.TextColor3 = Color3.fromRGB(200, 230, 255)
LoadLabel.Font = Enum.Font.GothamBold
LoadLabel.TextSize = 18
LoadLabel.Parent = LoadFrame

task.spawn(function()
    task.wait(LOAD_TIME)
    LoadFrame:Destroy()
end)

-- Key menu
local function BuildKeyMenu()
    local KeyGui = Instance.new("Frame")
    KeyGui.Size = UDim2.new(0, 340, 0, 180)
    KeyGui.Position = UDim2.new(0.5, -170, 0.5, -90)
    KeyGui.BackgroundColor3 = GetTheme().Main
    KeyGui.BorderSizePixel = 0
    KeyGui.Parent = ScreenGui
    Instance.new("UICorner", KeyGui).CornerRadius = UDim.new(0, 12)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = HUB_NAME
    title.TextColor3 = GetTheme().Accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 22
    title.Parent = KeyGui

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -40, 0, 32)
    box.Position = UDim2.new(0, 20, 0, 60)
    box.BackgroundColor3 = GetTheme().Bg
    box.BorderSizePixel = 0
    box.PlaceholderText = T("WriteKey")
    box.Text = ""
    box.TextColor3 = Color3.new(1,1,1)
    box.Font = Enum.Font.Gotham
    box.TextSize = 14
    box.Parent = KeyGui
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -40, 0, 34)
    btn.Position = UDim2.new(0, 20, 0, 110)
    btn.BackgroundColor3 = GetTheme().Accent
    btn.BorderSizePixel = 0
    btn.Text = T("Use")
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.Parent = KeyGui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        if box.Text == KEY_CORRECT then
            CONFIG.Key = box.Text
            SaveConfig()
            KeyGui:Destroy()
            BuildMainMenu()
        else
            box.Text = ""
            box.PlaceholderText = "wrong key"
        end
    end)
end

-- Main Menu
function BuildMainMenu()
    local theme = GetTheme()

    local Main = Instance.new("Frame")
    Main.Name = "MainMenu"
    Main.Size = UDim2.new(0, 560, 0, 400)
    Main.Position = UDim2.new(0.5, -280, 0.5, -200)
    Main.BackgroundColor3 = theme.Main
    Main.BorderSizePixel = 0
    Main.Active = true
    Main.Draggable = true
    Main.Parent = ScreenGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 48)
    Header.BackgroundColor3 = theme.Bg
    Header.BorderSizePixel = 0
    Header.Parent = Main
    Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 14)

    local HLogo = Instance.new("TextLabel")
    HLogo.Size = UDim2.new(1, -20, 1, 0)
    HLogo.Position = UDim2.new(0, 12, 0, 0)
    HLogo.BackgroundTransparency = 1
    HLogo.Text = HUB_NAME
    HLogo.TextColor3 = theme.Accent
    HLogo.Font = Enum.Font.GothamBold
    HLogo.TextSize = 20
    HLogo.TextXAlignment = Enum.TextXAlignment.Left
    HLogo.Parent = Header

    -- triple tap / F9
    local tapCount, lastTap = 0, 0
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            local now = tick()
            if now - lastTap < 0.85 then tapCount += 1 else tapCount = 1 end
            lastTap = now
            if tapCount >= 3 then
                tapCount = 0
                MH_print("report: " .. getLogText())
                doCopy(getLogText())
            end
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == Enum.KeyCode.F9 then
            MH_print("report: " .. getLogText())
            doCopy(getLogText())
        end
    end)

    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, 130, 1, -58)
    Sidebar.Position = UDim2.new(0, 8, 0, 54)
    Sidebar.BackgroundColor3 = theme.Bg
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = Main
    Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
    local SList = Instance.new("UIListLayout")
    SList.Padding = UDim.new(0, 4)
    SList.Parent = Sidebar
    local SPad = Instance.new("UIPadding")
    SPad.PaddingTop = UDim.new(0, 6)
    SPad.PaddingLeft = UDim.new(0, 5)
    SPad.PaddingRight = UDim.new(0, 5)
    SPad.Parent = Sidebar

    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -150, 1, -58)
    Content.Position = UDim2.new(0, 145, 0, 54)
    Content.BackgroundColor3 = theme.Bg
    Content.BorderSizePixel = 0
    Content.ClipsDescendants = true
    Content.Parent = Main
    Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 10)

    local Scroll = Instance.new("ScrollingFrame")
    Scroll.Size = UDim2.new(1, 0, 1, 0)
    Scroll.BackgroundTransparency = 1
    Scroll.ScrollBarThickness = 3
    Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Scroll.Parent = Content
    local SL = Instance.new("UIListLayout")
    SL.Padding = UDim.new(0, 6)
    SL.Parent = Scroll
    local SP = Instance.new("UIPadding")
    SP.PaddingTop = UDim.new(0, 8)
    SP.PaddingLeft = UDim.new(0, 8)
    SP.PaddingRight = UDim.new(0, 8)
    SP.PaddingBottom = UDim.new(0, 8)
    SP.Parent = Scroll

    local function Clear()
        for _, c in ipairs(Scroll:GetChildren()) do
            if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
        end
    end

    local function MakeToggle(txt, state, cb)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 36)
        row.BackgroundColor3 = theme.Main
        row.BorderSizePixel = 0
        row.Parent = Scroll
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -60, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = txt
        lbl.TextColor3 = Color3.fromRGB(220, 220, 230)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 46, 0, 22)
        btn.Position = UDim2.new(1, -52, 0.5, -11)
        btn.BackgroundColor3 = state and theme.Accent or Color3.fromRGB(50, 50, 60)
        btn.BorderSizePixel = 0
        btn.Text = state and "ON" or "OFF"
        btn.TextColor3 = Color3.new(1,1,1)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        btn.MouseButton1Click:Connect(function()
            state = not state
            btn.Text = state and "ON" or "OFF"
            btn.BackgroundColor3 = state and theme.Accent or Color3.fromRGB(50, 50, 60)
            cb(state)
            SaveConfig()
        end)
    end

    local function MakeBtn(txt, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 32)
        b.BackgroundColor3 = theme.Accent
        b.BorderSizePixel = 0
        b.Text = txt
        b.TextColor3 = Color3.new(1,1,1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.Parent = Scroll
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(cb)
    end

    local function makePlayerList(interval, onSelect)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(1, 0, 0, 140)
        box.BackgroundColor3 = theme.Main
        box.BorderSizePixel = 0
        box.Parent = Scroll
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

        local sel = Instance.new("TextLabel")
        sel.Size = UDim2.new(1, -8, 0, 16)
        sel.Position = UDim2.new(0, 6, 0, 3)
        sel.BackgroundTransparency = 1
        sel.Text = T("Selected") .. ": —"
        sel.TextColor3 = Color3.fromRGB(150, 220, 150)
        sel.Font = Enum.Font.GothamBold
        sel.TextSize = 11
        sel.TextXAlignment = Enum.TextXAlignment.Left
        sel.Parent = box

        local sc = Instance.new("ScrollingFrame")
        sc.Size = UDim2.new(1, -6, 1, -22)
        sc.Position = UDim2.new(0, 3, 0, 20)
        sc.BackgroundTransparency = 1
        sc.ScrollBarThickness = 3
        sc.Parent = box
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 2)
        lay.Parent = sc

        local function refresh()
            for _, c in ipairs(sc:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(1, -4, 0, 18)
                    b.BackgroundColor3 = (selectedTarget == p) and theme.Accent or Color3.fromRGB(28, 28, 38)
                    b.BorderSizePixel = 0
                    b.Text = "  " .. p.Name
                    b.TextColor3 = Color3.fromRGB(220, 220, 230)
                    b.Font = Enum.Font.Gotham
                    b.TextSize = 12
                    b.TextXAlignment = Enum.TextXAlignment.Left
                    b.Parent = sc
                    b.MouseButton1Click:Connect(function()
                        selectedTarget = p
                        sel.Text = T("Selected") .. ": " .. p.Name
                        if onSelect then onSelect(p) end
                        refresh()
                    end)
                end
            end
            sc.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 4)
        end
        refresh()
        task.spawn(function()
            while box.Parent do
                task.wait(interval)
                if box.Parent then refresh() end
            end
        end)
        Players.PlayerAdded:Connect(function() task.wait(0.3) refresh() end)
        Players.PlayerRemoving:Connect(function(p)
            if selectedTarget == p then selectedTarget = nil sel.Text = T("Selected") .. ": —" end
            refresh()
        end)
    end

    local tabBtns = {}
    local function Switch(name)
        for n, b in pairs(tabBtns) do
            b.BackgroundColor3 = (n == name) and theme.Accent or theme.Main
        end
        Clear()
        if name == "Global" then
            MakeToggle(T("Speed"), false, function(s) ApplySpeed(s and 28 or CONFIG.Speed) end)
            MakeToggle(T("Noclip"), CONFIG.Noclip, function(s) CONFIG.Noclip = s ToggleNoclip(s) end)
            MakeToggle(T("Fullbright"), CONFIG.Fullbright, function(s)
                CONFIG.Fullbright = s
                if s then
                    Lighting.Brightness = 3
                    Lighting.Ambient = Color3.new(1,1,1)
                end
            end)
            MakeToggle(T("AntiAfk"), CONFIG.AntiAfk, function(s) CONFIG.AntiAfk = s end)
            MakeToggle(T("AntiFling"), CONFIG.AntiFling, function(s) CONFIG.AntiFling = s end)
            MakeToggle(T("KillAura"), CONFIG.KillAura, function(s) CONFIG.KillAura = s end)
            MakeToggle(T("AutoFarm"), CONFIG.AutoFarm, function(s) CONFIG.AutoFarm = s end)
            MakeToggle(T("AntiStomp"), CONFIG.AntiStomp, function(s) CONFIG.AntiStomp = s end)
            MakeToggle(T("Fly"), CONFIG.Fly, function(s) CONFIG.Fly = s end)
            MakeToggle(T("InfJump"), CONFIG.InfiniteJump, function(s) CONFIG.InfiniteJump = s end)
            makePlayerList(300)
            MakeBtn(T("TP") .. " selected", function()
                if selectedTarget then tpTo(selectedTarget) end
            end)
        elseif name == "Troll" then
            makePlayerList(180)
            MakeBtn(T("Fling") .. " selected", function()
                if selectedTarget then startFling(selectedTarget) end
            end)
            MakeBtn(T("Stop"), function() activeFling = false end)
            MakeToggle(T("Invis"), invisState, function(s) setInvis(s) end)
            local el = Instance.new("TextLabel")
            el.Size = UDim2.new(1, 0, 0, 16)
            el.BackgroundTransparency = 1
            el.Text = T("Emotes")
            el.TextColor3 = Color3.fromRGB(200, 200, 220)
            el.Font = Enum.Font.GothamBold
            el.TextSize = 12
            el.TextXAlignment = Enum.TextXAlignment.Left
            el.Parent = Scroll
            for _, e in ipairs(EMOTES) do
                MakeBtn(e.name, function() playEmote(e.id) end)
            end
        elseif name == "Sheriff" then
            MakeToggle(T("Crosshair"), CONFIG.Crosshair, function(s)
                CONFIG.Crosshair = s
                if crosshair then crosshair.Visible = s end
            end)
            MakeToggle("Aimbot", CONFIG.SheriffAimbot, function(s) CONFIG.SheriffAimbot = s end)
            MakeToggle("Silent Aim", CONFIG.SilentAim, function(s) CONFIG.SilentAim = s end)
            MakeToggle("AimLock", CONFIG.Aimlock, function(s) CONFIG.Aimlock = s end)
        elseif name == "Settings" then
            MakeToggle(T("autoCopy"), autoCopyEnabled, function(s)
                autoCopyEnabled = s
                CONFIG.AutoCopy = s
            end)
            MakeBtn(T("Save"), function() SaveConfig() MH_print("saved") end)
            MakeBtn(T("Copy") .. " log", function() doCopy(getLogText()) end)
            MakeBtn(T("ClearLog"), function()
                logBuffer = {}
                MH_print("log cleared")
            end)
        elseif name == "Language" then
            MakeBtn("Русский", function()
                CONFIG.Lang = "Russia"
                SaveConfig()
                Main:Destroy()
                BuildMainMenu()
            end)
            MakeBtn("English", function()
                CONFIG.Lang = "English"
                SaveConfig()
                Main:Destroy()
                BuildMainMenu()
            end)
        end
    end

    local function MakeTab(txt, name)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 28)
        b.BackgroundColor3 = theme.Main
        b.BorderSizePixel = 0
        b.Text = txt
        b.TextColor3 = Color3.fromRGB(220, 220, 230)
        b.Font = Enum.Font.Gotham
        b.TextSize = 12
        b.Parent = Sidebar
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        tabBtns[name] = b
        b.MouseButton1Click:Connect(function() Switch(name) end)
    end

    MakeTab(T("Global"), "Global")
    MakeTab(T("Troll"), "Troll")
    MakeTab(T("Sheriff"), "Sheriff")
    MakeTab(T("Settings"), "Settings")
    MakeTab(T("Language"), "Language")

    Switch("Global")

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 44, 0, 44)
    toggle.Position = UDim2.new(0, 12, 0.5, -22)
    toggle.BackgroundColor3 = theme.Main
    toggle.BorderSizePixel = 0
    toggle.Text = "MH"
    toggle.TextColor3 = theme.Accent
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 14
    toggle.Parent = ScreenGui
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 9)
    local vis = true
    toggle.MouseButton1Click:Connect(function()
        vis = not vis
        Main.Visible = vis
    end)

    MH_print("MurderHub loaded")
end

-- Start
task.spawn(function()
    task.wait(LOAD_TIME + 0.8)
    if CONFIG.Key == KEY_CORRECT then
        BuildMainMenu()
    else
        BuildKeyMenu()
    end
end)
