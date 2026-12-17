-- MurderHub: local test console for your own Roblox experience
-- This script is intended for Roblox Studio or test servers only.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existing = playerGui:FindFirstChild("MurderHub")
if existing then
    existing:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MurderHub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Console"
frame.Size = UDim2.fromOffset(640, 420)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 42)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.Text = "MurderHub Test Console"
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.new(0, 10, 1, -34)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(160, 160, 170)
status.Text = "Ready"
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local editorBackground = Instance.new("Frame")
editorBackground.Name = "EditorBackground"
editorBackground.Size = UDim2.new(1, -20, 1, -112)
editorBackground.Position = UDim2.fromOffset(10, 48)
editorBackground.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
editorBackground.BorderSizePixel = 0
editorBackground.Parent = frame

local editorCorner = Instance.new("UICorner")
editorCorner.CornerRadius = UDim.new(0, 8)
editorCorner.Parent = editorBackground

local editor = Instance.new("TextBox")
editor.Name = "CodeEditor"
editor.Size = UDim2.new(1, -16, 1, -16)
editor.Position = UDim2.fromOffset(8, 8)
editor.BackgroundTransparency = 1
editor.ClearTextOnFocus = false
editor.MultiLine = true
editor.Font = Enum.Font.Code
editor.TextSize = 14
editor.TextColor3 = Color3.fromRGB(220, 220, 225)
editor.TextXAlignment = Enum.TextXAlignment.Left
editor.TextYAlignment = Enum.TextYAlignment.Top
editor.TextWrapped = false
editor.PlaceholderText = "print(\"Hello, Roblox!\")"
editor.Text = ""
editor.Parent = editorBackground

local runButton = Instance.new("TextButton")
runButton.Name = "Run"
runButton.Size = UDim2.fromOffset(96, 34)
runButton.Position = UDim2.new(1, -106, 1, -80)
runButton.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
runButton.BorderSizePixel = 0
runButton.Font = Enum.Font.GothamBold
runButton.TextSize = 14
runButton.TextColor3 = Color3.fromRGB(255, 255, 255)
runButton.Text = "Run"
runButton.Parent = frame

local runCorner = Instance.new("UICorner")
runCorner.CornerRadius = UDim.new(0, 8)
runCorner.Parent = runButton

local clearButton = Instance.new("TextButton")
clearButton.Name = "Clear"
clearButton.Size = UDim2.fromOffset(96, 34)
clearButton.Position = UDim2.new(1, -212, 1, -80)
clearButton.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
clearButton.BorderSizePixel = 0
clearButton.Font = Enum.Font.GothamBold
clearButton.TextSize = 14
clearButton.TextColor3 = Color3.fromRGB(255, 255, 255)
clearButton.Text = "Clear"
clearButton.Parent = frame

local clearCorner = Instance.new("UICorner")
clearCorner.CornerRadius = UDim.new(0, 8)
clearCorner.Parent = clearButton

clearButton.Activated:Connect(function()
    editor.Text = ""
    status.Text = "Cleared"
end)

runButton.Activated:Connect(function()
    local source = editor.Text
    if source == "" then
        status.Text = "No code to run"
        return
    end

    if not loadstring then
        status.Text = "loadstring is unavailable in this environment"
        return
    end

    local chunk, compileError = loadstring(source)
    if not chunk then
        status.Text = "Compile error: " .. tostring(compileError)
        return
    end

    local ok, runError = xpcall(chunk, debug.traceback)
    if ok then
        status.Text = "Executed successfully"
    else
        status.Text = "Runtime error: " .. tostring(runError)
    end
end)

print("MurderHub Test Console loaded")
