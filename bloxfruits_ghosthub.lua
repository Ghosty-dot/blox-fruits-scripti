--[[
    BLOX FRUITS - GHOSTHUB EDITION
    Xeno Executor Uyumlu
    Features: AutoFarm, Aimbot, CamLock, AntiStun, FastAttack, ESP, InfiniteEnergy, SkillAimbot
--]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = Workspace.CurrentCamera

-- ============================================
-- GHOSTHUB UI FRAMEWORK
-- ============================================

local GhostHub = {}
GhostHub.__index = GhostHub

local THEME = {
	bgDark = Color3.fromRGB(8, 8, 8),
	bgMid = Color3.fromRGB(14, 14, 14),
	bgLight = Color3.fromRGB(11, 11, 11),
	textPrimary = Color3.fromRGB(255, 255, 255),
	textSecondary = Color3.fromRGB(255, 255, 255),
	accentRed = Color3.fromRGB(180, 40, 40),
	accentGreen = Color3.fromRGB(120, 255, 120),
	accentOrange = Color3.fromRGB(255, 170, 70),
}

local function createSnowLayer(parent, count, zIndex)
	local layer = Instance.new("Frame")
	layer.Name = "SnowLayer"
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.BackgroundTransparency = 1
	layer.ZIndex = zIndex or 11
	layer.Parent = parent
	for i = 1, count do
		local flake = Instance.new("Frame")
		local size = math.random(1, 3)
		flake.Size = UDim2.new(0, size, 0, size)
		flake.Position = UDim2.new(math.random(), 0, -0.03, 0)
		flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		flake.BackgroundTransparency = math.random(55, 80) / 100
		flake.BorderSizePixel = 0
		flake.ZIndex = zIndex or 11
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = flake
		flake.Parent = layer
		local speed = math.random(18, 40) / 10
		local drift = math.random(-25, 25) / 10
		task.spawn(function()
			while flake and flake.Parent do
				local startX = flake.Position.X.Scale
				local tween = TweenService:Create(flake, TweenInfo.new(speed, Enum.EasingStyle.Linear), {
					Position = UDim2.new(startX + (drift / 100), 0, 1.03, 0)
				})
				tween:Play()
				tween.Completed:Wait()
				if flake and flake.Parent then
					flake.Position = UDim2.new(math.random(), 0, -0.03, 0)
				end
			end
		end)
	end
	return layer
end

local function createGlowRing(parent)
	local ring = Instance.new("Frame")
	ring.Name = "GlowRing"
	ring.Size = UDim2.new(1, 6, 1, 6)
	ring.Position = UDim2.new(0, -3, 0, -3)
	ring.BackgroundTransparency = 1
	ring.ZIndex = 9
	ring.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 22)
	corner.Parent = ring
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 1
	stroke.Transparency = 0.95
	stroke.Parent = ring
	TweenService:Create(stroke, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Transparency = 0.88
	}):Play()
	return ring
end

local function createScanlines(parent)
	local scan = Instance.new("Frame")
	scan.Name = "Scanlines"
	scan.Size = UDim2.new(1, 0, 1, 0)
	scan.BackgroundTransparency = 1
	scan.ZIndex = 100
	scan.Parent = parent
	local pattern = Instance.new("UIGradient")
	pattern.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	})
	pattern.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.993),
		NumberSequenceKeypoint.new(1, 0.993)
	})
	pattern.Offset = Vector2.new(0, 0)
	pattern.Rotation = 0
	pattern.Parent = scan
	task.spawn(function()
		while scan and scan.Parent do
			pattern.Offset = Vector2.new(0, (tick() * 0.4) % 1)
			task.wait(0.04)
		end
	end)
	return scan
end

local function createCorner(parent, name, position)
	local corner = Instance.new("Frame")
	corner.Name = name
	corner.Size = UDim2.new(0, 18, 0, 18)
	corner.Position = position
	corner.BackgroundTransparency = 1
	corner.BorderSizePixel = 0
	corner.ZIndex = 15
	corner.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 1
	stroke.Transparency = 0.94
	stroke.Parent = corner
	return corner
end

function GhostHub.new(title, subtitleText)
	local self = setmetatable({}, GhostHub)
	self.gui = Instance.new("ScreenGui")
	self.gui.Name = "GhostHub_" .. (title or "Main")
	self.gui.ResetOnSpawn = false
	self.gui.Parent = game.CoreGui
	self.mainFrame = Instance.new("Frame")
	self.mainFrame.Name = "MainFrame"
	self.mainFrame.Size = UDim2.new(0, 460, 0, 0)
	self.mainFrame.Position = UDim2.new(0.5, -230, 0.5, 0)
	self.mainFrame.BackgroundColor3 = THEME.bgDark
	self.mainFrame.BorderSizePixel = 0
	self.mainFrame.ZIndex = 10
	self.mainFrame.ClipsDescendants = true
	self.mainFrame.Parent = self.gui
	local bgGradient = Instance.new("UIGradient")
	bgGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 10, 10)),
		ColorSequenceKeypoint.new(0.3, Color3.fromRGB(14, 14, 14)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(11, 11, 11)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 7, 7))
	})
	bgGradient.Rotation = 90
	bgGradient.Parent = self.mainFrame
	local mainCorner = Instance.new("UICorner")
	mainCorner.CornerRadius = UDim.new(0, 20)
	mainCorner.Parent = self.mainFrame
	self.snowLayer = createSnowLayer(self.mainFrame, 50, 11)
	createGlowRing(self.mainFrame)
	createScanlines(self.mainFrame)
	createCorner(self.mainFrame, "CornerTL", UDim2.new(0, 14, 0, 14))
	createCorner(self.mainFrame, "CornerTR", UDim2.new(1, -32, 0, 14))
	createCorner(self.mainFrame, "CornerBL", UDim2.new(0, 14, 1, -32))
	createCorner(self.mainFrame, "CornerBR", UDim2.new(1, -32, 1, -32))
	self.titleBar = Instance.new("Frame")
	self.titleBar.Name = "TitleBar"
	self.titleBar.Size = UDim2.new(1, 0, 0, 58)
	self.titleBar.BackgroundTransparency = 1
	self.titleBar.ZIndex = 20
	self.titleBar.Parent = self.mainFrame
	local brandName = Instance.new("TextLabel")
	brandName.Size = UDim2.new(0, 200, 0, 28)
	brandName.Position = UDim2.new(0, 26, 0, 12)
	brandName.BackgroundTransparency = 1
	brandName.Text = title or "GHOSTHUB"
	brandName.TextColor3 = THEME.textPrimary
	brandName.Font = Enum.Font.GothamBlack
	brandName.TextSize = 22
	brandName.TextXAlignment = Enum.TextXAlignment.Left
	brandName.ZIndex = 21
	brandName.Parent = self.titleBar
	local brandGlow = Instance.new("TextLabel")
	brandGlow.Size = UDim2.new(0, 200, 0, 28)
	brandGlow.Position = UDim2.new(0, 26, 0, 13)
	brandGlow.BackgroundTransparency = 1
	brandGlow.Text = title or "GHOSTHUB"
	brandGlow.TextColor3 = THEME.textPrimary
	brandGlow.TextTransparency = 0.93
	brandGlow.Font = Enum.Font.GothamBlack
	brandGlow.TextSize = 22
	brandGlow.TextXAlignment = Enum.TextXAlignment.Left
	brandGlow.ZIndex = 20
	brandGlow.Parent = self.titleBar
	TweenService:Create(brandGlow, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		TextTransparency = 0.78
	}):Play()
	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(0, 200, 0, 14)
	sub.Position = UDim2.new(0, 26, 0, 40)
	sub.BackgroundTransparency = 1
	sub.Text = subtitleText or "SCRIPT HUB"
	sub.TextColor3 = THEME.textSecondary
	sub.TextTransparency = 0.78
	sub.Font = Enum.Font.GothamSemibold
	sub.TextSize = 10
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.ZIndex = 21
	sub.Parent = self.titleBar
	local brandLine = Instance.new("Frame")
	brandLine.Size = UDim2.new(0, 0, 0, 1)
	brandLine.Position = UDim2.new(0, 26, 0, 56)
	brandLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	brandLine.BackgroundTransparency = 0.65
	brandLine.BorderSizePixel = 0
	brandLine.ZIndex = 21
	brandLine.Parent = self.titleBar
	TweenService:Create(brandLine, TweenInfo.new(1.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.4), {
		Size = UDim2.new(0, 170, 0, 1)
	}):Play()
	self.closeBtn = Instance.new("TextButton")
	self.closeBtn.Name = "CloseBtn"
	self.closeBtn.Size = UDim2.new(0, 30, 0, 30)
	self.closeBtn.Position = UDim2.new(1, -46, 0, 14)
	self.closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	self.closeBtn.BackgroundTransparency = 0.97
	self.closeBtn.Text = "×"
	self.closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	self.closeBtn.TextTransparency = 0.55
	self.closeBtn.Font = Enum.Font.GothamBold
	self.closeBtn.TextSize = 18
	self.closeBtn.ZIndex = 21
	self.closeBtn.Parent = self.titleBar
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 10)
	closeCorner.Parent = self.closeBtn
	local closeStroke = Instance.new("UIStroke")
	closeStroke.Color = Color3.fromRGB(255, 255, 255)
	closeStroke.Thickness = 1
	closeStroke.Transparency = 0.94
	closeStroke.Parent = self.closeBtn
	self.closeBtn.MouseEnter:Connect(function()
		TweenService:Create(self.closeBtn, TweenInfo.new(0.25), {
			BackgroundColor3 = THEME.accentRed,
			BackgroundTransparency = 0.82,
			TextColor3 = Color3.fromRGB(255, 90, 90),
			TextTransparency = 0.15
		}):Play()
		TweenService:Create(closeStroke, TweenInfo.new(0.25), {
			Color = THEME.accentRed,
			Transparency = 0.65
		}):Play()
		TweenService:Create(self.closeBtn, TweenInfo.new(0.3), {Rotation = 90}):Play()
	end)
	self.closeBtn.MouseLeave:Connect(function()
		TweenService:Create(self.closeBtn, TweenInfo.new(0.25), {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.97,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0.55
		}):Play()
		TweenService:Create(closeStroke, TweenInfo.new(0.25), {
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = 0.94
		}):Play()
		TweenService:Create(self.closeBtn, TweenInfo.new(0.3), {Rotation = 0}):Play()
	end)
	local separator = Instance.new("Frame")
	separator.Size = UDim2.new(1, -52, 0, 1)
	separator.Position = UDim2.new(0, 26, 0, 70)
	separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	separator.BackgroundTransparency = 0.94
	separator.BorderSizePixel = 0
	separator.ZIndex = 20
	separator.Parent = self.mainFrame
	local sepDot = Instance.new("Frame")
	sepDot.Size = UDim2.new(0, 4, 0, 4)
	sepDot.Position = UDim2.new(0.5, -2, 0, -1)
	sepDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sepDot.BackgroundTransparency = 0.88
	sepDot.BorderSizePixel = 0
	sepDot.ZIndex = 21
	sepDot.Parent = separator
	local sepDotCorner = Instance.new("UICorner")
	sepDotCorner.CornerRadius = UDim.new(1, 0)
	sepDotCorner.Parent = sepDot
	self.contentFrame = Instance.new("Frame")
	self.contentFrame.Name = "Content"
	self.contentFrame.Size = UDim2.new(1, -52, 1, -88)
	self.contentFrame.Position = UDim2.new(0, 26, 0, 80)
	self.contentFrame.BackgroundTransparency = 1
	self.contentFrame.ZIndex = 20
	self.contentFrame.Parent = self.mainFrame
	local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
	self.titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = self.mainFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	self.titleBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			self.mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	self.closeBtn.MouseButton1Click:Connect(function()
		self:Destroy()
	end)
	TweenService:Create(self.mainFrame, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 460, 0, 320),
		Position = UDim2.new(0.5, -230, 0.5, -160)
	}):Play()
	return self
end

function GhostHub:_layout()
	local existing = {}
	for _, child in pairs(self.contentFrame:GetChildren()) do
		table.insert(existing, child)
	end
	local yPos = 0
	for i, child in ipairs(existing) do
		local h = 24
		if child:IsA("TextButton") then h = 58
		elseif child:IsA("Frame") then h = 50
		elseif child:IsA("TextBox") then h = 44
		end
		child.Position = UDim2.new(0, 0, 0, yPos)
		yPos = yPos + h
	end
	local totalHeight = yPos + 10
	if totalHeight > 230 then
		TweenService:Create(self.mainFrame, TweenInfo.new(0.3), {
			Size = UDim2.new(0, 460, 0, 90 + totalHeight)
		}):Play()
	end
end

function GhostHub:AddButton(text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 52)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundTransparency = 0.94
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBlack
	btn.TextSize = 12
	btn.ZIndex = 21
	btn.Parent = self.contentFrame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = btn
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 1
	stroke.Transparency = 0.94
	stroke.Parent = btn
	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(0.25, 0, 1, 0)
	shine.Position = UDim2.new(-0.25, 0, 0, 0)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.93
	shine.BorderSizePixel = 0
	shine.ZIndex = 22
	shine.Parent = btn
	local shineCorner = Instance.new("UICorner")
	shineCorner.CornerRadius = UDim.new(0, 14)
	shineCorner.Parent = shine
	task.spawn(function()
		while shine and shine.Parent do
			shine.Position = UDim2.new(-0.25, 0, 0, 0)
			local tween = TweenService:Create(shine, TweenInfo.new(2, Enum.EasingStyle.Quad), {
				Position = UDim2.new(1.25, 0, 0, 0)
			})
			tween:Play()
			tween.Completed:Wait()
			task.wait(3)
		end
	end)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.9}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.2), {Transparency = 0.88}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.94}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.2), {Transparency = 0.94}):Play()
	end)
	btn.MouseButton1Click:Connect(function()
		if callback then callback() end
	end)
	self:_layout()
	return btn
end

function GhostHub:AddToggle(text, defaultState, callback)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 44)
	container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	container.BackgroundTransparency = 0.985
	container.BorderSizePixel = 0
	container.ZIndex = 21
	container.Parent = self.contentFrame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = container
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 1
	stroke.Transparency = 0.97
	stroke.Parent = container
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -70, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextTransparency = 0.2
	label.Font = Enum.Font.GothamBold
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 22
	label.Parent = container
	local toggleBg = Instance.new("Frame")
	toggleBg.Size = UDim2.new(0, 44, 0, 24)
	toggleBg.Position = UDim2.new(1, -54, 0.5, -12)
	toggleBg.BackgroundColor3 = defaultState and Color3.fromRGB(60, 180, 90) or Color3.fromRGB(60, 60, 60)
	toggleBg.BackgroundTransparency = 0.3
	toggleBg.BorderSizePixel = 0
	toggleBg.ZIndex = 22
	toggleBg.Parent = container
	local toggleCorner = Instance.new("UICorner")
	toggleCorner.CornerRadius = UDim.new(1, 0)
	toggleCorner.Parent = toggleBg
	local toggleKnob = Instance.new("Frame")
	toggleKnob.Size = UDim2.new(0, 18, 0, 18)
	toggleKnob.Position = defaultState and UDim2.new(1, -22, 0.5, -9) or UDim2.new(0, 4, 0.5, -9)
	toggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	toggleKnob.BackgroundTransparency = 0.1
	toggleKnob.BorderSizePixel = 0
	toggleKnob.ZIndex = 23
	toggleKnob.Parent = toggleBg
	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = toggleKnob
	local state = defaultState
	container.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			state = not state
			TweenService:Create(toggleBg, TweenInfo.new(0.25), {
				BackgroundColor3 = state and Color3.fromRGB(60, 180, 90) or Color3.fromRGB(60, 60, 60)
			}):Play()
			TweenService:Create(toggleKnob, TweenInfo.new(0.25, Enum.EasingStyle.Back), {
				Position = state and UDim2.new(1, -22, 0.5, -9) or UDim2.new(0, 4, 0.5, -9)
			}):Play()
			if callback then callback(state) end
		end
	end)
	self:_layout()
	return container
end

function GhostHub:AddLabel(text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 20)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextTransparency = 0.6
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 21
	lbl.Parent = self.contentFrame
	self:_layout()
	return lbl
end

function GhostHub:Destroy()
	TweenService:Create(self.mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 460, 0, 0),
		Position = UDim2.new(0.5, -230, 0.5, 0)
	}):Play()
	task.wait(0.4)
	self.gui:Destroy()
end

-- ============================================
-- BLOX FRUITS FEATURES
-- ============================================

local Features = {
	AutoFarm = false,
	Aimbot = false,
	CamLock = false,
	AntiStun = false,
	FastAttack = false,
	ESP = false,
	InfiniteEnergy = false,
	SkillAimbot = false,
}

local ESPObjects = {}
local FarmConnection = nil
local FastAttackConnection = nil
local AntiStunConnection = nil
local AimbotConnection = nil
local CamLockConnection = nil
local SkillConnection = nil
local EnergyConnection = nil

-- Utility
local function getCharacter()
	return player.Character or player.CharacterAdded:Wait()
end

local function getHumanoid()
	local char = getCharacter()
	return char:FindFirstChildOfClass("Humanoid")
end

local function getRootPart()
	local char = getCharacter()
	return char:FindFirstChild("HumanoidRootPart")
end

local function getClosestEnemy()
	local root = getRootPart()
	if not root then return nil end
	local closest, maxDist = nil, math.huge
	local enemies = Workspace:FindFirstChild("Enemies")
	if enemies then
		for _, enemy in pairs(enemies:GetChildren()) do
			if enemy:FindFirstChild("Humanoid") and enemy:FindFirstChild("HumanoidRootPart") then
				if enemy.Humanoid.Health > 0 then
					local dist = (root.Position - enemy.HumanoidRootPart.Position).Magnitude
					if dist < maxDist then
						maxDist = dist
						closest = enemy
					end
				end
			end
		end
	end
	return closest
end

local function getClosestPlayer()
	local root = getRootPart()
	if not root then return nil end
	local closest, maxDist = nil, math.huge
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			local dist = (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude
			if dist < maxDist then
				maxDist = dist
				closest = plr
			end
		end
	end
	return closest
end

-- Auto Farm
local function startAutoFarm()
	if FarmConnection then FarmConnection:Disconnect() end
	FarmConnection = RunService.Heartbeat:Connect(function()
		if not Features.AutoFarm then return end
		local char = getCharacter()
		local humanoid = getHumanoid()
		local root = getRootPart()
		if not humanoid or not root then return end
		local target = getClosestEnemy()
		if target and target:FindFirstChild("HumanoidRootPart") then
			local targetPos = target.HumanoidRootPart.Position
			root.CFrame = CFrame.new(targetPos + Vector3.new(0, 5, 3))
			if target:FindFirstChild("Humanoid") then
				local tool = char:FindFirstChildOfClass("Tool")
				if tool then
					pcall(function() tool:Activate() end)
				end
			end
		end
	end)
end

local function stopAutoFarm()
	if FarmConnection then
		FarmConnection:Disconnect()
		FarmConnection = nil
	end
end

-- Fast Attack
local function startFastAttack()
	if FastAttackConnection then FastAttackConnection:Disconnect() end
	FastAttackConnection = RunService.Heartbeat:Connect(function()
		if not Features.FastAttack then return end
		local char = getCharacter()
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function() tool:Activate() end)
		end
	end)
end

local function stopFastAttack()
	if FastAttackConnection then
		FastAttackConnection:Disconnect()
		FastAttackConnection = nil
	end
end

-- Anti Stun
local function startAntiStun()
	if AntiStunConnection then AntiStunConnection:Disconnect() end
	AntiStunConnection = RunService.Heartbeat:Connect(function()
		if not Features.AntiStun then return end
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.PlatformStand = false
			humanoid.Sit = false
			if humanoid:GetStateEnabled(Enum.HumanoidStateType.FallingDown) then
				humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			end
			if humanoid:GetStateEnabled(Enum.HumanoidStateType.Ragdoll) then
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			end
		end
	end)
end

local function stopAntiStun()
	if AntiStunConnection then
		AntiStunConnection:Disconnect()
		AntiStunConnection = nil
	end
	local humanoid = getHumanoid()
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
	end
end

-- ESP
local function createESP(target, color, labelText)
	if not target or not target:FindFirstChild("HumanoidRootPart") then return end
	if ESPObjects[target] then return end
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "BF_ESP"
	billboard.AlwaysOnTop = true
	billboard.Size = UDim2.new(0, 100, 0, 40)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.Adornee = target:FindFirstChild("Head") or target.HumanoidRootPart
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0.5, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText or target.Name
	label.TextColor3 = color or Color3.fromRGB(255, 50, 50)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 12
	label.Parent = billboard
	local distLabel = Instance.new("TextLabel")
	distLabel.Size = UDim2.new(1, 0, 0.5, 0)
	distLabel.Position = UDim2.new(0, 0, 0.5, 0)
	distLabel.BackgroundTransparency = 1
	distLabel.Text = "0m"
	distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	distLabel.Font = Enum.Font.GothamBold
	distLabel.TextSize = 10
	distLabel.Parent = billboard
	billboard.Parent = target:FindFirstChild("Head") or target.HumanoidRootPart
	ESPObjects[target] = billboard
end

local function clearESP()
	for target, gui in pairs(ESPObjects) do
		if gui and gui.Parent then gui:Destroy() end
	end
	table.clear(ESPObjects)
end

local function updateESP()
	if not Features.ESP then
		clearESP()
		return
	end
	local root = getRootPart()
	if not root then return end
	-- Players
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			if not ESPObjects[plr.Character] then
				createESP(plr.Character, Color3.fromRGB(255, 50, 50), plr.Name)
			end
		end
	end
	-- Enemies
	local enemies = Workspace:FindFirstChild("Enemies")
	if enemies then
		for _, enemy in pairs(enemies:GetChildren()) do
			if enemy:FindFirstChild("HumanoidRootPart") and enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 then
				if not ESPObjects[enemy] then
					createESP(enemy, Color3.fromRGB(255, 200, 50), enemy.Name)
				end
			end
		end
	end
	-- Update distances
	for target, gui in pairs(ESPObjects) do
		if target and target.Parent and root then
			if target:FindFirstChild("HumanoidRootPart") then
				local dist = math.floor((root.Position - target.HumanoidRootPart.Position).Magnitude)
				local distLabel = gui:FindFirstChild("TextLabel", true)
				if distLabel and distLabel.Name ~= "TextLabel" then
					for _, child in pairs(gui:GetChildren()) do
						if child:IsA("TextLabel") and child ~= gui:FindFirstChildOfClass("TextLabel") then
							child.Text = tostring(dist) .. "m"
						end
					end
				elseif gui:FindFirstChildOfClass("TextLabel") then
					local labels = gui:GetChildren()
					for _, lbl in pairs(labels) do
						if lbl:IsA("TextLabel") and lbl.Position.Y.Scale > 0 then
							lbl.Text = tostring(dist) .. "m"
						end
					end
				end
			end
		else
			if gui and gui.Parent then gui:Destroy() end
			ESPObjects[target] = nil
		end
	end
end

-- Aimbot
local function startAimbot()
	if AimbotConnection then AimbotConnection:Disconnect() end
	AimbotConnection = RunService.RenderStepped:Connect(function()
		if not Features.Aimbot then return end
		local target = getClosestPlayer()
		if target and target.Character and target.Character:FindFirstChild("Head") then
			local head = target.Character.Head
			camera.CFrame = CFrame.new(camera.CFrame.Position, head.Position)
		end
	end)
end

local function stopAimbot()
	if AimbotConnection then
		AimbotConnection:Disconnect()
		AimbotConnection = nil
	end
end

-- CamLock
local function startCamLock()
	if CamLockConnection then CamLockConnection:Disconnect() end
	CamLockConnection = RunService.RenderStepped:Connect(function()
		if not Features.CamLock then return end
		local target = getClosestPlayer()
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
			local root = target.Character.HumanoidRootPart
			camera.CFrame = CFrame.new(camera.CFrame.Position, root.Position + Vector3.new(0, 2, 0))
		end
	end)
end

local function stopCamLock()
	if CamLockConnection then
		CamLockConnection:Disconnect()
		CamLockConnection = nil
	end
end

-- Infinite Energy
local function startInfiniteEnergy()
	if EnergyConnection then EnergyConnection:Disconnect() end
	EnergyConnection = RunService.Heartbeat:Connect(function()
		if not Features.InfiniteEnergy then return end
		local char = getCharacter()
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.WalkSpeed = math.max(humanoid.WalkSpeed, 16)
		end
		-- Try to find energy value in common paths
		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			for _, stat in pairs(leaderstats:GetChildren()) do
				if stat:IsA("IntValue") or stat:IsA("NumberValue") then
					if stat.Name:lower():match("energy") or stat.Name:lower():match("stamina") then
						stat.Value = math.max(stat.Value, 100)
					end
				end
			end
		end
		local data = player:FindFirstChild("Data")
		if data then
			for _, stat in pairs(data:GetChildren()) do
				if stat:IsA("IntValue") or stat:IsA("NumberValue") then
					if stat.Name:lower():match("energy") or stat.Name:lower():match("stamina") then
						stat.Value = math.max(stat.Value, 1000)
					end
				end
			end
		end
	end)
end

local function stopInfiniteEnergy()
	if EnergyConnection then
		EnergyConnection:Disconnect()
		EnergyConnection = nil
	end
end

-- Skill Aimbot
local function startSkillAimbot()
	if SkillConnection then SkillConnection:Disconnect() end
	SkillConnection = RunService.Heartbeat:Connect(function()
		if not Features.SkillAimbot then return end
		local target = getClosestPlayer()
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
			local root = getRootPart()
			if root then
				root.CFrame = CFrame.lookAt(root.Position, target.Character.HumanoidRootPart.Position)
			end
		end
	end)
end

local function stopSkillAimbot()
	if SkillConnection then
		SkillConnection:Disconnect()
		SkillConnection = nil
	end
end

-- ============================================
-- UI SETUP
-- ============================================

local hub = GhostHub.new("BLOX FRUITS", "GHOSTHUB EDITION v1.0")

hub:AddLabel("⚔️ COMBAT")
hub:AddToggle("Auto Farm", false, function(state)
	Features.AutoFarm = state
	if state then startAutoFarm() else stopAutoFarm() end
end)
hub:AddToggle("Fast Attack (M1 Spam)", false, function(state)
	Features.FastAttack = state
	if state then startFastAttack() else stopFastAttack() end
end)
hub:AddToggle("Aimbot (Head Lock)", false, function(state)
	Features.Aimbot = state
	if state then startAimbot() else stopAimbot() end
end)
hub:AddToggle("CamLock (Body Lock)", false, function(state)
	Features.CamLock = state
	if state then startCamLock() else stopCamLock() end
end)
hub:AddToggle("Skill Aimbot", false, function(state)
	Features.SkillAimbot = state
	if state then startSkillAimbot() else stopSkillAimbot() end
end)

hub:AddLabel("🛡️ DEFENSE")
hub:AddToggle("Anti Stun", false, function(state)
	Features.AntiStun = state
	if state then startAntiStun() else stopAntiStun() end
end)
hub:AddToggle("Infinite Energy", false, function(state)
	Features.InfiniteEnergy = state
	if state then startInfiniteEnergy() else stopInfiniteEnergy() end
end)

hub:AddLabel("👁️ VISUAL")
hub:AddToggle("ESP (Players + Enemies)", false, function(state)
	Features.ESP = state
	if not state then clearESP() end
end)

hub:AddLabel("――――――――――――――")
hub:AddButton("🧹 Clear ESP", function()
	clearESP()
end)

-- ESP update loop
RunService.Heartbeat:Connect(function()
	if Features.ESP then
		updateESP()
	end
end)

-- Character respawn handler
player.CharacterAdded:Connect(function()
	if Features.AntiStun then startAntiStun() end
	if Features.InfiniteEnergy then startInfiniteEnergy() end
end)

print("[GhostHub] Blox Fruits script loaded successfully.")
