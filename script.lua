-- Bơ Hub | Glassmorphism UI + Fly + Auto Farm Boss (No Gradient)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

if ParentGui:FindFirstChild("BoHubGlassUI") then
	ParentGui.BoHubGlassUI:Destroy()
end

local ASSETS = {
	ToggleCircleImage = "rbxassetid://126026720634121",
	AvocadoIcon = "rbxassetid://126026720634121",
	SearchIcon = "rbxassetid://6031154871"
}

local THEME = {
	Accent = Color3.fromRGB(145, 224, 58),
	AccentMuted = Color3.fromRGB(88, 138, 42),
	OuterGlass = Color3.fromRGB(16, 28, 22),
	PanelBg = Color3.fromRGB(10, 13, 12),
	CardBg = Color3.fromRGB(22, 26, 24),
	InputBg = Color3.fromRGB(32, 38, 35),
	TextMain = Color3.fromRGB(243, 244, 246),
	TextMuted = Color3.fromRGB(156, 163, 175)
}

local Config = {
	FlyHeight = 35,  -- Giá trị slider dùng chung (hiện tại: chiều cao farm)
}

-- ==========================================
-- SCREEN GUI
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BoHubGlassUI"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- ==========================================
-- THÔNG BÁO
-- ==========================================
local NotifyContainer = Instance.new("Frame", ScreenGui)
NotifyContainer.Name = "NotifyContainer"
NotifyContainer.AnchorPoint = Vector2.new(1, 1)
NotifyContainer.Position = UDim2.new(1, -14, 1, -14)
NotifyContainer.Size = UDim2.new(0, 220, 0, 180)
NotifyContainer.BackgroundTransparency = 1

local NotifyLayout = Instance.new("UIListLayout", NotifyContainer)
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.Padding = UDim.new(0, 6)
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function ShowNotification(titleText, messageText, duration)
	local stayTime = duration or 3
	local Toast = Instance.new("Frame", NotifyContainer)
	Toast.Size = UDim2.new(0, 215, 0, 44)
	Toast.BackgroundColor3 = THEME.CardBg
	Toast.BackgroundTransparency = 1
	Toast.BorderSizePixel = 0
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 6)

	local ToastStroke = Instance.new("UIStroke", Toast)
	ToastStroke.Thickness = 1
	ToastStroke.Color = Color3.fromRGB(205, 235, 210)
	ToastStroke.Transparency = 1

	local ToastIcon = Instance.new("ImageLabel", Toast)
	ToastIcon.Size = UDim2.new(0, 16, 0, 16)
	ToastIcon.Position = UDim2.new(0, 8, 0, 6)
	ToastIcon.BackgroundTransparency = 1
	ToastIcon.Image = ASSETS.AvocadoIcon
	ToastIcon.ImageTransparency = 1
	ToastIcon.ScaleType = Enum.ScaleType.Fit

	local ToastTitle = Instance.new("TextLabel", Toast)
	ToastTitle.Size = UDim2.new(1, -34, 0, 16)
	ToastTitle.Position = UDim2.new(0, 28, 0, 6)
	ToastTitle.BackgroundTransparency = 1
	ToastTitle.Text = titleText or "Bơ Hub"
	ToastTitle.TextColor3 = THEME.Accent
	ToastTitle.TextTransparency = 1
	ToastTitle.Font = Enum.Font.GothamBold
	ToastTitle.TextSize = 11
	ToastTitle.TextXAlignment = Enum.TextXAlignment.Left

	local ToastMsg = Instance.new("TextLabel", Toast)
	ToastMsg.Size = UDim2.new(1, -16, 0, 16)
	ToastMsg.Position = UDim2.new(0, 8, 0, 24)
	ToastMsg.BackgroundTransparency = 1
	ToastMsg.Text = messageText or ""
	ToastMsg.TextColor3 = THEME.TextMain
	ToastMsg.TextTransparency = 1
	ToastMsg.Font = Enum.Font.GothamMedium
	ToastMsg.TextSize = 10.5
	ToastMsg.TextXAlignment = Enum.TextXAlignment.Left
	ToastMsg.TextTruncate = Enum.TextTruncate.AtEnd

	local fadeIn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(Toast, fadeIn, { BackgroundTransparency = 0.18 }):Play()
	TweenService:Create(ToastStroke, fadeIn, { Transparency = 0.72 }):Play()
	TweenService:Create(ToastIcon, fadeIn, { ImageTransparency = 0 }):Play()
	TweenService:Create(ToastTitle, fadeIn, { TextTransparency = 0 }):Play()
	TweenService:Create(ToastMsg, fadeIn, { TextTransparency = 0 }):Play()

	task.delay(stayTime, function()
		if not Toast or not Toast.Parent then return end
		local fadeOut = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(Toast, fadeOut, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(ToastStroke, fadeOut, { Transparency = 1 }):Play()
		TweenService:Create(ToastIcon, fadeOut, { ImageTransparency = 1 }):Play()
		TweenService:Create(ToastTitle, fadeOut, { TextTransparency = 1 }):Play()
		local lastTween = TweenService:Create(ToastMsg, fadeOut, { TextTransparency = 1 })
		lastTween:Play()
		lastTween.Completed:Connect(function()
			if Toast then Toast:Destroy() end
		end)
	end)
end

-- ==========================================
-- HÀM KÉO THẢ (ĐÃ FIX MEMORY LEAK)
-- ==========================================
local function makeDraggable(handle, target, onClick)
	local dragging = false
	local activeInput = nil
	local dragStart, startPos
	local moved = false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			activeInput = input
			dragStart = input.Position
			startPos = target.Position
		end
	end)

	-- Dùng InputChanged global + InputEnded global (không leak per-press)
	UserInputService.InputChanged:Connect(function(input)
		if not dragging or not activeInput then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		if input.UserInputType == Enum.UserInputType.Touch and input ~= activeInput then return end

		local delta = input.Position - dragStart
		if delta.Magnitude > 6 then moved = true end
		target.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end)

	UserInputService.InputEnded:Connect(function(input)
		if not activeInput then return end
		if input ~= activeInput then return end
		if dragging then
			dragging = false
			local wasMoved = moved
			moved = false
			local cb = onClick
			activeInput = nil
			if not wasMoved and cb then cb() end
		else
			activeInput = nil
		end
	end)
end

-- ==========================================
-- NÚT TRÒN TOGGLE
-- ==========================================
local ToggleBtn = Instance.new("ImageButton")
ToggleBtn.Name = "ToggleCircleButton"
ToggleBtn.Size = UDim2.new(0, 54, 0, 54)
ToggleBtn.Position = UDim2.new(0, 18, 0, 72)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(18, 24, 20)
ToggleBtn.BackgroundTransparency = 0.15
ToggleBtn.Image = ASSETS.ToggleCircleImage
ToggleBtn.ScaleType = Enum.ScaleType.Crop
ToggleBtn.AutoButtonColor = false
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

-- ==========================================
-- MAIN FRAME
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Size = UDim2.new(0, 460, 0, 285)
MainFrame.Position = UDim2.new(0.5, 0, 0.53, 0)
MainFrame.BackgroundColor3 = THEME.OuterGlass
MainFrame.BackgroundTransparency = 0.60
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local SizeConstraint = Instance.new("UISizeConstraint", MainFrame)
SizeConstraint.MaxSize = Vector2.new(520, 320)
SizeConstraint.MinSize = Vector2.new(310, 220)

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local OuterStroke = Instance.new("UIStroke", MainFrame)
OuterStroke.Thickness = 1.2
OuterStroke.Color = Color3.fromRGB(205, 235, 210)
OuterStroke.Transparency = 0.45
OuterStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local InnerRim = Instance.new("Frame", MainFrame)
InnerRim.Size = UDim2.new(1, -2, 1, -2)
InnerRim.Position = UDim2.new(0, 1, 0, 1)
InnerRim.BackgroundTransparency = 1
InnerRim.ZIndex = 2
Instance.new("UICorner", InnerRim).CornerRadius = UDim.new(0, 7)
local InnerRimStroke = Instance.new("UIStroke", InnerRim)
InnerRimStroke.Thickness = 1
InnerRimStroke.Color = Color3.fromRGB(255, 255, 255)
InnerRimStroke.Transparency = 0.84

local Topbar = Instance.new("Frame", MainFrame)
Topbar.Name = "Topbar"
Topbar.Size = UDim2.new(1, 0, 0, 30)
Topbar.BackgroundTransparency = 1
Topbar.ZIndex = 3

local BrandIcon = Instance.new("ImageLabel", Topbar)
BrandIcon.Size = UDim2.new(0, 20, 0, 20)
BrandIcon.Position = UDim2.new(0, 8, 0.5, -10)
BrandIcon.BackgroundTransparency = 1
BrandIcon.Image = ASSETS.AvocadoIcon
BrandIcon.ScaleType = Enum.ScaleType.Crop
Instance.new("UICorner", BrandIcon).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel", Topbar)
TitleLabel.Size = UDim2.new(1, -16, 1, 0)
TitleLabel.Position = UDim2.new(0, 8, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.RichText = true
TitleLabel.Text = '<font color="#91E03A"><b>Bơ Hub</b></font> <font color="#F3F4F6">: Glass UI</font>'
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Center

-- BODY PANELS
local Body = Instance.new("Frame", MainFrame)
Body.Size = UDim2.new(1, -12, 1, -36)
Body.Position = UDim2.new(0, 6, 0, 30)
Body.BackgroundTransparency = 1
Body.ZIndex = 3

local Sidebar = Instance.new("Frame", Body)
Sidebar.Size = UDim2.new(0, 135, 1, 0)
Sidebar.BackgroundColor3 = THEME.PanelBg
Sidebar.BackgroundTransparency = 0.16
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 5)
local SideStroke = Instance.new("UIStroke", Sidebar)
SideStroke.Thickness = 1
SideStroke.Color = Color3.fromRGB(255, 255, 255)
SideStroke.Transparency = 0.85

local SearchFrame = Instance.new("Frame", Sidebar)
SearchFrame.Size = UDim2.new(1, -10, 0, 24)
SearchFrame.Position = UDim2.new(0, 5, 0, 6)
SearchFrame.BackgroundColor3 = Color3.fromRGB(22, 26, 24)
Instance.new("UICorner", SearchFrame).CornerRadius = UDim.new(0, 4)
local SearchStroke = Instance.new("UIStroke", SearchFrame)
SearchStroke.Thickness = 1
SearchStroke.Color = Color3.fromRGB(255, 255, 255)
SearchStroke.Transparency = 0.86

local SearchImg = Instance.new("ImageLabel", SearchFrame)
SearchImg.Size = UDim2.new(0, 12, 0, 12)
SearchImg.Position = UDim2.new(0, 6, 0.5, -6)
SearchImg.BackgroundTransparency = 1
SearchImg.Image = ASSETS.SearchIcon
SearchImg.ImageColor3 = THEME.TextMuted

local SearchBox = Instance.new("TextBox", SearchFrame)
SearchBox.Size = UDim2.new(1, -24, 1, 0)
SearchBox.Position = UDim2.new(0, 22, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.PlaceholderText = "Tìm mục..."
SearchBox.PlaceholderColor3 = THEME.TextMuted
SearchBox.Text = ""
SearchBox.TextColor3 = THEME.TextMain
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.TextSize = 10.5
SearchBox.TextXAlignment = Enum.TextXAlignment.Left

local TabBtn = Instance.new("TextButton", Sidebar)
TabBtn.Size = UDim2.new(1, -10, 0, 28)
TabBtn.Position = UDim2.new(0, 5, 0, 36)
TabBtn.BackgroundTransparency = 1
TabBtn.Text = "   Bay & Auto Farm"
TabBtn.TextColor3 = THEME.TextMain
TabBtn.Font = Enum.Font.GothamBold
TabBtn.TextSize = 11.5
TabBtn.TextXAlignment = Enum.TextXAlignment.Left

local ActiveBar = Instance.new("Frame", TabBtn)
ActiveBar.Size = UDim2.new(0, 3, 0, 16)
ActiveBar.Position = UDim2.new(0, 2, 0.5, -8)
ActiveBar.BackgroundColor3 = THEME.Accent
ActiveBar.BorderSizePixel = 0
Instance.new("UICorner", ActiveBar).CornerRadius = UDim.new(1, 0)

local ContentPanel = Instance.new("Frame", Body)
ContentPanel.Size = UDim2.new(1, -141, 1, 0)
ContentPanel.Position = UDim2.new(0, 141, 0, 0)
ContentPanel.BackgroundColor3 = THEME.PanelBg
ContentPanel.BackgroundTransparency = 0.16
ContentPanel.BorderSizePixel = 0
Instance.new("UICorner", ContentPanel).CornerRadius = UDim.new(0, 5)
local ContentStroke = Instance.new("UIStroke", ContentPanel)
ContentStroke.Thickness = 1
ContentStroke.Color = Color3.fromRGB(255, 255, 255)
ContentStroke.Transparency = 0.85

local SectionHeader = Instance.new("Frame", ContentPanel)
SectionHeader.Size = UDim2.new(1, 0, 0, 28)
SectionHeader.BackgroundTransparency = 1

local SectionTitle = Instance.new("TextLabel", SectionHeader)
SectionTitle.Size = UDim2.new(1, -20, 1, 0)
SectionTitle.Position = UDim2.new(0, 10, 0, 0)
SectionTitle.BackgroundTransparency = 1
SectionTitle.Text = "Bay & Auto Farm Boss"
SectionTitle.TextColor3 = THEME.TextMain
SectionTitle.Font = Enum.Font.GothamBold
SectionTitle.TextSize = 12
SectionTitle.TextXAlignment = Enum.TextXAlignment.Left

local Divider = Instance.new("Frame", ContentPanel)
Divider.Size = UDim2.new(1, 0, 0, 1)
Divider.Position = UDim2.new(0, 0, 0, 28)
Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Divider.BackgroundTransparency = 0.90
Divider.BorderSizePixel = 0

local ScrollList = Instance.new("ScrollingFrame", ContentPanel)
ScrollList.Size = UDim2.new(1, -12, 1, -34)
ScrollList.Position = UDim2.new(0, 6, 0, 32)
ScrollList.BackgroundTransparency = 1
ScrollList.BorderSizePixel = 0
ScrollList.ScrollBarThickness = 3
ScrollList.ScrollBarImageColor3 = Color3.fromRGB(180, 180, 180)
ScrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollList.ScrollingDirection = Enum.ScrollingDirection.Y

local UIList = Instance.new("UIListLayout", ScrollList)
UIList.Padding = UDim.new(0, 6)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

-- ==========================================
-- SLIDER (ĐÃ FIX: phân biệt scroll dọc vs kéo ngang)
-- ==========================================
local function CreateSlider(titleText, minVal, maxVal, defaultVal, callback)
	local currentVal = math.clamp(defaultVal or minVal, minVal, maxVal)

	local Card = Instance.new("Frame", ScrollList)
	Card.Size = UDim2.new(1, -4, 0, 48)
	Card.BackgroundColor3 = THEME.CardBg
	Card.BackgroundTransparency = 0.1
	Card.BorderSizePixel = 0
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)
	local CardStroke = Instance.new("UIStroke", Card)
	CardStroke.Thickness = 1
	CardStroke.Color = Color3.fromRGB(255, 255, 255)
	CardStroke.Transparency = 0.91

	local Label = Instance.new("TextLabel", Card)
	Label.Size = UDim2.new(1, -95, 0, 20)
	Label.Position = UDim2.new(0, 10, 0, 5)
	Label.BackgroundTransparency = 1
	Label.Text = titleText
	Label.TextColor3 = THEME.TextMain
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 11.5
	Label.TextXAlignment = Enum.TextXAlignment.Left

	local ValueBox = Instance.new("TextLabel", Card)
	ValueBox.Size = UDim2.new(0, 74, 0, 19)
	ValueBox.Position = UDim2.new(1, -84, 0, 6)
	ValueBox.BackgroundColor3 = THEME.InputBg
	ValueBox.Text = tostring(currentVal)
	ValueBox.TextColor3 = THEME.TextMain
	ValueBox.Font = Enum.Font.GothamBold
	ValueBox.TextSize = 10.5
	Instance.new("UICorner", ValueBox).CornerRadius = UDim.new(0, 4)

	local TrackBg = Instance.new("Frame", Card)
	TrackBg.Size = UDim2.new(1, -20, 0, 4)
	TrackBg.Position = UDim2.new(0, 10, 0, 34)
	TrackBg.BackgroundColor3 = Color3.fromRGB(40, 44, 42)
	TrackBg.BorderSizePixel = 0
	Instance.new("UICorner", TrackBg).CornerRadius = UDim.new(1, 0)

	local pct0 = (currentVal - minVal) / (maxVal - minVal)
	local TrackFill = Instance.new("Frame", TrackBg)
	TrackFill.Size = UDim2.new(pct0, 0, 1, 0)
	TrackFill.BackgroundColor3 = THEME.AccentMuted
	TrackFill.BorderSizePixel = 0
	Instance.new("UICorner", TrackFill).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame", TrackBg)
	Knob.Size = UDim2.new(0, 9, 0, 9)
	Knob.Position = UDim2.new(pct0, -4, 0.5, -4)
	Knob.BackgroundColor3 = THEME.Accent
	Knob.BorderSizePixel = 0
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	local Hitbox = Instance.new("TextButton", Card)
	Hitbox.Size = UDim2.new(1, -16, 0, 20)
	Hitbox.Position = UDim2.new(0, 8, 0, 26)
	Hitbox.BackgroundTransparency = 1
	Hitbox.Text = ""

	local function updateFromX(posX)
		local absX = TrackBg.AbsolutePosition.X
		local absW = TrackBg.AbsoluteSize.X
		if absW <= 0 then return end
		local pct = math.clamp((posX - absX) / absW, 0, 1)
		local val = math.floor((minVal + (maxVal - minVal) * pct) + 0.5)
		TrackFill.Size = UDim2.new(pct, 0, 1, 0)
		Knob.Position = UDim2.new(pct, -4, 0.5, -4)
		ValueBox.Text = tostring(val)
		if callback then callback(val) end
	end

	-- state per-slider
	local activeInput = nil
	local startPos = nil
	local mode = nil -- "undecided" | "slide" | "cancelled"

	local function endSlide()
		if activeInput and mode == "undecided" then
			-- Tap: không di chuyển -> set theo vị trí chạm
			updateFromX(startPos.X)
		end
		activeInput = nil
		startPos = nil
		mode = nil
	end

	Hitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input
			startPos = input.Position
			mode = "undecided"
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not activeInput then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		if input.UserInputType == Enum.UserInputType.Touch and input ~= activeInput then return end

		local delta = input.Position - startPos
		if mode == "undecided" then
			if delta.Magnitude > 8 then
				-- Quyết định: ngang = slider, dọc = scroll
				if math.abs(delta.X) >= math.abs(delta.Y) * 0.6 then
					mode = "slide"
				else
					mode = "cancelled"
				end
			end
		end
		if mode == "slide" then
			updateFromX(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if activeInput and input == activeInput then
			endSlide()
		end
	end)
end

-- ==========================================
-- TOGGLE
-- ==========================================
local function CreateToggle(titleText, defaultState, callback)
	local state = defaultState or false

	local Card = Instance.new("Frame", ScrollList)
	Card.Size = UDim2.new(1, -4, 0, 34)
	Card.BackgroundColor3 = THEME.CardBg
	Card.BackgroundTransparency = 0.1
	Card.BorderSizePixel = 0
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)
	local CardStroke = Instance.new("UIStroke", Card)
	CardStroke.Thickness = 1
	CardStroke.Color = Color3.fromRGB(255, 255, 255)
	CardStroke.Transparency = 0.91

	local Label = Instance.new("TextLabel", Card)
	Label.Size = UDim2.new(1, -40, 1, 0)
	Label.Position = UDim2.new(0, 10, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = titleText
	Label.TextColor3 = THEME.TextMain
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 11.5
	Label.TextXAlignment = Enum.TextXAlignment.Left

	local BoxBtn = Instance.new("TextButton", Card)
	BoxBtn.Size = UDim2.new(0, 18, 0, 18)
	BoxBtn.Position = UDim2.new(1, -28, 0.5, -9)
	BoxBtn.BackgroundTransparency = 1
	BoxBtn.Text = ""
	BoxBtn.AutoButtonColor = false
	Instance.new("UICorner", BoxBtn).CornerRadius = UDim.new(0, 3)

	local BoxStroke = Instance.new("UIStroke", BoxBtn)
	BoxStroke.Thickness = 1.4
	BoxStroke.Color = state and THEME.Accent or THEME.TextMuted
	BoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local InnerFill = Instance.new("Frame", BoxBtn)
	InnerFill.AnchorPoint = Vector2.new(0.5, 0.5)
	InnerFill.Position = UDim2.new(0.5, 0, 0.5, 0)
	InnerFill.Size = state and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
	InnerFill.BackgroundColor3 = THEME.Accent
	InnerFill.BorderSizePixel = 0
	Instance.new("UICorner", InnerFill).CornerRadius = UDim.new(0, 2)

	local function applyState()
		local targetSize = state and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
		TweenService:Create(InnerFill, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Size = targetSize }):Play()
		TweenService:Create(BoxStroke, TweenInfo.new(0.14), { Color = state and THEME.Accent or THEME.TextMuted }):Play()
	end

	BoxBtn.MouseButton1Click:Connect(function()
		state = not state
		applyState()
		if callback then callback(state) end
	end)

	return {
		SetState = function(v) state = v; applyState(); end
	}
end

-- ==========================================
-- ================= HỆ THỐNG BAY ==========
-- ==========================================
local FLY_SPEED = 60

local Fly = {
	Enabled = false,
	CurrentChar = nil,
	BodyPosition = nil,
	BodyGyro = nil,
	CurrentBoss = nil,
	LastBossCheck = 0,
	BossCheckInterval = 0.4,
	CachedMotors = nil,
	CachedMotorsChar = nil
}
local Farm = { Enabled = false }

local POSE_MAP = {
	["Left Leg"]       = CFrame.Angles(math.rad(80), 0, 0),
	["Right Leg"]      = CFrame.Angles(math.rad(80), 0, 0),
	["LeftUpperLeg"]   = CFrame.Angles(math.rad(80), 0, 0),
	["RightUpperLeg"]  = CFrame.Angles(math.rad(80), 0, 0),
}

local function getCharacter()
	local char = LocalPlayer.Character
	if not char then return nil end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not humanoid or humanoid.Health <= 0 then return nil end
	return char, hrp, humanoid
end

-- ---- Setup fly khi bật / respawn ----
local function setupFlyForChar(char, hrp, humanoid)
	Fly.CurrentChar = char
	Fly.CachedMotors = nil
	Fly.CachedMotorsChar = nil

	-- Tắt animation chạy
	for _, t in ipairs(humanoid:GetPlayingAnimationTracks()) do
		pcall(function() t:Stop(0) end)
	end

	humanoid.PlatformStand = true
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false

	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			pcall(function()
				p.CanCollide = false
				p.CanTouch = false
			end)
		end
	end

	-- BodyPosition giữ vị trí
	local bp = Instance.new("BodyPosition")
	bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bp.P = 12000
	bp.D = 700
	bp.Position = hrp.Position
	bp.Parent = hrp
	Fly.BodyPosition = bp

	-- BodyGyro giữ hướng
	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bg.P = 5000
	bg.D = 400
	bg.CFrame = hrp.CFrame
	bg.Parent = hrp
	Fly.BodyGyro = bg
end

local function clearFly(char)
	if Fly.BodyPosition then
		pcall(function() Fly.BodyPosition:Destroy() end)
		Fly.BodyPosition = nil
	end
	if Fly.BodyGyro then
		pcall(function() Fly.BodyGyro:Destroy() end)
		Fly.BodyGyro = nil
	end

	Fly.CurrentChar = nil
	Fly.CachedMotors = nil
	Fly.CachedMotorsChar = nil

	if char then
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			pcall(function()
				humanoid.PlatformStand = false
				humanoid.WalkSpeed = 16
				humanoid.JumpPower = 50
				humanoid.JumpHeight = 7.2
				humanoid.AutoRotate = true
			end)
		end
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				pcall(function()
					p.CanCollide = true
					p.CanTouch = true
				end)
			elseif p:IsA("Motor6D") then
				pcall(function() p.Transform = CFrame.new() end)
			end
		end
	end
end

-- ---- Pose co chân (override animation, chạy sau animation priority) ----
RunService:BindToRenderStep("BoHubFlyPose", 2001, function()
	if not Fly.Enabled then return end
	local char = LocalPlayer.Character
	if not char then return end

	if Fly.CachedMotorsChar ~= char then
		Fly.CachedMotorsChar = char
		Fly.CachedMotors = {}
		for _, m in ipairs(char:GetDescendants()) do
			if m:IsA("Motor6D") and m.Part1 and POSE_MAP[m.Part1.Name] then
				table.insert(Fly.CachedMotors, m)
			end
		end
	end

	if Fly.CachedMotors then
		for _, m in ipairs(Fly.CachedMotors) do
			if m.Parent then
				m.Transform = POSE_MAP[m.Part1.Name]
			end
		end
	end
end)

-- ---- Điều khiển bay bằng phím (PC) + thumbstick (mobile) ----
local function getMoveInput(camera, humanoid)
	local dir = Vector3.zero

	-- Ưu tiên hướng di chuyển từ humanoid (mobile thumbstick vẫn cập nhật MoveDirection)
	if humanoid.MoveDirection.Magnitude > 0.05 then
		local md = humanoid.MoveDirection
		dir = Vector3.new(md.X, 0, md.Z)
	else
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
		dir = Vector3.new(dir.X, 0, dir.Z)
	end

	if dir.Magnitude > 0.05 then dir = dir.Unit end

	-- Lên / xuống
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
		dir += Vector3.new(0, 1, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
		dir -= Vector3.new(0, 1, 0)
	end

	if dir.Magnitude > 0 then dir = dir.Unit end
	return dir
end

-- ---- Đọc level người chơi ----
local function getPlayerLevel()
	local data = LocalPlayer:FindFirstChild("Data")
	if data then
		for _, nm in ipairs({"Level", "level", "Lv", "lv"}) do
			local v = data:FindFirstChild(nm)
			if v and v:IsA("ValueBase") then
				local n = tonumber(v.Value)
				if n then return n end
			end
		end
	end
	for _, nm in ipairs({"Level", "level", "Lv"}) do
		local a = LocalPlayer:GetAttribute(nm)
		if type(a) == "number" then return a end
	end
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if ls then
		local lv = ls:FindFirstChild("Level") or ls:FindFirstChild("level")
		if lv and lv:IsA("ValueBase") then
			local n = tonumber(lv.Value)
			if n then return n end
		end
	end
	return 1
end

-- ---- Đọc level của boss ----
local function getEnemyLevel(enemy)
	for _, nm in ipairs({"Level", "level", "Lv", "lv"}) do
		local a = enemy:GetAttribute(nm)
		if type(a) == "number" then return a end
	end
	for _, nm in ipairs({"Level", "level", "Lv", "lv"}) do
		local v = enemy:FindFirstChild(nm)
		if v and v:IsA("ValueBase") then return tonumber(v.Value) end
	end
	local d = enemy:FindFirstChild("Data")
	if d then
		local v = d:FindFirstChild("Level") or d:FindFirstChild("level")
		if v and v:IsA("ValueBase") then return tonumber(v.Value) end
	end
	-- Parse từ tên, ví dụ "Boss Lv5" / "Lv.5"
	if enemy.Name then
		local n = string.match(enemy.Name, "(%d+)")
		if n then return tonumber(n) end
	end
	return nil
end

-- ---- Lấy part đầu boss ----
local function getBossHead(enemy)
	-- Path chính người dùng cung cấp
	local hair = enemy:FindFirstChild("BrownSceneHair")
	if hair then
		local handle = hair:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then return handle end
	end
	-- Fallback: Head / HumanoidRootPart của model khác
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		local head = enemy:FindFirstChild("Head")
		if head and head:IsA("BasePart") then return head end
		local hrp = enemy:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then return hrp end
	end
	return nil
end

-- ---- Tìm boss tốt nhất (level cao nhất ≤ level người chơi, trong 1-3000) ----
local function findBossTarget()
	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return nil end

	local playerLevel = math.clamp(getPlayerLevel() or 1, 1, 3000)

	local candidates = {}
	for _, enemy in ipairs(enemies:GetChildren()) do
		if enemy:IsA("Model") then
			local head = getBossHead(enemy)
			if head then
				local humanoid = enemy:FindFirstChildOfClass("Humanoid")
				local alive = (not humanoid) or (humanoid.Health > 0)
				if alive then
					local lvl = getEnemyLevel(enemy) or 1
					if lvl >= 1 and lvl <= 3000 then
						table.insert(candidates, { enemy = enemy, head = head, level = lvl })
					end
				end
			end
		end
	end

	if #candidates == 0 then return nil end

	-- Ưu tiên: level cao nhất mà ≤ level người chơi
	local best = nil
	for _, c in ipairs(candidates) do
		if c.level <= playerLevel then
			if not best or c.level > best.level then best = c end
		end
	end

	-- Fallback: chọn level thấp nhất (nếu tất cả đều cao hơn player)
	if not best then
		best = candidates[1]
		for _, c in ipairs(candidates) do
			if c.level < best.level then best = c end
		end
	end

	return best
end

local function isValidBoss(c)
	if not c then return false end
	if not c.enemy or not c.enemy.Parent then return false end
	if not c.head or not c.head.Parent then return false end
	local humanoid = c.enemy:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health <= 0 then return false end
	return true
end

-- ---- Loop chính: bay + farm ----
RunService.Heartbeat:Connect(function(dt)
	if not Fly.Enabled then return end

	local char, hrp, humanoid = getCharacter()
	if not char then return end

	-- Respawning / new character
	if Fly.CurrentChar ~= char then
		if Fly.BodyPosition then pcall(function() Fly.BodyPosition:Destroy() end) end
		if Fly.BodyGyro then pcall(function() Fly.BodyGyro:Destroy() end) end
		setupFlyForChar(char, hrp, humanoid)
	end

	if not Fly.BodyPosition or not Fly.BodyPosition.Parent then return end

	local camera = workspace.CurrentCamera

	-- Nếu farm bật: tìm boss + bay trên đầu
	if Farm.Enabled then
		local now = tick()
		if not isValidBoss(Fly.CurrentBoss) or now - Fly.LastBossCheck > Fly.BossCheckInterval then
			Fly.LastBossCheck = now
			if not isValidBoss(Fly.CurrentBoss) then
				local newBoss = findBossTarget()
				if newBoss then
					Fly.CurrentBoss = newBoss
					ShowNotification("Auto Farm", string.format("Đang farm boss Lv%d", newBoss.level), 2)
				else
					Fly.CurrentBoss = nil
				end
			end
		end

		if isValidBoss(Fly.CurrentBoss) then
			local head = Fly.CurrentBoss.head
			local targetPos = head.Position + Vector3.new(0, Config.FlyHeight, 0)
			Fly.BodyPosition.Position = targetPos
			-- Xoay mặt về boss
			local look = CFrame.lookAt(hrp.Position, head.Position)
			Fly.BodyGyro.CFrame = look
		else
			-- Chưa có boss → giữ vị trí hiện tại
			Fly.BodyPosition.Position = hrp.Position
		end
	else
		-- Bay tự do bằng WASD / thumbstick
		local moveDir = getMoveInput(camera, humanoid)
		local targetPos
		if moveDir.Magnitude > 0 then
			targetPos = hrp.Position + moveDir * FLY_SPEED * dt
		else
			targetPos = hrp.Position
		end
		Fly.BodyPosition.Position = targetPos
		Fly.BodyGyro.CFrame = hrp.CFrame
	end
end)

-- ---- Bật / tắt bay ----
local function enableFly()
	if Fly.Enabled then return end
	Fly.Enabled = true
	ShowNotification("Bơ Hub", "Bay: BẬT", 2)
end

local function disableFly()
	if not Fly.Enabled then return end
	Fly.Enabled = false
	Fly.CurrentBoss = nil
	clearFly(LocalPlayer.Character)
	ShowNotification("Bơ Hub", "Bay: TẮT", 2)
end

-- ---- Respawning ----
LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	if Fly.Enabled then
		Fly.CurrentChar = nil -- force re-setup on Heartbeat
	end
end)

-- ==========================================
-- ================= UI THÊM ==============
-- ==========================================

-- Slider: chiều cao bay / farm
CreateSlider("Chiều cao farm (trên boss)", 10, 150, Config.FlyHeight, function(value)
	Config.FlyHeight = value
end)

-- Toggle: Bay
local FlyToggleUI = CreateToggle("Bay (xuyên vật cản)", false, function(isOn)
	if isOn then
		enableFly()
	else
		disableFly()
		-- Tắt luôn farm nếu đang bật và fly bị tắt
		if Farm.Enabled and FlyToggleUI then
			Farm.Enabled = false
		end
	end
end)

-- Toggle: Auto Farm Boss
CreateToggle("Auto Farm Boss (theo Level)", false, function(isOn)
	Farm.Enabled = isOn
	if isOn then
		if not Fly.Enabled then enableFly() end
		Fly.CurrentBoss = nil
		Fly.LastBossCheck = 0
		ShowNotification("Auto Farm", "Đang quét boss...", 2)
	else
		Fly.CurrentBoss = nil
		ShowNotification("Auto Farm", "Đã tắt farm", 2)
	end
end)

-- ==========================================
-- Toggle MainFrame
-- ==========================================
local isOpen = true
makeDraggable(Topbar, MainFrame)
makeDraggable(ToggleBtn, ToggleBtn, function()
	isOpen = not isOpen
	MainFrame.Visible = isOpen
	ToggleBtn.BackgroundTransparency = isOpen and 0.15 or 0.35
end)

ShowNotification("Bơ Hub", "Đã tải giao diện thành công!", 3)