local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local Camera = workspace.CurrentCamera

-- Переменные для джамп буста
local JumpEnabled = false
local JumpConnection = nil
local IsJumping = false
local JumpCooldown = false
local OriginalJumpPower = 50
local SuperJumpPower = 100
local LocalPlayer = player

-- Переменные для FOV Mode
local FOVModeEnabled = false
local OriginalFOV = 70
local FOVConnection = nil

-- Переменные для Anti Fall/Knockback
local AntiFallKnockEnabled = false
local AntiFallKnockConnections = {}
local AntiFallKnockSettings = {}

-- Ссылки на кнопки в GUI для обновления текста
local jumpButtonRef = nil
local antiFallButtonRef = nil
local speedOpenButtonRef = nil
local fovButtonRef = nil

-- Основной GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MainMenu"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ResetOnSpawn = false

-- Квадрат для открытия меню (всегда видимый)
local openButton = Instance.new("Frame")
openButton.Name = "OpenButton"
openButton.Size = UDim2.new(0, 30, 0, 30)
openButton.Position = UDim2.new(0, 50, 0, 50)
openButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
openButton.BorderSizePixel = 0
openButton.Visible = true
openButton.ZIndex = 10

local openButtonCorner = Instance.new("UICorner")
openButtonCorner.CornerRadius = UDim.new(0, 4)
openButtonCorner.Parent = openButton

local openButtonStroke = Instance.new("UIStroke")
openButtonStroke.Thickness = 1
openButtonStroke.Color = Color3.fromRGB(0, 120, 215)
openButtonStroke.Parent = openButton

local openIcon = Instance.new("TextLabel")
openIcon.Name = "OpenIcon"
openIcon.Size = UDim2.new(1, 0, 1, 0)
openIcon.Position = UDim2.new(0, 0, 0, 0)
openIcon.BackgroundTransparency = 1
openIcon.Text = "☰"
openIcon.TextColor3 = Color3.fromRGB(0, 120, 215)
openIcon.TextSize = 18
openIcon.Font = Enum.Font.GothamBold

-- Основной контейнер меню
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 412, 0, 310)
mainFrame.Position = UDim2.new(0, 50, 0, 50)
mainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = false

-- Скругление углов
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = mainFrame

-- Тень
local uiShadow = Instance.new("UIStroke")
uiShadow.Thickness = 2
uiShadow.Color = Color3.fromRGB(20, 20, 20)
uiShadow.Parent = mainFrame

-- Верхняя панель для перетаскивания
local dragFrame = Instance.new("Frame")
dragFrame.Name = "DragFrame"
dragFrame.Size = UDim2.new(1, 0, 0, 30)
dragFrame.Position = UDim2.new(0, 0, 0, 0)
dragFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
dragFrame.BorderSizePixel = 0
dragFrame.ZIndex = 2

local topBarCorner = Instance.new("UICorner")
topBarCorner.CornerRadius = UDim.new(0, 8)
topBarCorner.Parent = dragFrame

-- Заголовок (изменено на "x tape")
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(0, 200, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "x tape"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 3

-- Кнопка закрытия (три линии)
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 20, 0, 20)
closeButton.Position = UDim2.new(1, -25, 0, 5)
closeButton.BackgroundTransparency = 1
closeButton.ZIndex = 3
closeButton.Text = "☰"
closeButton.TextColor3 = Color3.fromRGB(0, 120, 215)
closeButton.TextSize = 16
closeButton.Font = Enum.Font.GothamBold

-- Контейнер для вкладок
local tabsContainer = Instance.new("Frame")
tabsContainer.Name = "TabsContainer"
tabsContainer.Size = UDim2.new(0, 100, 1, -30)
tabsContainer.Position = UDim2.new(0, 0, 0, 30)
tabsContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
tabsContainer.BorderSizePixel = 0

-- Контейнер для контента
local contentContainer = Instance.new("Frame")
contentContainer.Name = "ContentContainer"
contentContainer.Size = UDim2.new(1, -100, 1, -30)
contentContainer.Position = UDim2.new(0, 100, 0, 30)
contentContainer.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
contentContainer.BorderSizePixel = 0

-- Создание вкладок и их содержимого
local tabs = {
    {Name = "Steal", Color = Color3.fromRGB(0, 120, 215)},
    {Name = "Helper", Color = Color3.fromRGB(0, 120, 215)},
    {Name = "Visual", Color = Color3.fromRGB(0, 120, 215)}
}

local currentTab = "Steal"
local tabButtons = {}
local contentFrames = {}

-- Функция обновления кнопки Jump Boost в GUI
local function UpdateJumpButton()
    if jumpButtonRef then
        if JumpEnabled then
            jumpButtonRef.Text = "JUMP BOOST: ON [Z]"
            jumpButtonRef.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
            jumpButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            jumpButtonRef.Text = "JUMP BOOST: OFF [Z]"
            jumpButtonRef.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            jumpButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

-- Функция обновления кнопки Anti Fall в GUI
local function UpdateAntiFallButton()
    if antiFallButtonRef then
        if AntiFallKnockEnabled then
            antiFallButtonRef.Text = "ANTI FALL/KNOCK: ON [X]"
            antiFallButtonRef.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
            antiFallButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            antiFallButtonRef.Text = "ANTI FALL/KNOCK: OFF [X]"
            antiFallButtonRef.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            antiFallButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

-- Функция джамп буста
local function ToggleJump()
    JumpEnabled = not JumpEnabled
    
    if JumpEnabled then
        -- Сохраняем оригинальную силу прыжка
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            OriginalJumpPower = LocalPlayer.Character.Humanoid.JumpPower
            LocalPlayer.Character.Humanoid.JumpPower = SuperJumpPower
        end
        
        -- Улучшенное подключение для прыжка
        JumpConnection = RunService.Heartbeat:Connect(function()
            if not JumpEnabled or not LocalPlayer.Character then return end
            
            local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            local rootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            
            if humanoid and rootPart then
                -- Поддерживаем силу супер-прыжка
                if humanoid.JumpPower ~= SuperJumpPower then
                    humanoid.JumpPower = SuperJumpPower
                end
                
                -- Определяем, когда игрок прыгает
                if humanoid:GetState() == Enum.HumanoidStateType.Jumping and not IsJumping and not JumpCooldown then
                    IsJumping = true
                    JumpCooldown = true
                    
                    -- Применяем уменьшенную вертикальную скорость
                    if rootPart then
                        local currentVelocity = rootPart.Velocity
                        -- Уменьшена вертикальная скорость
                        rootPart.Velocity = Vector3.new(currentVelocity.X, 85, currentVelocity.Z)
                    end
                    
                    -- КД для предотвращения спама прыжками
                    task.spawn(function()
                        wait(0.5)
                        JumpCooldown = false
                    end)
                    
                elseif humanoid:GetState() ~= Enum.HumanoidStateType.Jumping then
                    IsJumping = false
                end
            end
        end)
        
        -- Автоматический прыжок при включении
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    else
        -- Восстанавливаем оригинальную силу прыжка
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = OriginalJumpPower
        end
        
        -- Очищаем подключение прыжка
        if JumpConnection then
            JumpConnection:Disconnect()
            JumpConnection = nil
        end
        
        IsJumping = false
        JumpCooldown = false
    end
    
    -- Обновляем кнопку в GUI
    UpdateJumpButton()
end

-- Функция для загрузки Speed Open Zzzz
local function LoadSpeedOpenZzzz()
    local success, errorMessage = pcall(function()
        loadstring(game:HttpGet("https://pastebin.com/raw/rmxfZDPd"))()
    end)
    
    if success then
        print("Speed Open Zzzz успешно загружен!")
    else
        warn("Ошибка при загрузке Speed Open Zzzz:", errorMessage)
    end
end

-- Функция для FOV Mode
local function ToggleFOVMode()
    FOVModeEnabled = not FOVModeEnabled
    
    if FOVModeEnabled then
        -- Сохраняем оригинальный FOV
        OriginalFOV = Camera.FieldOfView
        
        -- Устанавливаем FOV 120
        Camera.FieldOfView = 120
        
        -- Создаем подключение для поддержания FOV
        FOVConnection = RunService.RenderStepped:Connect(function()
            if Camera.FieldOfView ~= 120 then
                Camera.FieldOfView = 120
            end
        end)
        
        -- Обработка смены камеры
        workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            Camera = workspace.CurrentCamera
            if Camera then
                Camera.FieldOfView = 120
            end
        end)
    else
        -- Возвращаем оригинальный FOV
        if Camera then
            Camera.FieldOfView = OriginalFOV
        end
        
        -- Очищаем подключение FOV
        if FOVConnection then
            FOVConnection:Disconnect()
            FOVConnection = nil
        end
    end
    
    -- Обновляем кнопку в GUI
    if fovButtonRef then
        if FOVModeEnabled then
            fovButtonRef.Text = "FOV MODE: ON"
            fovButtonRef.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
            fovButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            fovButtonRef.Text = "FOV MODE: OFF"
            fovButtonRef.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            fovButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

-- Функция для Anti Fall/Knockback
local function ToggleAntiFallKnock()
    AntiFallKnockEnabled = not AntiFallKnockEnabled
    
    if AntiFallKnockEnabled then
        -- Функция включения защиты
        local function setupAntiFallAndKnockback(character)
            if not character then return end
            
            local humanoid = character:WaitForChild("Humanoid")
            local rootPart = character:WaitForChild("HumanoidRootPart")
            
            -- Сохраняем оригинальные настройки
            local originalWalkSpeed = humanoid.WalkSpeed
            local originalJumpPower = humanoid.JumpPower
            local originalAutoRotate = humanoid.AutoRotate
            
            -- Сохраняем настройки для восстановления
            AntiFallKnockSettings[character] = {
                originalWalkSpeed = originalWalkSpeed,
                originalJumpPower = originalJumpPower,
                originalAutoRotate = originalAutoRotate
            }
            
            -- Переменные для контроля позиции
            local lastGoodPosition = rootPart.Position
            local lastYPosition = rootPart.Position.Y
            
            -- 1. Блокировка падения
            local conn1 = RunService.Heartbeat:Connect(function()
                if not character or not rootPart then return end
                
                local currentY = rootPart.Position.Y
                local deltaY = currentY - lastYPosition
                
                -- Если падаем слишком быстро (отрицательная скорость по Y)
                if deltaY < -2 then
                    rootPart.CFrame = CFrame.new(
                        rootPart.Position.X,
                        lastYPosition,
                        rootPart.Position.Z
                    )
                else
                    lastYPosition = currentY
                end
            end)
            table.insert(AntiFallKnockConnections, conn1)
            
            -- 2. Блокировка отскока
            local conn2 = RunService.Heartbeat:Connect(function()
                if not character or not rootPart then return end
                
                local humanoidMoveDirection = humanoid.MoveDirection
                local isMoving = humanoidMoveDirection.Magnitude > 0
                
                if not isMoving then
                    lastGoodPosition = rootPart.Position
                end
                
                local velocity = rootPart.Velocity
                local isBeingKnockedBack = math.abs(velocity.X) > 20 or 
                                           math.abs(velocity.Z) > 20 or
                                           math.abs(velocity.Y) > 30
                
                if isBeingKnockedBack then
                    if isMoving then
                        local moveDirection = humanoidMoveDirection * originalWalkSpeed
                        rootPart.Velocity = Vector3.new(
                            moveDirection.X,
                            velocity.Y,
                            moveDirection.Z
                        )
                    else
                        rootPart.Velocity = Vector3.new(0, velocity.Y, 0)
                    end
                end
            end)
            table.insert(AntiFallKnockConnections, conn2)
            
            -- 3. Защита состояний Humanoid
            local conn3 = humanoid.StateChanged:Connect(function(oldState, newState)
                local badStates = {
                    Enum.HumanoidStateType.FallingDown,
                    Enum.HumanoidStateType.Ragdoll,
                    Enum.HumanoidStateType.Flying
                }
                
                for _, badState in ipairs(badStates) do
                    if newState == badState then
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                        break
                    end
                end
            end)
            table.insert(AntiFallKnockConnections, conn3)
            
            -- Защищаем от изменений скорости
            local conn4 = RunService.Heartbeat:Connect(function()
                if humanoid.WalkSpeed ~= originalWalkSpeed then
                    humanoid.WalkSpeed = originalWalkSpeed
                end
                
                if humanoid.JumpPower ~= originalJumpPower then
                    humanoid.JumpPower = originalJumpPower
                end
            end)
            table.insert(AntiFallKnockConnections, conn4)
            
            -- 4. Удаление анимаций урона
            local conn5 = RunService.Heartbeat:Connect(function()
                for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
                    local name = track.Name:lower()
                    if name:find("fall") or 
                       name:find("hurt") or 
                       name:find("damage") or 
                       name:find("death") or
                       name:find("knock") then
                        track:Stop()
                    end
                end
            end)
            table.insert(AntiFallKnockConnections, conn5)
            
            -- 5. Перехват внешних воздействий
            local conn6 = RunService.Heartbeat:Connect(function()
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BodyVelocity") or 
                       part:IsA("BodyForce") or 
                       part:IsA("BodyThrust") or
                       part:IsA("RocketPropulsion") then
                        part:Destroy()
                    end
                end
            end)
            table.insert(AntiFallKnockConnections, conn6)
            
            -- 6. Резервная система: принудительная фиксация
            local conn7 = RunService.Heartbeat:Connect(function()
                if character and rootPart then
                    if humanoid:GetState() == Enum.HumanoidStateType.FallingDown then
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                    end
                    
                    if rootPart.Position.Y < workspace.FallenPartsDestroyHeight + 10 then
                        rootPart.CFrame = CFrame.new(lastGoodPosition)
                    end
                end
            end)
            table.insert(AntiFallKnockConnections, conn7)
            
            -- Настройка Humanoid
            humanoid.AutoRotate = true
            humanoid.BreakJointsOnDeath = false
            humanoid.RequiresNeck = false
            
            print("[Anti-Fall/Knockback] Защита активирована для", character.Name)
        end
        
        -- Подписываемся на событие добавления персонажа
        local charAddedConn = player.CharacterAdded:Connect(function(character)
            if AntiFallKnockEnabled then
                task.wait(0.5)
                setupAntiFallAndKnockback(character)
            end
        end)
        table.insert(AntiFallKnockConnections, charAddedConn)
        
        -- Если персонаж уже есть, настраиваем защиту
        if player.Character then
            task.wait(0.5)
            setupAntiFallAndKnockback(player.Character)
        end
        
        print("ANTI FALL/KNOCK v1 активирован!")
        
    else
        -- Функция выключения защиты
        
        -- Восстанавливаем настройки для всех персонажей
        for character, settings in pairs(AntiFallKnockSettings) do
            if character and character:FindFirstChild("Humanoid") then
                local humanoid = character:FindFirstChild("Humanoid")
                humanoid.WalkSpeed = settings.originalWalkSpeed
                humanoid.JumpPower = settings.originalJumpPower
                humanoid.AutoRotate = settings.originalAutoRotate
            end
        end
        
        -- Отключаем все подключения
        for _, conn in ipairs(AntiFallKnockConnections) do
            if conn then
                pcall(function() conn:Disconnect() end)
            end
        end
        
        -- Очищаем таблицы
        AntiFallKnockConnections = {}
        AntiFallKnockSettings = {}
        
        print("ANTI FALL/KNOCK v1 деактивирован!")
    end
    
    -- Обновляем кнопку в GUI
    UpdateAntiFallButton()
end

-- Создаем контент для каждой вкладки
for i, tab in ipairs(tabs) do
    -- Фрейм для контента
    local contentFrame = Instance.new("Frame")
    contentFrame.Name = tab.Name .. "Content"
    contentFrame.Size = UDim2.new(1, 0, 1, 0)
    contentFrame.Position = UDim2.new(0, 0, 0, 0)
    contentFrame.BackgroundTransparency = 1
    contentFrame.BorderSizePixel = 0
    contentFrame.Visible = (tab.Name == "Steal")
    
    -- Создаем UIListLayout для упорядочивания элементов
    local uiListLayout = Instance.new("UIListLayout")
    uiListLayout.Padding = UDim.new(0, 5)
    uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    uiListLayout.Parent = contentFrame
    
    if tab.Name == "Steal" then
        -- Просто заголовок для Steal вкладки
        local contentLabel = Instance.new("TextLabel")
        contentLabel.Size = UDim2.new(1, -20, 0, 25)
        contentLabel.Position = UDim2.new(0, 10, 0, 10)
        contentLabel.BackgroundTransparency = 1
        contentLabel.Text = tab.Name .. " Section"
        contentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        contentLabel.TextSize = 16
        contentLabel.Font = Enum.Font.GothamBold
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.LayoutOrder = 1
        contentLabel.Parent = contentFrame
        
    elseif tab.Name == "Helper" then
        -- Заголовок для Helper вкладки
        local helperLabel = Instance.new("TextLabel")
        helperLabel.Size = UDim2.new(1, -20, 0, 25)
        helperLabel.Position = UDim2.new(0, 10, 0, 10)
        helperLabel.BackgroundTransparency = 1
        helperLabel.Text = "Helper Tools"
        helperLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        helperLabel.TextSize = 16
        helperLabel.Font = Enum.Font.GothamBold
        helperLabel.TextXAlignment = Enum.TextXAlignment.Left
        helperLabel.LayoutOrder = 1
        helperLabel.Parent = contentFrame
        
        -- Кнопка для Jump Boost
        local jumpButton = Instance.new("TextButton")
        jumpButton.Name = "JumpButton"
        jumpButton.Size = UDim2.new(1, -20, 0, 30)
        jumpButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        jumpButton.BorderSizePixel = 0
        jumpButton.Text = "JUMP BOOST: OFF [Z]"
        jumpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        jumpButton.TextSize = 14
        jumpButton.Font = Enum.Font.GothamBold
        jumpButton.LayoutOrder = 2
        
        local jumpButtonCorner = Instance.new("UICorner")
        jumpButtonCorner.CornerRadius = UDim.new(0, 4)
        jumpButtonCorner.Parent = jumpButton
        
        local jumpButtonStroke = Instance.new("UIStroke")
        jumpButtonStroke.Thickness = 1
        jumpButtonStroke.Color = Color3.fromRGB(0, 120, 215)
        jumpButtonStroke.Parent = jumpButton
        
        -- Сохраняем ссылку на кнопку
        jumpButtonRef = jumpButton
        
        -- Обработчик для кнопки джамп буста
        jumpButton.MouseButton1Click:Connect(function()
            ToggleJump()
        end)
        
        jumpButton.Parent = contentFrame
        
        -- Кнопка для Speed Open Zzzz
        local speedOpenButton = Instance.new("TextButton")
        speedOpenButton.Name = "SpeedOpenButton"
        speedOpenButton.Size = UDim2.new(1, -20, 0, 30)
        speedOpenButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        speedOpenButton.BorderSizePixel = 0
        speedOpenButton.Text = "SPEED OPEN ZZZZ"
        speedOpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        speedOpenButton.TextSize = 14
        speedOpenButton.Font = Enum.Font.GothamBold
        speedOpenButton.LayoutOrder = 3
        
        local speedOpenButtonCorner = Instance.new("UICorner")
        speedOpenButtonCorner.CornerRadius = UDim.new(0, 4)
        speedOpenButtonCorner.Parent = speedOpenButton
        
        local speedOpenButtonStroke = Instance.new("UIStroke")
        speedOpenButtonStroke.Thickness = 1
        speedOpenButtonStroke.Color = Color3.fromRGB(0, 120, 215)
        speedOpenButtonStroke.Parent = speedOpenButton
        
        -- Сохраняем ссылку на кнопку
        speedOpenButtonRef = speedOpenButton
        
        -- Обработчик для кнопки Speed Open Zzzz
        speedOpenButton.MouseButton1Click:Connect(function()
            LoadSpeedOpenZzzz()
            local originalText = speedOpenButton.Text
            speedOpenButton.Text = "LOADING..."
            speedOpenButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
            
            task.spawn(function()
                wait(1)
                speedOpenButton.Text = originalText
                speedOpenButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            end)
        end)
        
        speedOpenButton.Parent = contentFrame
        
        -- Кнопка для FOV Mode
        local fovButton = Instance.new("TextButton")
        fovButton.Name = "FOVButton"
        fovButton.Size = UDim2.new(1, -20, 0, 30)
        fovButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        fovButton.BorderSizePixel = 0
        fovButton.Text = "FOV MODE: OFF"
        fovButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        fovButton.TextSize = 14
        fovButton.Font = Enum.Font.GothamBold
        fovButton.LayoutOrder = 4
        
        local fovButtonCorner = Instance.new("UICorner")
        fovButtonCorner.CornerRadius = UDim.new(0, 4)
        fovButtonCorner.Parent = fovButton
        
        local fovButtonStroke = Instance.new("UIStroke")
        fovButtonStroke.Thickness = 1
        fovButtonStroke.Color = Color3.fromRGB(0, 120, 215)
        fovButtonStroke.Parent = fovButton
        
        -- Сохраняем ссылку на кнопку
        fovButtonRef = fovButton
        
        -- Обработчик для кнопки FOV Mode
        fovButton.MouseButton1Click:Connect(function()
            ToggleFOVMode()
        end)
        
        fovButton.Parent = contentFrame
        
        -- Кнопка для Anti Fall/Knockback v1
        local antiFallButton = Instance.new("TextButton")
        antiFallButton.Name = "AntiFallButton"
        antiFallButton.Size = UDim2.new(1, -20, 0, 30)
        antiFallButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        antiFallButton.BorderSizePixel = 0
        antiFallButton.Text = "ANTI FALL/KNOCK: OFF [X]"
        antiFallButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        antiFallButton.TextSize = 14
        antiFallButton.Font = Enum.Font.GothamBold
        antiFallButton.LayoutOrder = 5
        
        local antiFallButtonCorner = Instance.new("UICorner")
        antiFallButtonCorner.CornerRadius = UDim.new(0, 4)
        antiFallButtonCorner.Parent = antiFallButton
        
        local antiFallButtonStroke = Instance.new("UIStroke")
        antiFallButtonStroke.Thickness = 1
        antiFallButtonStroke.Color = Color3.fromRGB(0, 120, 215)
        antiFallButtonStroke.Parent = antiFallButton
        
        -- Сохраняем ссылку на кнопку
        antiFallButtonRef = antiFallButton
        
        -- Обработчик для кнопки Anti Fall/Knockback
        antiFallButton.MouseButton1Click:Connect(function()
            ToggleAntiFallKnock()
        end)
        
        antiFallButton.Parent = contentFrame
        
    else -- Visual
        -- Просто заголовок для Visual вкладки
        local visualLabel = Instance.new("TextLabel")
        visualLabel.Size = UDim2.new(1, -20, 0, 25)
        visualLabel.Position = UDim2.new(0, 10, 0, 10)
        visualLabel.BackgroundTransparency = 1
        visualLabel.Text = tab.Name .. " Section"
        visualLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        visualLabel.TextSize = 16
        visualLabel.Font = Enum.Font.GothamBold
        visualLabel.TextXAlignment = Enum.TextXAlignment.Left
        visualLabel.LayoutOrder = 1
        visualLabel.Parent = contentFrame
    end
    
    contentFrame.Parent = contentContainer
    contentFrames[tab.Name] = contentFrame
end

-- Создаем кнопки вкладок
for i, tab in ipairs(tabs) do
    local tabButton = Instance.new("TextButton")
    tabButton.Name = tab.Name .. "Tab"
    tabButton.Size = UDim2.new(1, -10, 0, 30)
    tabButton.Position = UDim2.new(0, 5, 0, 5 + (i-1) * 35)
    tabButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    tabButton.BorderSizePixel = 0
    tabButton.Text = tab.Name
    tabButton.TextColor3 = (tab.Name == "Steal") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
    tabButton.TextSize = 12
    tabButton.Font = Enum.Font.GothamBold
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 4)
    tabCorner.Parent = tabButton
    
    local tabHighlight = Instance.new("Frame")
    tabHighlight.Name = "Highlight"
    tabHighlight.Size = UDim2.new(0, 3, 0.7, 0)
    tabHighlight.Position = UDim2.new(0, 0, 0.15, 0)
    tabHighlight.BackgroundColor3 = tab.Color
    tabHighlight.BorderSizePixel = 0
    tabHighlight.Visible = (tab.Name == "Steal")
    
    tabHighlight.Parent = tabButton
    tabButton.Parent = tabsContainer
    tabButtons[tab.Name] = tabButton
    
    -- Обработчик клика по вкладке
    tabButton.MouseButton1Click:Connect(function()
        if currentTab ~= tab.Name then
            -- Скрываем текущую вкладку
            contentFrames[currentTab].Visible = false
            tabButtons[currentTab].TextColor3 = Color3.fromRGB(150, 150, 150)
            tabButtons[currentTab]:FindFirstChild("Highlight").Visible = false
            
            -- Показываем новую вкладку
            currentTab = tab.Name
            contentFrames[tab.Name].Visible = true
            tabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
            tabHighlight.Visible = true
        end
    end)
end

-- Собираем все элементы
openIcon.Parent = openButton
title.Parent = dragFrame
closeButton.Parent = dragFrame
dragFrame.Parent = mainFrame
tabsContainer.Parent = mainFrame
contentContainer.Parent = mainFrame
mainFrame.Parent = gui
openButton.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")

-- Переменные для перетаскивания
local draggingMain = false
local draggingOpen = false
local dragStartMain, startPosMain
local openButtonDragStart, openButtonStartPos

-- Функция для перетаскивания главного меню
local function updateMainFrame(input)
    local delta = input.Position - dragStartMain
    mainFrame.Position = UDim2.new(
        startPosMain.X.Scale, 
        startPosMain.X.Offset + delta.X,
        startPosMain.Y.Scale, 
        startPosMain.Y.Offset + delta.Y
    )
end

-- Обработчики для главного меню
dragFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingMain = true
        dragStartMain = input.Position
        startPosMain = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                draggingMain = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingMain and input.UserInputType == Enum.UserInputType.MouseMovement then
        updateMainFrame(input)
    end
end)

-- Обработчик открытия меню (клик на квадратик)
openButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingOpen = true
        openButtonDragStart = input.Position
        openButtonStartPos = openButton.Position
        
        mainFrame.Position = openButton.Position
        mainFrame.Visible = true
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                draggingOpen = false
            end
        end)
    end
end)

-- Обработчик закрытия меню (клик на три линии в меню)
closeButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
end)

-- Перетаскивание квадратика
UserInputService.InputChanged:Connect(function(input)
    if draggingOpen and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - openButtonDragStart
        openButton.Position = UDim2.new(
            openButtonStartPos.X.Scale, 
            openButtonStartPos.X.Offset + delta.X,
            openButtonStartPos.Y.Scale, 
            openButtonStartPos.Y.Offset + delta.Y
        )
        
        if mainFrame.Visible then
            mainFrame.Position = openButton.Position
        end
    end
end)

-- Функция для открытия/закрытия меню по горячей клавише (Insert)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        -- Проверяем, не вводит ли пользователь текст в чат
        local textBoxFocused = UserInputService:GetFocusedTextBox()
        
        if not textBoxFocused then
            if input.KeyCode == Enum.KeyCode.Insert then
                if mainFrame.Visible then
                    mainFrame.Visible = false
                else
                    mainFrame.Position = openButton.Position
                    mainFrame.Visible = true
                end
            -- Бинд для Jump Boost (Z)
            elseif input.KeyCode == Enum.KeyCode.Z then
                ToggleJump()
            -- Бинд для Anti Fall/Knock (X)
            elseif input.KeyCode == Enum.KeyCode.X then
                ToggleAntiFallKnock()
            end
        end
    end
end)

-- Обработчик изменения персонажа для джамп буста
player.CharacterAdded:Connect(function(character)
    if JumpEnabled then
        wait(0.5)
        if character and character:FindFirstChildOfClass("Humanoid") then
            character.Humanoid.JumpPower = SuperJumpPower
        end
    end
end)

-- Обработчик смены камеры для FOV Mode
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = workspace.CurrentCamera
    if FOVModeEnabled and Camera then
        Camera.FieldOfView = 120
    end
end)

print("=========================================")
print("Menu loaded successfully!")
print("Press Insert to open/close menu")
print("=========================================")
print("Hotkeys:")
print("Z - Toggle Jump Boost")
print("X - Toggle Anti Fall/Knock")
print("=========================================")
print("Features available in Helper tab:")
print("- Jump Boost [Z]")
print("- Speed Open Zzzz")
print("- FOV Mode")
print("- Anti Fall/Knock [X]")
print("=========================================")
