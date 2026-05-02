local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local function getChar()
    return player.Character or player.CharacterAdded:Wait()
end

-- Параметры
local FARM_INTERVAL = 0.5
local USE_TELEPORT = true

-- Состояния
local autoFarmEnabled = false
local farmTask = nil

-- Функция сбора
local function collectItems()
    local char = getChar()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not autoFarmEnabled then break end
        if obj:IsA("BasePart") and obj:FindFirstChildOfClass("ProximityPrompt") then
            local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
            if USE_TELEPORT then
                hrp.CFrame = obj.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.05)
            end
            -- Только если экзекутор поддерживает fireproximityprompt
            if fireproximityprompt then
                fireproximityprompt(prompt)
            end
        end
    end
end

-- Запуск/остановка цикла фарма
local function setAutoFarm(state)
    autoFarmEnabled = state
    if state then
        if farmTask then task.cancel(farmTask) end
        farmTask = task.spawn(function()
            while autoFarmEnabled do
                collectItems()
                task.wait(FARM_INTERVAL)
            end
        end)
    else
        if farmTask then task.cancel(farmTask) end
        farmTask = nil
    end
end

-- GUI (упрощённо)
local gui = Instance.new("ScreenGui")
gui.Parent = player:WaitForChild("PlayerGui")  -- вместо CoreGui

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 60, 0, 60)
btn.Position = UDim2.new(0.8, 0, 0.8, 0)
btn.Text = "💰"
btn.Parent = gui

btn.MouseButton1Click:Connect(function()
    setAutoFarm(not autoFarmEnabled)
    btn.BackgroundColor3 = autoFarmEnabled and Color3.new(0,1,0) or Color3.new(0.5,0.5,0.5)
end)
