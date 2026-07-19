-- DOORS HUB [ULTIMATE FLAT EDITION - V5]
-- Исправлен скролл (ручной расчет размера), компактный размер, ESP рычага.
-- Добавлено: ESP Фигуры (50, 100) и ESP Щитков (100).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local guiParent = (gethui and gethui()) or CoreGui

-- [ГЛОБАЛЬНЫЕ НАСТРОЙКИ]
getgenv().DoorsFlatHub = {
    ESP_Players = false,
    ESP_Doors = false,
    ESP_Keys = false,
    ESP_Lever = false,
    ESP_Books = false,
    ESP_Figure = false,    -- Новая функция: ESP Фигуры
    ESP_Breakers = false,  -- Новая функция: ESP Щитков
    Notify_Monsters = false,
    NightVision = false,
    PotatoMode = false,
    SpeedValue = 16
}

-- [ИСПРАВЛЕННЫЙ РЕЖИМ КАРТОШКИ]
local function ApplyPotatoEffect(obj)
    if not getgenv().DoorsFlatHub.PotatoMode then return end
    if obj:IsA("Texture") or obj:IsA("Decal") then
        obj:Destroy()
    elseif obj:IsA("BasePart") then
        obj.Material = Enum.Material.Plastic
    end
end

local function SetPotatoMode()
    for _, obj in pairs(Workspace:GetDescendants()) do
        ApplyPotatoEffect(obj)
    end
end

-- Автоматическое применение к новым объектам
Workspace.DescendantAdded:Connect(ApplyPotatoEffect)

-- Кэш для ESP
local espCache = {}
local function ClearAllESP()
    for obj, hl in pairs(espCache) do
        if hl and hl.Parent then hl:Destroy() end
    end
    table.clear(espCache)
end

-- [СОЗДАНИЕ ИНТЕРФЕЙСА]
if guiParent:FindFirstChild("DoorsFlatGUI") then 
    guiParent.DoorsFlatGUI:Destroy() 
    ClearAllESP()
end

local Screen = Instance.new("ScreenGui", guiParent)
Screen.Name = "DoorsFlatGUI"
Screen.ResetOnSpawn = false

-- Главный фрейм (Сделал компактнее - высота 330 вместо 420)
local MainFrame = Instance.new("Frame", Screen)
MainFrame.Size = UDim2.new(0, 260, 0, 330)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -165)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(50, 50, 50)
MainFrame.Active = true

-- Заголовок (Зона для ПЕРЕТАСКИВАНИЯ окна)
local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TopBar.BorderSizePixel = 0

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "DOORS PRO"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local MinBtn = Instance.new("TextButton", TopBar)
MinBtn.Size = UDim2.new(0, 40, 1, 0)
MinBtn.Position = UDim2.new(1, -40, 0, 0)
MinBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
MinBtn.BorderSizePixel = 0
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18

-- Кастомное плавное перетаскивание (только за TopBar)
local dragging, dragInput, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Контейнер для скролла
local ContentFrame = Instance.new("Frame", MainFrame)
ContentFrame.Size = UDim2.new(1, 0, 1, -35)
ContentFrame.Position = UDim2.new(0, 0, 0, 35)
ContentFrame.BackgroundTransparency = 1

-- СКРОЛЛИНГ (Зона для пролистывания)
local Scroll = Instance.new("ScrollingFrame", ContentFrame)
Scroll.Size = UDim2.new(1, -10, 1, -10)
Scroll.Position = UDim2.new(0, 5, 0, 5)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 6
Scroll.ScrollBarImageColor3 = Color3.fromRGB(150, 150, 150)
Scroll.BorderSizePixel = 0
Scroll.Active = true

local ListLayout = Instance.new("UIListLayout", Scroll)
ListLayout.Padding = UDim.new(0, 8)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Железный фикс скролла (Рассчитывает высоту всех кнопок)
local function UpdateScrollSize()
    Scroll.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 15)
end
ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateScrollSize)

-- Кастомная панель предупреждения (Монстры)
local WarnPanel = Instance.new("TextLabel", Screen)
WarnPanel.Size = UDim2.new(0, 300, 0, 50)
WarnPanel.Position = UDim2.new(0.5, -150, 0, 20)
WarnPanel.BackgroundColor3 = Color3.fromRGB(220, 20, 20)
WarnPanel.BorderSizePixel = 2
WarnPanel.BorderColor3 = Color3.fromRGB(0, 0, 0)
WarnPanel.TextColor3 = Color3.fromRGB(255, 255, 255)
WarnPanel.Font = Enum.Font.GothamBold
WarnPanel.TextSize = 16
WarnPanel.Visible = false

-- Логика сворачивания
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    ContentFrame.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 260, 0, 35) or UDim2.new(0, 260, 0, 330)
    MinBtn.Text = minimized and "+" or "-"
    MinBtn.BackgroundColor3 = minimized and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
end)

-- Функции создания UI
local function CreateToggle(text, configKey)
    local Btn = Instance.new("TextButton", Scroll)
    Btn.Size = UDim2.new(1, -10, 0, 35)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Btn.BorderSizePixel = 1
    Btn.BorderColor3 = Color3.fromRGB(60, 60, 60)
    Btn.Text = text .. ": ВЫКЛ"
    Btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 13
    
    Btn.MouseButton1Click:Connect(function()
        getgenv().DoorsFlatHub[configKey] = not getgenv().DoorsFlatHub[configKey]
        local state = getgenv().DoorsFlatHub[configKey]
        Btn.BackgroundColor3 = state and Color3.fromRGB(46, 139, 87) or Color3.fromRGB(35, 35, 35)
        Btn.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        Btn.Text = text .. (state and ": ВКЛ" or ": ВЫКЛ")
        
        if configKey == "PotatoMode" and state then
            SetPotatoMode()
        end
    end)
end

local function CreateSlider(text, min, max)
    local Container = Instance.new("Frame", Scroll)
    Container.Size = UDim2.new(1, -10, 0, 50)
    Container.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Container.BorderSizePixel = 1
    Container.BorderColor3 = Color3.fromRGB(60, 60, 60)
    
    local Label = Instance.new("TextLabel", Container)
    Label.Size = UDim2.new(1, -10, 0, 20)
    Label.Position = UDim2.new(0, 5, 0, 5)
    Label.BackgroundTransparency = 1
    Label.Text = text .. ": " .. min
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local SliderBG = Instance.new("Frame", Container)
    SliderBG.Size = UDim2.new(1, -20, 0, 6)
    SliderBG.Position = UDim2.new(0, 10, 0, 35)
    SliderBG.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    SliderBG.BorderSizePixel = 0
    
    local Fill = Instance.new("Frame", SliderBG)
    Fill.Size = UDim2.new(0, 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(46, 139, 87)
    Fill.BorderSizePixel = 0
    
    local Knob = Instance.new("TextButton", SliderBG)
    Knob.Size = UDim2.new(0, 14, 0, 20)
    Knob.Position = UDim2.new(0, -7, 0.5, -10)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.BorderSizePixel = 0
    Knob.Text = ""
    
    local dragSlider = false
    
    local function UpdateSliderPos(input)
        local pos = math.clamp(input.Position.X - SliderBG.AbsolutePosition.X, 0, SliderBG.AbsoluteSize.X)
        local percent = pos / SliderBG.AbsoluteSize.X
        local value = math.floor(min + ((max - min) * percent))
        
        Fill.Size = UDim2.new(percent, 0, 1, 0)
        Knob.Position = UDim2.new(percent, -7, 0.5, -10)
        Label.Text = text .. ": " .. value
        getgenv().DoorsFlatHub.SpeedValue = value
    end
    
    Knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragSlider = true end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragSlider = false end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateSliderPos(input)
        end
    end)
end

-- Добавление элементов (Скролл обновится автоматически)
CreateToggle("ESP Игроки", "ESP_Players")
CreateToggle("ESP Двери", "ESP_Doors")
CreateToggle("ESP Ключи", "ESP_Keys")
CreateToggle("ESP Рычаг (Подвал)", "ESP_Lever")
CreateToggle("ESP Книги (Ур. 50)", "ESP_Books")
CreateToggle("ESP Фигура", "ESP_Figure")           
CreateToggle("ESP Щитки (Ур. 100)", "ESP_Breakers") 
CreateToggle("Режим картошки", "PotatoMode")
CreateToggle("Уведомление (Монстры)", "Notify_Monsters")
CreateToggle("Ночное Зрение", "NightVision")
CreateSlider("Скорость бега", 16, 30)

-- Принудительно обновляем скролл после создания всех кнопок
UpdateScrollSize()

-- [СИСТЕМА ESP]
local function ManageHighlight(instance, color, condition)
    if condition then
        if not espCache[instance] then
            local hl = Instance.new("Highlight")
            hl.Name = "FlatESP"
            hl.FillTransparency = 1
            hl.OutlineColor = color
            hl.OutlineTransparency = 0
            hl.Parent = instance
            espCache[instance] = hl
        end
    else
        if espCache[instance] then
            espCache[instance]:Destroy()
            espCache[instance] = nil
        end
    end
end

-- [ОСНОВНОЙ ЦИКЛ]
RunService.RenderStepped:Connect(function()
    pcall(function()
        local latestRoomValue = ReplicatedStorage:FindFirstChild("GameData") and ReplicatedStorage.GameData.LatestRoom.Value or 0
        local latestRoomStr = tostring(latestRoomValue)
        local currentRoomFolder = Workspace.CurrentRooms:FindFirstChild(latestRoomStr)
        
        -- Уведомления о монстрах
        local danger = Workspace:FindFirstChild("RushMoving") or Workspace:FindFirstChild("AmbushMoving")
        if danger and getgenv().DoorsFlatHub.Notify_Monsters then
            WarnPanel.Text = "⚠️ " .. danger.Name:upper() .. " НА КАРТЕ! ПРЯЧЬСЯ! ⚠️"
            WarnPanel.Visible = true
        else
            WarnPanel.Visible = false
        end

        -- ESP Игроки
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                ManageHighlight(p.Character, Color3.fromRGB(255, 50, 50), getgenv().DoorsFlatHub.ESP_Players)
            end
        end

        -- ESP Текущей комнаты
        if currentRoomFolder then
            local theDoor = currentRoomFolder:FindFirstChild("Door")
            ManageHighlight(theDoor, Color3.fromRGB(50, 255, 50), getgenv().DoorsFlatHub.ESP_Doors and theDoor ~= nil)
            
            for _, item in pairs(currentRoomFolder:GetDescendants()) do
                if item.Name == "KeyObtain" then
                    ManageHighlight(item, Color3.fromRGB(255, 255, 50), getgenv().DoorsFlatHub.ESP_Keys)
                elseif item.Name == "LeverForGate" then
                    ManageHighlight(item, Color3.fromRGB(255, 150, 0), getgenv().DoorsFlatHub.ESP_Lever)
                end
            end
        end
        
        -- Очистка старых дверей
        for obj, hl in pairs(espCache) do
            if obj and obj.Name == "Door" and obj.Parent ~= currentRoomFolder and getgenv().DoorsFlatHub.ESP_Doors then
                ManageHighlight(obj, Color3.new(), false)
            end
        end

        -- ESP Книги
        local room50 = Workspace.CurrentRooms:FindFirstChild("50")
        if room50 then
            for _, item in pairs(room50:GetDescendants()) do
                if item.Name == "LiveHintBook" then
                    ManageHighlight(item, Color3.fromRGB(255, 100, 255), getgenv().DoorsFlatHub.ESP_Books)
                end
            end
        end

        -- [ОПТИМИЗИРОВАННЫЙ ESP ФИГУРЫ]
        local figure = Workspace:FindFirstChild("FigureRig", true) or Workspace:FindFirstChild("FigureSetup", true)
        if figure then
            ManageHighlight(figure, Color3.fromRGB(255, 0, 0), getgenv().DoorsFlatHub.ESP_Figure)
        end

        -- [ESP ДАТЧИКОВ / ЩИТКОВ НА 100 УРОВНЕ]
        local room100 = Workspace.CurrentRooms:FindFirstChild("100")
        if room100 then
            for _, item in pairs(room100:GetDescendants()) do
                -- Фильтруем только главные модели датчиков и сам щиток, чтобы не лагало
                if item.Name == "LiveBreakerSwitch" or item.Name == "BreakerSwitch" or item.Name == "BreakerBox" then
                    ManageHighlight(item, Color3.fromRGB(0, 255, 255), getgenv().DoorsFlatHub.ESP_Breakers)
                end
            end
        end

        -- Мгновенное удаление подсветки при ручном выключении тумблеров в меню
        if not getgenv().DoorsFlatHub.ESP_Figure then
            for obj, hl in pairs(espCache) do
                if obj and (obj.Name == "FigureRig" or obj.Name == "FigureSetup") then
                    ManageHighlight(obj, Color3.new(), false)
                end
            end
        end
        if not getgenv().DoorsFlatHub.ESP_Breakers then
            for obj, hl in pairs(espCache) do
                if obj and (obj.Name == "LiveBreakerSwitch" or obj.Name == "BreakerSwitch" or obj.Name == "BreakerBox") then
                    ManageHighlight(obj, Color3.new(), false)
                end
            end
        end

        -- Персонаж
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChild("Humanoid")
        
        if hum then
            if getgenv().DoorsFlatHub.SpeedValue > 16 then
                hum.WalkSpeed = getgenv().DoorsFlatHub.SpeedValue
            end
        end

        -- Зрение
        Lighting.Ambient = getgenv().DoorsFlatHub.NightVision and Color3.fromRGB(160, 160, 160) or Color3.fromRGB(0, 0, 0)
    end)
end)

-- Сборщик мусора
spawn(function()
    while task.wait(5) do
        for obj, hl in pairs(espCache) do
            if not obj or not obj.Parent then
                if hl then hl:Destroy() end
                espCache[obj] = nil
            end
        end
    end
end)
