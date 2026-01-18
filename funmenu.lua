local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "🌟 FUN MENU 🌟",
    LoadingTitle = "Fun Place",
    LoadingSubtitle = "by Loshok",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "FunPlace",
        FileName = "Settings"
    },
    KeySystem = false
})

-- Табы
local CombatTab = Window:CreateTab("Combat", 4483362458)
local MovementTab = Window:CreateTab("Movement", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local ESPTab = Window:CreateTab("ESP", 4483362458)
local ExtraTab = Window:CreateTab("Дополнительно", 4483362458)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Переменные цветов
local fovR, fovG, fovB = 0, 255, 100
local chamsFillR, chamsFillG, chamsFillB = 255, 100, 100
local chamsOutlineR, chamsOutlineG, chamsOutlineB = 255, 255, 0
local boxR, boxG, boxB = 255, 255, 255
local tracerR, tracerG, tracerB = 255, 0, 255
local skeletonR, skeletonG, skeletonB = 0, 255, 255
local infoR, infoG, infoB = 255, 255, 255

-- Другие переменные
local chamsEnabled = false
local chamsHighlights = {}

local aimbotEnabled = false
local aimbotSmooth = 0.2
local aimbotFOV = 30

local fovCircleVisible = true

local currentWalkSpeed = 16
local infiniteJumpEnabled = false
local noclipEnabled = false
local noclipConnection

local bigHitboxEnabled = false
local bigHitboxSize = 50
local bigHitboxTrans = 0.7
local bigHitboxR, bigHitboxG, bigHitboxB = 0, 162, 255
local bigHitboxConnection

local boxEnabled = false
local tracerEnabled = false
local skeletonEnabled = false
local nameEnabled = false
local healthEnabled = false
local distanceEnabled = false
local heldEnabled = false

local lineThickness = 2
local textSize = 12

local espDrawings = {}
local updateESPConnection

local MAX_ESP_DISTANCE = 550

local skeletonBones = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}
}

-- FOV Circle
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Thickness = 3
fovCircle.Transparency = 0.6
fovCircle.Filled = false

local function updateFOVCircle()
    if aimbotEnabled and fovCircleVisible then
        fovCircle.Visible = true
        fovCircle.Color = Color3.fromRGB(fovR, fovG, fovB)
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        local tanFOV = math.tan(math.rad(Camera.FieldOfView / 2))
        local tanAimbotFOV = math.tan(math.rad(aimbotFOV / 2))
        fovCircle.Radius = (Camera.ViewportSize.Y / 2) * (tanAimbotFOV / tanFOV)
    else
        fovCircle.Visible = false
    end
end

RunService.RenderStepped:Connect(updateFOVCircle)
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateFOVCircle)

-- Chams
local function createChams(plr)
    if plr == LocalPlayer or not plr.Character then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "FunChams"
    highlight.FillColor = Color3.fromRGB(chamsFillR, chamsFillG, chamsFillB)
    highlight.OutlineColor = Color3.fromRGB(chamsOutlineR, chamsOutlineG, chamsOutlineB)
    highlight.FillTransparency = 0.4
    highlight.OutlineTransparency = 0
    highlight.Parent = plr.Character
    chamsHighlights[plr.Name] = highlight
end

local function updateChams()
    for _, hl in pairs(chamsHighlights) do if hl then hl:Destroy() end end
    chamsHighlights = {}
    if chamsEnabled then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then createChams(plr) end
        end
    end
end

-- Drawing ESP
local function createDrawingESP(plr)
    if plr == LocalPlayer or not plr.Character then return end
    local draws = {}

    draws.tracer = Drawing.new("Line")
    draws.tracer.Thickness = lineThickness

    draws.box = {left = Drawing.new("Line"), right = Drawing.new("Line"), top = Drawing.new("Line"), bottom = Drawing.new("Line")}
    for _, l in pairs(draws.box) do l.Thickness = lineThickness end

    draws.skeleton = {}
    for _ = 1, #skeletonBones do table.insert(draws.skeleton, Drawing.new("Line")) end
    for _, l in pairs(draws.skeleton) do l.Thickness = lineThickness end

    draws.nameText = Drawing.new("Text")
    draws.nameText.Size = textSize
    draws.nameText.Center = true
    draws.nameText.Outline = true

    draws.healthText = Drawing.new("Text")
    draws.healthText.Size = textSize
    draws.healthText.Center = true
    draws.healthText.Outline = true

    draws.distanceText = Drawing.new("Text")
    draws.distanceText.Size = textSize
    draws.distanceText.Center = true
    draws.distanceText.Outline = true

    draws.heldText = Drawing.new("Text")
    draws.heldText.Size = textSize
    draws.heldText.Center = true
    draws.heldText.Outline = true

    espDrawings[plr.Name] = draws
end

local function removeDrawingESP(plr)
    local draws = espDrawings[plr.Name]
    if draws then
        draws.tracer:Remove()
        for _, l in pairs(draws.box) do l:Remove() end
        for _, l in pairs(draws.skeleton) do l:Remove() end
        draws.nameText:Remove()
        draws.healthText:Remove()
        draws.distanceText:Remove()
        draws.heldText:Remove()
        espDrawings[plr.Name] = nil
    end
end

local function startDrawingUpdate()
    if updateESPConnection then updateESPConnection:Disconnect() end
    updateESPConnection = RunService.RenderStepped:Connect(function()
        local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not localRoot then return end
        local localPos = localRoot.Position

        for _, plr in pairs(Players:GetPlayers()) do
            local draws = espDrawings[plr.Name]
            if not draws then continue end

            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character:FindFirstChild("Head") and plr.Character:FindFirstChildOfClass("Humanoid") and plr.Character.Humanoid.Health > 0 then
                local root = plr.Character.HumanoidRootPart
                local dist = (localPos - root.Position).Magnitude
                if dist > MAX_ESP_DISTANCE then
                    draws.tracer.Visible = false
                    for _, l in pairs(draws.box) do l.Visible = false end
                    for _, l in pairs(draws.skeleton) do l.Visible = false end
                    draws.nameText.Visible = false
                    draws.healthText.Visible = false
                    draws.distanceText.Visible = false
                    draws.heldText.Visible = false
                    continue
                end

                local humanoid = plr.Character.Humanoid
                local head = plr.Character.Head

                local rootPos, rootOnScreen = Camera:WorldToViewportPoint(root.Position)
                local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local onScreen = headOnScreen or rootOnScreen

                local infoColor = Color3.fromRGB(infoR, infoG, infoB)

                local topY = headPos.Y - 40
                if nameEnabled and onScreen then
                    draws.nameText.Visible = true
                    draws.nameText.Position = Vector2.new(headPos.X, topY)
                    draws.nameText.Text = plr.DisplayName
                    draws.nameText.Color = infoColor
                else
                    draws.nameText.Visible = false
                end

                if healthEnabled and onScreen then
                    draws.healthText.Visible = true
                    draws.healthText.Position = Vector2.new(headPos.X, topY + 15)
                    draws.healthText.Text = math.floor(humanoid.Health) .. "/" .. humanoid.MaxHealth
                    draws.healthText.Color = infoColor
                else
                    draws.healthText.Visible = false
                end

                local bottomY = rootPos.Y + 30
                if boxEnabled and onScreen then
                    local height = math.abs(headPos.Y - rootPos.Y) * 1.8
                    bottomY = headPos.Y + height + 10
                end

                if distanceEnabled and onScreen then
                    draws.distanceText.Visible = true
                    draws.distanceText.Position = Vector2.new(rootPos.X, bottomY)
                    draws.distanceText.Text = math.floor(dist) .. " studs"
                    draws.distanceText.Color = infoColor
                else
                    draws.distanceText.Visible = false
                end

                if heldEnabled and onScreen then
                    local tool = plr.Character:FindFirstChildWhichIsA("Tool")
                    if tool then
                        draws.heldText.Visible = true
                        draws.heldText.Position = Vector2.new(rootPos.X, bottomY + 15)
                        draws.heldText.Text = tool.Name
                        draws.heldText.Color = infoColor
                    else
                        draws.heldText.Visible = false
                    end
                else
                    draws.heldText.Visible = false
                end

                if tracerEnabled and onScreen then
                    draws.tracer.Visible = true
                    draws.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    draws.tracer.To = Vector2.new(rootPos.X, rootPos.Y)
                    draws.tracer.Color = Color3.fromRGB(tracerR, tracerG, tracerB)
                else
                    draws.tracer.Visible = false
                end

                if boxEnabled and onScreen then
                    local height = math.abs(headPos.Y - rootPos.Y) * 1.8
                    local width = height / 2.2
                    local leftX = rootPos.X - width / 2
                    local rightX = rootPos.X + width / 2
                    local topBoxY = headPos.Y - height * 0.1
                    local bottomBoxY = headPos.Y + height

                    draws.box.left.From = Vector2.new(leftX, topBoxY)
                    draws.box.left.To = Vector2.new(leftX, bottomBoxY)
                    draws.box.right.From = Vector2.new(rightX, topBoxY)
                    draws.box.right.To = Vector2.new(rightX, bottomBoxY)
                    draws.box.top.From = Vector2.new(leftX, topBoxY)
                    draws.box.top.To = Vector2.new(rightX, topBoxY)
                    draws.box.bottom.From = Vector2.new(leftX, bottomBoxY)
                    draws.box.bottom.To = Vector2.new(rightX, bottomBoxY)

                    for _, l in pairs(draws.box) do
                        l.Visible = true
                        l.Color = Color3.fromRGB(boxR, boxG, boxB)
                    end
                else
                    for _, l in pairs(draws.box) do l.Visible = false end
                end

                if skeletonEnabled and onScreen then
                    local i = 1
                    for _, bone in pairs(skeletonBones) do
                        local p1 = plr.Character:FindFirstChild(bone[1])
                        local p2 = plr.Character:FindFirstChild(bone[2])
                        if p1 and p2 then
                            local pos1, v1 = Camera:WorldToViewportPoint(p1.Position)
                            local pos2, v2 = Camera:WorldToViewportPoint(p2.Position)
                            local line = draws.skeleton[i]
                            line.From = Vector2.new(pos1.X, pos1.Y)
                            line.To = Vector2.new(pos2.X, pos2.Y)
                            line.Visible = v1 or v2
                            line.Color = Color3.fromRGB(skeletonR, skeletonG, skeletonB)
                            i = i + 1
                        end
                    end
                else
                    for _, l in pairs(draws.skeleton) do l.Visible = false end
                end
            else
                draws.tracer.Visible = false
                for _, l in pairs(draws.box) do l.Visible = false end
                for _, l in pairs(draws.skeleton) do l.Visible = false end
                draws.nameText.Visible = false
                draws.healthText.Visible = false
                draws.distanceText.Visible = false
                draws.heldText.Visible = false
            end
        end
    end)
end

-- UI ESP
ESPTab:CreateSection("Chams")
ESPTab:CreateToggle({Name = "Chams", CurrentValue = false, Callback = function(val) chamsEnabled = val updateChams() end})

ESPTab:CreateSection("2D ESP")
ESPTab:CreateToggle({Name = "Box", CurrentValue = false, Callback = function(val) boxEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})
ESPTab:CreateToggle({Name = "Tracers", CurrentValue = false, Callback = function(val) tracerEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})
ESPTab:CreateToggle({Name = "Skeleton", CurrentValue = false, Callback = function(val) skeletonEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})

ESPTab:CreateSection("Player Info")
ESPTab:CreateToggle({Name = "Names", CurrentValue = false, Callback = function(val) nameEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})
ESPTab:CreateToggle({Name = "Health", CurrentValue = false, Callback = function(val) healthEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})
ESPTab:CreateToggle({Name = "Distance", CurrentValue = false, Callback = function(val) distanceEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})
ESPTab:CreateToggle({Name = "Held Item", CurrentValue = false, Callback = function(val) heldEnabled = val if boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled then startDrawingUpdate() end end})

-- Visuals - Цвета
VisualsTab:CreateSection("FOV Circle")
VisualsTab:CreateColorPicker({
    Name = "FOV Color",
    Color = Color3.fromRGB(fovR, fovG, fovB),
    Flag = "FOVColor",
    Callback = function(Value)
        fovR = math.floor(Value.R * 255)
        fovG = math.floor(Value.G * 255)
        fovB = math.floor(Value.B * 255)
        updateFOVCircle()
    end
})

VisualsTab:CreateSection("Chams")
VisualsTab:CreateColorPicker({
    Name = "Fill Color",
    Color = Color3.fromRGB(chamsFillR, chamsFillG, chamsFillB),
    Flag = "ChamsFill",
    Callback = function(Value)
        chamsFillR = math.floor(Value.R * 255)
        chamsFillG = math.floor(Value.G * 255)
        chamsFillB = math.floor(Value.B * 255)
        updateChams()
    end
})
VisualsTab:CreateColorPicker({
    Name = "Outline Color",
    Color = Color3.fromRGB(chamsOutlineR, chamsOutlineG, chamsOutlineB),
    Flag = "ChamsOutline",
    Callback = function(Value)
        chamsOutlineR = math.floor(Value.R * 255)
        chamsOutlineG = math.floor(Value.G * 255)
        chamsOutlineB = math.floor(Value.B * 255)
        updateChams()
    end
})

VisualsTab:CreateSection("ESP Colors")
VisualsTab:CreateColorPicker({
    Name = "Box",
    Color = Color3.fromRGB(boxR, boxG, boxB),
    Flag = "ESPBox",
    Callback = function(Value)
        boxR = math.floor(Value.R * 255)
        boxG = math.floor(Value.G * 255)
        boxB = math.floor(Value.B * 255)
    end
})
VisualsTab:CreateColorPicker({
    Name = "Tracers",
    Color = Color3.fromRGB(tracerR, tracerG, tracerB),
    Flag = "ESPTracers",
    Callback = function(Value)
        tracerR = math.floor(Value.R * 255)
        tracerG = math.floor(Value.G * 255)
        tracerB = math.floor(Value.B * 255)
    end
})
VisualsTab:CreateColorPicker({
    Name = "Skeleton",
    Color = Color3.fromRGB(skeletonR, skeletonG, skeletonB),
    Flag = "ESPSkeleton",
    Callback = function(Value)
        skeletonR = math.floor(Value.R * 255)
        skeletonG = math.floor(Value.G * 255)
        skeletonB = math.floor(Value.B * 255)
    end
})
VisualsTab:CreateColorPicker({
    Name = "Text Info (Name/HP/Dist/Held)",
    Color = Color3.fromRGB(infoR, infoG, infoB),
    Flag = "ESPText",
    Callback = function(Value)
        infoR = math.floor(Value.R * 255)
        infoG = math.floor(Value.G * 255)
        infoB = math.floor(Value.B * 255)
    end
})

-- Combat
CombatTab:CreateSection("Aimbot")
CombatTab:CreateToggle({Name = "Aimbot", CurrentValue = false, Callback = function(val) aimbotEnabled = val updateFOVCircle() end})
CombatTab:CreateToggle({Name = "Только враги", CurrentValue = true, Callback = function(val) targetEnemiesOnly = val end})
CombatTab:CreateToggle({Name = "FOV круг", CurrentValue = true, Callback = function(val) fovCircleVisible = val updateFOVCircle() end})
CombatTab:CreateSlider({Name = "Плавность (0 = мгновенно)", Range = {0,100}, Increment = 5, CurrentValue = 20, Callback = function(v) aimbotSmooth = v / 100 end})
CombatTab:CreateSlider({Name = "FOV размер", Range = {10,180}, Increment = 5, CurrentValue = 30, Callback = function(v) 
    aimbotFOV = v 
    updateFOVCircle() 
end})

CombatTab:CreateSection("Big Hitboxes")
CombatTab:CreateToggle({Name = "Big Hitboxes", CurrentValue = false, Callback = function(val)
    bigHitboxEnabled = val
    if val then
        if bigHitboxConnection then bigHitboxConnection:Disconnect() end
        bigHitboxConnection = RunService.RenderStepped:Connect(function()
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local root = plr.Character.HumanoidRootPart
                    root.Size = Vector3.new(bigHitboxSize, bigHitboxSize, bigHitboxSize)
                    root.Transparency = bigHitboxTrans
                    root.Color = Color3.fromRGB(bigHitboxR, bigHitboxG, bigHitboxB)
                    root.Material = Enum.Material.Neon
                    root.CanCollide = false
                end
            end
        end)
    else
        if bigHitboxConnection then bigHitboxConnection:Disconnect() end
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local root = plr.Character.HumanoidRootPart
                root.Size = Vector3.new(2, 2, 1)
                root.Transparency = 1
                root.Material = Enum.Material.SmoothPlastic
            end
        end
    end
end})
CombatTab:CreateSlider({Name = "Размер", Range = {10,100}, Increment = 5, CurrentValue = 50, Callback = function(v) bigHitboxSize = v end})

-- Movement
MovementTab:CreateSection("Скорость")

local walkSpeedSlider

walkSpeedSlider = MovementTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 350},
    Increment = 1,
    Suffix = " studs/sec",
    CurrentValue = currentWalkSpeed,
    Flag = "WalkSpeedValue",
    Callback = function(Value)
        currentWalkSpeed = Value
        if LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
            if hum then
                hum.WalkSpeed = Value
            end
        end
        if walkSpeedSlider then
            walkSpeedSlider:Set(Value)
        end
    end,
})

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.35)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum.WalkSpeed = currentWalkSpeed
        task.delay(0.1, function()
            if walkSpeedSlider then
                walkSpeedSlider:Set(currentWalkSpeed)
            end
        end)
    end
end)

if LocalPlayer.Character then
    local hum = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
    if hum then
        hum.WalkSpeed = currentWalkSpeed
    end
end

MovementTab:CreateSection("Noclip")
MovementTab:CreateToggle({Name = "Noclip", CurrentValue = false, Callback = function(val)
    noclipEnabled = val
    if val then
        if noclipConnection then noclipConnection:Disconnect() end
        noclipConnection = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConnection then noclipConnection:Disconnect() end
        if LocalPlayer.Character then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end})

MovementTab:CreateSection("Jump")
MovementTab:CreateToggle({Name = "Infinite Jump", CurrentValue = false, Callback = function(val) infiniteJumpEnabled = val end})

UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled and LocalPlayer.Character then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

-- Aimbot логика
local function getClosestEnemy()
    local closest = nil
    local smallestDist = math.huge
    local mousePos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local maxRadius = (Camera.ViewportSize.Y / 2) * math.tan(math.rad(aimbotFOV / 2)) / math.tan(math.rad(Camera.FieldOfView / 2))

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            local head = plr.Character.Head
            local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
            if onScreen then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                if dist <= maxRadius and dist < smallestDist then
                    smallestDist = dist
                    closest = head
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = getClosestEnemy()
        if target then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), aimbotSmooth)
        end
    end
end)

-- ESP подключения
local diedConnections = {}

local function cleanupPlayerESP(plr)
    if chamsHighlights[plr.Name] then
        pcall(function() chamsHighlights[plr.Name]:Destroy() end)
        chamsHighlights[plr.Name] = nil
    end
    removeDrawingESP(plr)
end

local function setupPlayerESP(plr)
    if plr == LocalPlayer then return end
    cleanupPlayerESP(plr)

    if chamsEnabled and plr.Character then
        createChams(plr)
    end

    if (boxEnabled or tracerEnabled or skeletonEnabled or nameEnabled or healthEnabled or distanceEnabled or heldEnabled) and plr.Character then
        createDrawingESP(plr)
    end
end

local function onCharacterAdded(char)
    local plr = Players:GetPlayerFromCharacter(char)
    if not plr or plr == LocalPlayer then return end

    setupPlayerESP(plr)

    local hum = char:WaitForChild("Humanoid", 8)
    if hum then
        if diedConnections[plr] then
            pcall(function() diedConnections[plr]:Disconnect() end)
        end

        diedConnections[plr] = hum.Died:Connect(function()
            task.delay(0.1, function()
                cleanupPlayerESP(plr)
            end)
        end)
    end
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(onCharacterAdded)
    if plr.Character then
        onCharacterAdded(plr.Character)
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    if diedConnections[plr] then
        pcall(function() diedConnections[plr]:Disconnect() end)
        diedConnections[plr] = nil
    end
    cleanupPlayerESP(plr)
end)

for _, plr in pairs(Players:GetPlayers()) do
    if plr.Character then
        onCharacterAdded(plr.Character)
    end
    plr.CharacterAdded:Connect(onCharacterAdded)
end

-- Отключение скрипта
local function disableScript()
    if updateESPConnection then updateESPConnection:Disconnect() end
    if noclipConnection then noclipConnection:Disconnect() end
    if bigHitboxConnection then bigHitboxConnection:Disconnect() end

    for _, draws in pairs(espDrawings) do
        if draws then
            draws.tracer:Remove()
            for _, l in pairs(draws.box) do l:Remove() end
            for _, l in pairs(draws.skeleton) do l:Remove() end
            draws.nameText:Remove()
            draws.healthText:Remove()
            draws.distanceText:Remove()
            draws.heldText:Remove()
        end
    end
    espDrawings = {}

    for _, hl in pairs(chamsHighlights) do
        if hl then hl:Destroy() end
    end
    chamsHighlights = {}

    if fovCircle then fovCircle:Remove() end

    Rayfield:Destroy()

    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Скрипт отключён",
        Text = "Все функции остановлены.",
        Duration = 8
    })
end

ExtraTab:CreateSection("Управление скриптом")
ExtraTab:CreateButton({
    Name = "Отключить скрипт ⚠️",
    Callback = disableScript
})

Rayfield:Notify({
    Title = "FUN MENU",
    Content = "Полностью восстановлен + цвета в Visuals",
    Duration = 6
})