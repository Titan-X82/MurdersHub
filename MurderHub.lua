-- MurderHub v2: локальная тестовая консоль + утилиты для Roblox Studio / тестовых серверов
-- Ключевые слова Luau: русская локаль (если/то/иначе/конец/и/или/не/ноль/истина/ложь)
-- Имена переменных: кириллица. Английские ключевые слова (local/function/return) — как в Luau.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local игрок = Players.LocalPlayer
local playerGui = игрок:WaitForChild("PlayerGui")

local существующая = playerGui:FindFirstChild("MurderHub")
если существующая то существующая:Destroy() конец

-- ============================================================
-- 0. ХРАНИЛИЩЕ СОСТОЯНИЯ (автосохранение)
-- ============================================================
local настройки = {
    невидимка = false,
    прицел = false,
    эмоция = "нет",
    флингЦель = nil,
    автоФлинг = false,
    режимПоиска = "en", -- "en" | "ru"
}

local function получитьСтрокуСохранения()
    local части = {}
    for ключ, значение in pairs(настройки) do
        если тип(значение) == "boolean" то
            table.insert(части, ключ .. "=" .. (значение и "1" или "0"))
        иначе
            table.insert(части, ключ .. "=" .. tostring(значение))
        конец
    конец
    return table.concat(части, ";")
end

local function сохранить()
    если plugin and plugin.SetSetting то
        pcall(function() plugin:SetSetting("MurderHub", получитьСтрокуСохранения()) конец)
    end
end

local function загрузить()
    если plugin and plugin.GetSetting то
        local ок, строка = pcall(function() return plugin:GetSetting("MurderHub") конец)
        если ок and type(строка) == "string" and строка ~= "" то
            for пара in строка:gmatch("[^;]+") do
                local ключ, значение = пара:match("^(.-)=(.*)$")
                если ключ and значение then
                    если значение == "1" then настройки[ключ] = true
                    elseif значение == "0" then настройки[ключ] = false
                    else настройки[ключ] = значение конец
                конец
            конец
        конец
    конец
end

загрузить()

-- ============================================================
-- 1. КОРНЕВОЙ GUI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MurderHub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local рамка = Instance.new("Frame")
рамка.Name = "Консоль"
рамка.Size = UDim2.fromOffset(720, 520)
рамка.Position = UDim2.fromScale(0.5, 0.5)
рамка.AnchorPoint = Vector2.new(0.5, 0.5)
рамка.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
рамка.BorderSizePixel = 0
рамка.Active = true
рамка.Parent = screenGui

local угол = Instance.new("UICorner")
угол.CornerRadius = UDim.new(0, 10)
угол.Parent = рамка

local заглавие = Instance.new("TextLabel")
заглавие.Size = UDim2.new(1, -20, 0, 40)
заглавие.Position = UDim2.fromOffset(10, 0)
заглавие.BackgroundTransparency = 1
заглавие.Font = Enum.Font.GothamBold
заглавие.TextSize = 18
заглавие.TextColor3 = Color3.fromRGB(245, 245, 250)
заглавие.Text = "MurderHub"
заглавие.TextXAlignment = Enum.TextXAlignment.Left
заглавие.Parent = рамка

-- ============================================================
-- 2. ВКЛАДКИ
-- ============================================================
local вкладки = { "Консоль", "Игроки", "Троллинг", "Настройки" }
local кнопкиВкладок = {}
local контейнер = Instance.new("Frame")
контейнер.Size = UDim2.new(1, -20, 1, -100)
контейнер.Position = UDim2.fromOffset(10, 46)
контейнер.BackgroundTransparency = 1
контейнер.Parent = рамка

local текущаяВкладка = "Консоль"
local панели = {}

for i, имя in ipairs(вкладки) do
    local кнопка = Instance.new("TextButton")
    кнопка.Size = UDim2.fromOffset(110, 28)
    кнопка.Position = UDim2.fromOffset((i - 1) * 114, 0)
    кнопка.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    кнопка.BorderSizePixel = 0
    кнопка.Font = Enum.Font.GothamBold
    кнопка.TextSize = 13
    кнопка.TextColor3 = Color3.fromRGB(230, 230, 235)
    кнопка.Text = имя
    кнопка.Parent = контейнер
    local к = Instance.new("UICorner")
    к.CornerRadius = UDim.new(0, 6)
    к.Parent = кнопка
    кнопкиВкладок[имя] = кнопка

    local панель = Instance.new("Frame")
    панель.Size = UDim2.new(1, 0, 1, -34)
    панель.Position = UDim2.fromOffset(0, 34)
    панель.BackgroundTransparency = 1
    панель.Visible = (имя == "Консоль")
    панель.Parent = контейнер
    панели[имя] = панель

    кнопка.Activated:Connect(function()
        for н, п in pairs(панели) do п.Visible = (н == имя) конец
        текущаяВкладка = имя
        for н, кн in pairs(кнопкиВкладок) do
            кн.BackgroundColor3 = (н == имя) and Color3.fromRGB(90, 74, 235) or Color3.fromRGB(50, 50, 58)
        конец
    конец)
end
кнопкиВкладок["Консоль"].BackgroundColor3 = Color3.fromRGB(90, 74, 235)

-- ============================================================
-- 3. ВКЛАДКА "КОНСОЛЬ" (поиск функций + редактор)
-- ============================================================
local панельКонсоли = панели["Консоль"]

local строкаПоиска = Instance.new("TextBox")
строкаПоиска.Size = UDim2.new(1, 0, 0, 28)
строкаПоиска.Position = UDim2.fromOffset(0, 0)
строкаПоиска.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
строкаПоиска.BorderSizePixel = 0
строкаПоиска.Font = Enum.Font.Gotham
строкаПоиска.TextSize = 13
строкаПоиска.TextColor3 = Color3.fromRGB(220, 220, 225)
строкаПоиска.PlaceholderText = "Поиск функций (Enter)..."
строкаПоиска.Text = ""
строкаПоиска.Parent = панельКонсоли
local уПоиска = Instance.new("UICorner")
уПоиска.CornerRadius = UDim.new(0, 6)
уПоиска.Parent = строкаПоиска

local списокФункций = Instance.new("ScrollingFrame")
списокФункций.Size = UDim2.new(1, 0, 0, 110)
списокФункций.Position = UDim2.fromOffset(0, 32)
списокФункций.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
списокФункций.BorderSizePixel = 0
списокФункций.ScrollBarThickness = 4
списокФункций.Parent = панельКонсоли
local уСписка = Instance.new("UICorner")
уСписка.CornerRadius = UDim.new(0, 6)
уСписка.Parent = списокФункций

local разметкаФункций = Instance.new("UIListLayout")
разметкаФункций.Padding = UDim.new(0, 2)
разметкаФункций.Parent = списокФункций

local фонРедактора = Instance.new("Frame")
фонРедактора.Size = UDim2.new(1, 0, 1, -180)
фонРедактора.Position = UDim2.fromOffset(0, 146)
фонРедактора.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
фонРедактора.BorderSizePixel = 0
фонРедактора.Parent = панельКонсоли
local уРедактора = Instance.new("UICorner")
уРедактора.CornerRadius = UDim.new(0, 8)
уРедактора.Parent = фонРедактора

local редактор = Instance.new("TextBox")
редактор.Size = UDim2.new(1, -16, 1, -16)
редактор.Position = UDim2.fromOffset(8, 8)
редактор.BackgroundTransparency = 1
редактор.ClearTextOnFocus = false
редактор.MultiLine = true
редактор.Font = Enum.Font.Code
редактор.TextSize = 13
редактор.TextColor3 = Color3.fromRGB(220, 220, 225)
редактор.TextXAlignment = Enum.TextXAlignment.Left
редактор.TextYAlignment = Enum.TextYAlignment.Top
редактор.TextWrapped = false
редактор.PlaceholderText = 'print("Hello, Roblox!")'
редактор.Text = ""
редактор.Parent = фонРедактора

local кнопкаЗапуск = Instance.new("TextButton")
кнопкаЗапуск.Size = UDim2.fromOffset(96, 30)
кнопкаЗапуск.Position = UDim2.new(1, -100, 0, 0)
кнопкаЗапуск.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
кнопкаЗапуск.BorderSizePixel = 0
кнопкаЗапуск.Font = Enum.Font.GothamBold
кнопкаЗапуск.TextSize = 13
кнопкаЗапуск.TextColor3 = Color3.fromRGB(255, 255, 255)
кнопкаЗапуск.Text = "Run"
кнопкаЗапуск.Parent = панельКонсоли
local уЗапуска = Instance.new("UICorner")
уЗапуска.CornerRadius = UDim.new(0, 6)
уЗапуска.Parent = кнопкаЗапуск

local кнопкаОчистка = Instance.new("TextButton")
кнопкаОчистка.Size = UDim2.fromOffset(90, 30)
кнопкаОчистка.Position = UDim2.new(1, -196, 0, 0)
кнопкаОчистка.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
кнопкаОчистка.BorderSizePixel = 0
кнопкаОчистка.Font = Enum.Font.GothamBold
кнопкаОчистка.TextSize = 13
кнопкаОчистка.TextColor3 = Color3.fromRGB(255, 255, 255)
кнопкаОчистка.Text = "Clear"
кнопкаОчистка.Parent = панельКонсоли
local уОчистки = Instance.new("UICorner")
уОчистки.CornerRadius = UDim.new(0, 6)
уОчистки.Parent = кнопкаОчистка

local переключательЯзыка = Instance.new("TextButton")
переключательЯзыка.Size = UDim2.fromOffset(70, 28)
переключательЯзыка.Position = UDim2.new(1, -70, 0, 0)
переключательЯзыка.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
переключательЯзыка.BorderSizePixel = 0
переключательЯзыка.Font = Enum.Font.GothamBold
переключательЯзыка.TextSize = 12
переключательЯзыка.TextColor3 = Color3.fromRGB(255, 255, 255)
переключательЯзыка.Text = "EN"
переключательЯзыка.Parent = панельКонсоли
local уЯзыка = Instance.new("UICorner")
уЯзыка.CornerRadius = UDim.new(0, 6)
уЯзыка.Parent = переключательЯзыка

переключательЯзыка.Text = (настройки.режимПоиска == "ru") and "RU" or "EN"

переключательЯзыка.Activated:Connect(function()
    настройки.режимПоиска = (настройки.режимПоиска == "ru") and "en" or "ru"
    переключательЯзыка.Text = (настройки.режимПоиска == "ru") and "RU" or "EN"
    сохранить()
конец)

-- база функций (как пример; дополняй своими)
local базаФункций = {
    { en = "print", ru = "печать" },
    { en = "warn", ru = "предупредить" },
    { en = "loadstring", ru = "загрузитьстроку" },
    { en = "Destroy", ru = "уничтожить" },
    { en = "Teleport", ru = "телепорт" },
    { en = "Fling", ru = "швырнуть" },
    { en = "Invisible", ru = "невидимость" },
    { en = "Emote", ru = "эмоция" },
}

local function отрисоватьФункции(фильтр)
    for _, дочерний in ipairs(списокФункций:GetChildren()) do
        если дочерний:IsA("TextButton") then дочерний:Destroy() конец
    конец
    local режим = настройки.режимПоиска
    for _, функция in ipairs(базаФункций) do
        local имя = (режим == "ru") and функция.ru or функция.en
        local альт = (режим == "ru") and функция.en or функция.ru
        если фильтр == "" или имя:lower():find(фильтр:lower(), 1, true) or альт:lower():find(фильтр:lower(), 1, true) then
            local кнопка = Instance.new("TextButton")
            кнопка.Size = UDim2.new(1, -8, 0, 24)
            кнопка.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
            кнопка.BorderSizePixel = 0
            кнопка.Font = Enum.Font.Code
            кнопка.TextSize = 13
            кнопка.TextColor3 = Color3.fromRGB(210, 210, 220)
            кнопка.Text = имя
            кнопка.TextXAlignment = Enum.TextXAlignment.Left
            кнопка.Parent = списокФункций
            кнопка.Activated:Connect(function()
                редактор.Text = редактор.Text .. "\n" .. имя .. "()"
            конец)
        конец
    конец
    списокФункций.CanvasSize = UDim2.new(0, 0, 0, разметкаФункций.AbsoluteContentSize.Y + 4)
конец

отрисоватьФункции("")

строкаПоиска.FocusLost:Connect(function(вводEnter)
    если вводEnter then
        отрисоватьФункции(строкаПоиска.Text)
    конец
конец)

кнопкаОчистка.Activated:Connect(function()
    редактор.Text = ""
конец)

кнопкаЗапуск.Activated:Connect(function()
    local исходник = редактор.Text
    если исходник == "" then return конец
    если not loadstring then
        warn("loadstring недоступна")
        return
    конец
    local чанк, ошибкаКомпиляции = loadstring(исходник)
    если not чанк then
        warn("Ошибка компиляции: " .. tostring(ошибкаКомпиляции))
        return
    конец
    local ок, ошибкаВыполнения = xpcall(чанк, function(ошибка)
        return debug.traceback(tostring(ошибка))
    конец)
    если not ок then
        warn("Ошибка выполнения: " .. tostring(ошибкаВыполнения))
    конец
конец)

-- ============================================================
-- 4. ОБЩИЙ ХЕЛПЕР: СПИСОК ИГРОКОВ + АВТООБНОВЛЕНИЕ
-- ============================================================
local function создатьСписокИгроков(родитель, позиция, размер, интервалОбновления, наКлик)
    local контейнерСписка = Instance.new("Frame")
    контейнерСписка.Size = размер
    контейнерСписка.Position = позиция
    контейнерСписка.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
    контейнерСписка.BorderSizePixel = 0
    контейнерСписка.Parent = родитель
    local у = Instance.new("UICorner")
    у.CornerRadius = UDim.new(0, 6)
    у.Parent = контейнерСписка

    local скролл = Instance.new("ScrollingFrame")
    скролл.Size = UDim2.new(1, -8, 1, -8)
    скролл.Position = UDim2.fromOffset(4, 4)
    скролл.BackgroundTransparency = 1
    скролл.BorderSizePixel = 0
    скролл.ScrollBarThickness = 4
    скролл.Parent = контейнерСписка

    local разметка = Instance.new("UIListLayout")
    разметка.Padding = UDim.new(0, 2)
    разметка.Parent = скролл

    local function обновить()
        for _, дочерний in ipairs(скролл:GetChildren()) do
            если дочерний:IsA("TextButton") then дочерний:Destroy() конец
        конец
        for _, цель in ipairs(Players:GetPlayers()) do
            если цель ~= игрок then
                local кнопка = Instance.new("TextButton")
                кнопка.Size = UDim2.new(1, -4, 0, 24)
                кнопка.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
                кнопка.BorderSizePixel = 0
                кнопка.Font = Enum.Font.Gotham
                кнопка.TextSize = 12
                кнопка.TextColor3 = Color3.fromRGB(220, 220, 225)
                кнопка.Text = цель.Name
                кнопка.TextXAlignment = Enum.TextXAlignment.Left
                кнопка.Parent = скролл
                кнопка.Activated:Connect(function()
                    наКлик(цель)
                конец)
            конец
        конец
        скролл.CanvasSize = UDim2.new(0, 0, 0, разметка.AbsoluteContentSize.Y + 4)
    конец

    обновить()
    local соединение = task.spawn(function()
        while контейнерСписка.Parent do
            task.wait(интервалОбновления)
            если not контейнерСписка.Parent then break конец
            обновить()
        конец
    конец)

    return { контейнер = контейнерСписка, обновить = обновить, соединение = соединение }
конец

-- ============================================================
-- 5. ВКЛАДКА "ИГРОКИ" — ТП
-- ============================================================
local панельИгроков = панели["Игроки"]
local подписьИгроков = Instance.new("TextLabel")
подписьИгроков.Size = UDim2.new(1, 0, 0, 22)
подписьИгроков.BackgroundTransparency = 1
подписьИгроков.Font = Enum.Font.GothamBold
подписьИгроков.TextSize = 13
подписьИгроков.TextColor3 = Color3.fromRGB(200, 200, 210)
подписьИгроков.Text = "Игроки (обновление 5 мин). Нажми для ТП:"
подписьИгроков.TextXAlignment = Enum.TextXAlignment.Left
подписьИгроков.Parent = панельИгроков

local function телепортК(цель)
    local персонаж = игрок.Character
    если not персонаж then return конец
    local корень = персонаж:FindFirstChild("HumanoidRootPart")
    local цельКорень = цель.Character and цель.Character:FindFirstChild("HumanoidRootPart")
    если not корень or not цельКорень then return конец
    корень.CFrame = цельКорень.CFrame + Vector3.new(0, 3, 0)
конец

создатьСписокИгроков(панельИгроков, UDim2.fromOffset(0, 26), UDim2.new(1, 0, 1, -26), 300, телепортК)

-- ============================================================
-- 6. ВКЛАДКА "ТРОЛЛИНГ" — флинг, эмоции, невидимка
-- ============================================================
local панельТроллинга = панели["Троллинг"]

local подписьТроллинга = Instance.new("TextLabel")
подписьТроллинга.Size = UDim2.new(1, 0, 0, 22)
подписьТроллинга.BackgroundTransparency = 1
подписьТроллинга.Font = Enum.Font.GothamBold
подписьТроллинга.TextSize = 13
подписьТроллинга.TextColor3 = Color3.fromRGB(200, 200, 210)
подписьТроллинга.Text = "Цель для флинга (обновление 3 мин):"
подписьТроллинга.TextXAlignment = Enum.TextXAlignment.Left
подписьТроллинга.Parent = панельТроллинга

local выбраннаяЦель = nil
local активныйФлинг = false

local function флингЦели(цель)
    если not цель или not цель.Character then return конец
    local корень = цель.Character:FindFirstChild("HumanoidRootPart")
    local голова = цель.Character:FindFirstChild("Head")
    если not корень or not голова then return конец
    local атака = Instance.new("BodyAngularVelocity")
    атака.AngularVelocity = Vector3.new(math.random(-5000, 5000), math.random(-5000, 5000), math.random(-5000, 5000))
    атака.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    атака.Parent = корень
    task.delay(0.5, function()
        если атака and атака.Parent then атака:Destroy() конец
    конец)
конец

local function запуститьАвтоФлинг(цель)
    активныйФлинг = true
    task.spawn(function()
        while активныйФлинг and цель and цель.Parent and цель.Character do
            local корень = цель.Character:FindFirstChild("HumanoidRootPart")
            если корень then
                корень.CFrame = корень.CFrame * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
                корень.Velocity = Vector3.new(math.random(-300, 300), math.random(-50, 300), math.random(-300, 300))
            конец
            task.wait(0.1)
        конец
        активныйФлинг = false
    конец)
конец

local function наКликФлинг(цель)
    выбраннаяЦель = цель
    настройки.флингЦель = цель.Name
    настройки.автоФлинг = true
    сохранить()
    запуститьАвтоФлинг(цель)
конец

создатьСписокИгроков(панельТроллинга, UDim2.fromOffset(0, 26), UDim2.new(0.48, 0, 0.45, 0), 180, наКликФлинг)

local кнопкаСтопФлинг = Instance.new("TextButton")
кнопкаСтопФлинг.Size = UDim2.fromOffset(110, 26)
кнопкаСтопФлинг.Position = UDim2.new(0.48, 4, 0, 26)
кнопкаСтопФлинг.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
кнопкаСтопФлинг.BorderSizePixel = 0
кнопкаСтопФлинг.Font = Enum.Font.GothamBold
кнопкаСтопФлинг.TextSize = 12
кнопкаСтопФлинг.TextColor3 = Color3.fromRGB(255, 255, 255)
кнопкаСтопФлинг.Text = "Стоп флинг"
кнопкаСтопФлинг.Parent = панельТроллинга
local уСтоп = Instance.new("UICorner")
уСтоп.CornerRadius = UDim.new(0, 6)
уСтоп.Parent = кнопкаСтопФлинг

кнопкаСтопФлинг.Activated:Connect(function()
    активныйФлинг = false
    настройки.автоФлинг = false
    сохранить()
конец)

-- Эмоции
local подписьЭмоций = Instance.new("TextLabel")
подписьЭмоций.Size = UDim2.new(0.5, 0, 0, 22)
подписьЭмоций.Position = UDim2.new(0.5, 4, 0, 60)
подписьЭмоций.BackgroundTransparency = 1
подписьЭмоций.Font = Enum.Font.GothamBold
подписьЭмоций.TextSize = 13
подписьЭмоций.TextColor3 = Color3.fromRGB(200, 200, 210)
подписьЭмоций.Text = "Эмоции / баганные / 18+:"
подписьЭмоций.TextXAlignment = Enum.TextXAlignment.Left
подписьЭмоций.Parent = панельТроллинга

local списокЭмоций = Instance.new("ScrollingFrame")
списокЭмоций.Size = UDim2.new(0.5, -4, 0.45, -80)
списокЭмоций.Position = UDim2.new(0.5, 4, 0, 84)
списокЭмоций.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
списокЭмоций.BorderSizePixel = 0
списокЭмоций.ScrollBarThickness = 4
списокЭмоций.Parent = панельТроллинга
local уЭмоций = Instance.new("UICorner")
уЭмоций.CornerRadius = UDim.new(0, 6)
уЭмоций.Parent = списокЭмоций
local разметкаЭмоций = Instance.new("UIListLayout")
разметкаЭмоций.Padding = UDim.new(0, 2)
разметкаЭмоций.Parent = списокЭмоций

local эмоции = {
    { имя = "Пинок", id = "rbxassetid://507766666" },
    { имя = "Танец", id = "rbxassetid://507771019" },
    { имя = "Смех", id = "rbxassetid://507767714" },
    { имя = "Прыжок", id = "rbxassetid://507765644" },
    { имя = "18+ Трахание 1", id = "rbxassetid://507766388" },
    { имя = "18+ Трахание 2", id = "rbxassetid://507770239" },
    { имя = "Баганный флип", id = "rbxassetid://507766666" },
    { имя = "Баганный спин", id = "rbxassetid://507766666" },
}

local function проигратьЭмоцию(цель, название)
    local персонаж = цель.Character
    если not персонаж then return конец
    local гуманоид = персонаж:FindFirstChildOfClass("Humanoid")
    если not гуманоид then return конец
    для _, э in ipairs(эмоции) do
        если э.имя == название then
            local анимация = Instance.new("Animation")
            анимация.AnimationId = э.id
            local трек = гуманоид:LoadAnimation(анимация)
            трек:Play()
            task.delay(3, function() если трек then трек:Stop() конец конец)
            break
        конец
    конец
конец

for _, э in ipairs(эмоции) do
    local кнопка = Instance.new("TextButton")
    кнопка.Size = UDim2.new(1, -4, 0, 24)
    кнопка.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    кнопка.BorderSizePixel = 0
    кнопка.Font = Enum.Font.Gotham
    кнопка.TextSize = 12
    кнопка.TextColor3 = Color3.fromRGB(220, 220, 225)
    кнопка.Text = э.имя
    кнопка.TextXAlignment = Enum.TextXAlignment.Left
    кнопка.Parent = списокЭмоций
    кнопка.Activated:Connect(function()
        настройки.эмоция = э.имя
        сохранить()
        если выбраннаяЦель and выбраннаяЦель.Character then
            проигратьЭмоцию(выбраннаяЦель, э.имя)
        end
    конец)
конец
списокЭмоций.CanvasSize = UDim2.new(0, 0, 0, разметкаЭмоций.AbsoluteContentSize.Y + 4)

-- Невидимость
local кнопкаНевидимка = Instance.new("TextButton")
кнопкаНевидимка.Size = UDim2.fromOffset(140, 26)
кнопкаНевидимка.Position = UDim2.new(0.5, 4, 1, -56)
кнопкаНевидимка.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
кнопкаНевидимка.BorderSizePixel = 0
кнопкаНевидимка.Font = Enum.Font.GothamBold
кнопкаНевидимка.TextSize = 12
кнопкаНевидимка.TextColor3 = Color3.fromRGB(255, 255, 255)
кнопкаНевидимка.Text = "Невидимость: выкл"
кнопкаНевидимка.Parent = панельТроллинга
local уНевидимки = Instance.new("UICorner")
уНевидимки.CornerRadius = UDim.new(0, 6)
уНевидимки.Parent = кнопкаНевидимка

local function установитьНевидимость(вкл)
    настройки.невидимка = вкл
    сохранить()
    local персонаж = игрок.Character
    если персонаж then
        for _, часть in ipairs(персонаж:GetDescendants()) do
            если часть:IsA("BasePart") or часть:IsA("Decal") then
                часть.Transparency = вкл and 1 or 0
            конец
        конец
    конец
    кнопкаНевидимка.Text = "Невидимость: " .. (вкл and "вкл" or "выкл")
конец

кнопкаНевидимка.Activated:Connect(function()
    установитьНевидимость(not настройки.невидимка)
конец)

-- ============================================================
-- 7. ПРИЦЕЛ (шериф) — ретикл из ассета 124717456300998, 2x размер
-- ============================================================
local прицел = Instance.new("ImageLabel")
прицел.Name = "SheriffCrosshair"
прицел.Size = UDim2.fromOffset(128, 128) -- 2x от типового 64
прицел.AnchorPoint = Vector2.new(0.5, 0.5)
прицел.Position = UDim2.fromScale(0.5, 0.5)
прицел.BackgroundTransparency = 1
прицел.Image = "rbxassetid://124717456300998"
прицел.Visible = настройки.прицел
прицел.Parent = screenGui

local функцияОбновленияПрицела
функцияОбновленияПрицела = RunService.RenderStepped:Connect(function()
    прицел.Position = UDim2.fromScale(
        UserInputService:GetMouseLocation().X / Workspace.CurrentCamera.ViewportSize.X,
        UserInputService:GetMouseLocation().Y / Workspace.CurrentCamera.ViewportSize.Y
    )
конец)

local function переключитьПрицел(вкл)
    настройки.прицел = вкл
    прицел.Visible = вкл
    сохранить()
конец

-- ============================================================
-- 8. ВКЛАДКА "НАСТРОЙКИ"
-- ============================================================
local панельНастроек = панели["Настройки"]

local кнопкаПрицел = Instance.new("TextButton")
кнопкаПрицел.Size = UDim2.fromOffset(180, 28)
кнопкаПрицел.Position = UDim2.fromOffset(0, 0)
кнопкаПрицел.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
кнопкаПрицел.BorderSizePixel = 0
кнопкаПрицел.Font = Enum.Font.GothamBold
кнопкаПрицел.TextSize = 13
кнопкаПрицел.TextColor3 = Color3.fromRGB(255, 255, 255)
кнопкаПрицел.Text = "Прицел шерифа: " .. (настройки.прицел and "вкл" or "выкл")
кнопкаПрицел.Parent = панельНастроек
local уПрицела = Instance.new("UICorner")
уПрицела.CornerRadius = UDim.new(0, 6)
уПрицела.Parent = кнопкаПрицел

кнопкаПрицел.Activated:Connect(function()
    переключитьПрицел(not настройки.прицел)
    кнопкаПрицел.Text = "Прицел шерифа: " .. (настройки.прицел and "вкл" or "выкл")
конец)

local кнопкаСохранение = Instance.new("TextButton")
кнопкаСохранение.Size = UDim2.fromOffset(180, 28)
кнопкаСохранение.Position = UDim2.fromOffset(0, 36)
кнопкаСохранение.BackgroundColor3 = Color3.fromRGB(90, 74, 235)
кнопкаСохранение.BorderSizePixel = 0
кнопкаСохранение.Font = Enum.Font.GothamBold
кнопкаСохранение.TextSize = 13
кнопкаСохранение.TextColor3 = Color3.fromRGB(255, 255, 255)
кнопкаСохранение.Text = "Сохранить настройки"
кнопкаСохранение.Parent = панельНастроек
local уСохранения = Instance.new("UICorner")
уСохранения.CornerRadius = UDim.new(0, 6)
уСохранения.Parent = кнопкаСохранение

кнопкаСохранение.Activated:Connect(function() сохранить() конец)

-- Применить сохранённое состояние при старте
если настройки.невидимка then установитьНевидимость(true) конец
если настройки.прицел then переключитьПрицел(true) конец

print("MurderHub v2 загружен")
