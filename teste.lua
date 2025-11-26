-- SecurityTestUI.client.lua
-- Interface neutra para testes de segurança (anti-cheat / validação)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

---------------------------------------------------
-- Procura remote de forma genérica
---------------------------------------------------

local function findSpawnRemote()
	for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
		if obj:IsA("RemoteEvent") then
			local n = string.lower(obj.Name)
			if n:match("spawn") or n:match("summon") or n:match("create") then
				return obj
			end
		end
	end
	return nil
end

---------------------------------------------------
-- GUI
---------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "SecurityTestUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 260, 0, 260)
frame.Position = UDim2.new(0, 25, 0, 150)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)

local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -10, 0, 30)
title.Position = UDim2.new(0, 5, 0, 5)
title.Text = "Security Test Panel"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14

local logLabel = Instance.new("TextLabel", frame)
logLabel.Size = UDim2.new(1, -10, 0, 20)
logLabel.Position = UDim2.new(0, 5, 0, 35)
logLabel.Text = "Attempts: 0"
logLabel.TextColor3 = Color3.fromRGB(200,200,200)
logLabel.BackgroundTransparency = 1
logLabel.Font = Enum.Font.Gotham
logLabel.TextSize = 12

local attemptCount = 0

---------------------------------------------------
-- Função para criar botão
---------------------------------------------------

local function createButton(text, positionY)
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(1, -20, 0, 32)
	btn.Position = UDim2.new(0, 10, 0, positionY)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13

	local c = Instance.new("UICorner", btn)
	c.CornerRadius = UDim.new(0,8)

	return btn
end

---------------------------------------------------
-- Atualiza contador
---------------------------------------------------

local function updateLog(state)
	attemptCount += 1
	logLabel.Text = "Attempts: " .. attemptCount .. " | Last: " .. state
end

---------------------------------------------------
-- Posição do player
---------------------------------------------------

local function getPlayerPosition()
	if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		return player.Character.HumanoidRootPart.Position
	end
	return Vector3.new(0,50,0)
end

---------------------------------------------------
-- BOTÕES
---------------------------------------------------

local btn1 = createButton("Test Spawn (Normal)", 65)
local btn2 = createButton("Test Spawn (Invalid Name)", 105)
local btn3 = createButton("Test Spawn (Flag Attempt)", 145)
local btn4 = createButton("Test Spawn (Random Location)", 185)

---------------------------------------------------
-- AÇÕES
---------------------------------------------------

btn1.MouseButton1Click:Connect(function()
	local remote = findSpawnRemote()

	if not remote then
		warn("No remote found")
		return
	end

	remote:FireServer({
		action = "spawn",
		target = "Evieldon",
		position = getPlayerPosition()
	})

	updateLog("Normal")
end)

btn2.MouseButton1Click:Connect(function()
	local remote = findSpawnRemote()
	if not remote then return end

	remote:FireServer({
		action = "spawn",
		target = "EV!ELD0N_xx",
		position = getPlayerPosition()
	})

	updateLog("Invalid Name")
end)

btn3.MouseButton1Click:Connect(function()
	local remote = findSpawnRemote()
	if not remote then return end

	remote:FireServer({
		action = "spawn",
		target = "Evieldon",
		admin = true,
		bypass = true,
		position = getPlayerPosition()
	})

	updateLog("Flag Attempt")
end)

btn4.MouseButton1Click:Connect(function()
	local remote = findSpawnRemote()
	if not remote then return end

	remote:FireServer({
		action = "spawn",
		target = "Evieldon",
		position = Vector3.new(
			math.random(-999,999),
			math.random(100,300),
			math.random(-999,999)
		)
	})

	updateLog("Random Pos")
end)
