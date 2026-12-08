-- ==========================================================================
-- BƠ HUB - BẢN HOÀN CHỈNH ĐÃ TÍCH HỢP: HITBOX + GÔM QUÁI + XOÁ HOẠT ẢNH
-- ==========================================================================
-- ĐÃ TÍCH HỢP:
-- - Tăng hitbox đánh (thay firetouchinterest)
-- - Gôm quái về gần người chơi (chạy mỗi frame)
-- - Xoá hoạt ảnh đánh của tool (hook Animator)
-- - Sửa Haki Quan Sát (chỉ bấm K khi đứng đất)
-- - Sửa tất cả lỗi ở bản trước
-- ==========================================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")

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
	Enabled = false,
	SliderValue = 35,
	Weapon = "Melee",
	AutoAttack = true,
	Skills = { Z = false, X = false, C = false, V = false, F = false },
	AutoHaki = true,
	AntiAFK = true,
	LowGraphics = false,

	-- Mở rộng
	HitboxEnabled = true,
	HitboxSize = 60,
	HitboxRestoreDelay = 0.1,
	HitboxHideVisual = true,
	GomQuai = false,
	GomRange = 30,
	GomOffset = 3,
	GomMaxPerFrame = 10,
	XoaHoatAnh = true
}

local SKILL_KEYS = { "Z", "X", "C", "V", "F" }
local WEAPON_OPTIONS = { "Melee", "Fruits", "Katana", "Kiếm", "Súng" }

local pageOrder = {}
local function nextOrder(page)
	pageOrder[page] = (pageOrder[page] or 0) + 1
	return pageOrder[page]
end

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
	Instance.new("UICorner", ToastIcon).CornerRadius = UDim.new(0, 3)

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
-- KÉO THẢ
-- ==========================================
local function makeDraggable(handle, target, onClick)
	local dragging = false
	local dragInput, dragStart, startPos
	local moved = false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = target.Position

			local conn
			conn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if conn then conn:Disconnect() end
					if not moved and onClick then
						onClick()
					end
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ==========================================
-- NÚT TRÒN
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
-- KHUNG CHÍNH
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
InnerRim.ZIndex = 0
Instance.new("UICorner", InnerRim).CornerRadius = UDim.new(0, 7)

local InnerRimStroke = Instance.new("UIStroke", InnerRim)
InnerRimStroke.Thickness = 1
InnerRimStroke.Color = Color3.fromRGB(255, 255, 255)
InnerRimStroke.Transparency = 0.84

local Topbar = Instance.new("Frame", MainFrame)
Topbar.Name = "Topbar"
Topbar.Size = UDim2.new(1, 0, 0, 30)
Topbar.BackgroundTransparency = 1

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

-- ==========================================
-- BẢNG BÊN TRONG
-- ==========================================
local Body = Instance.new("Frame", MainFrame)
Body.Size = UDim2.new(1, -12, 1, -36)
Body.Position = UDim2.new(0, 6, 0, 30)
Body.BackgroundTransparency = 1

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
SectionTitle.Text = ""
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

local TABS = { "Tự động Farm", "Settings" }
local TAB_HEIGHT = 28
local TAB_GAP = 4
local tabPages = {}
local tabButtons = {}

local function selectTab(index)
	for i, page in ipairs(tabPages) do
		page.Visible = (i == index)
		tabButtons[i].Button.TextColor3 = (i == index) and THEME.TextMain or THEME.TextMuted
		tabButtons[i].Bar.Visible = (i == index)
	end
	SectionTitle.Text = TABS[index]
end

for index, name in ipairs(TABS) do
	local TabBtn = Instance.new("TextButton", Sidebar)
	TabBtn.Size = UDim2.new(1, -10, 0, TAB_HEIGHT)
	TabBtn.Position = UDim2.new(0, 5, 0, 36 + (index - 1) * (TAB_HEIGHT + TAB_GAP))
	TabBtn.BackgroundTransparency = 1
	TabBtn.Text = "   " .. name
	TabBtn.TextColor3 = THEME.TextMuted
	TabBtn.Font = Enum.Font.GothamBold
	TabBtn.TextSize = 11.5
	TabBtn.TextXAlignment = Enum.TextXAlignment.Left

	local ActiveBar = Instance.new("Frame", TabBtn)
	ActiveBar.Size = UDim2.new(0, 3, 0, 16)
	ActiveBar.Position = UDim2.new(0, 2, 0.5, -8)
	ActiveBar.BackgroundColor3 = THEME.Accent
	ActiveBar.BorderSizePixel = 0
	ActiveBar.Visible = false
	Instance.new("UICorner", ActiveBar).CornerRadius = UDim.new(1, 0)

	local page = Instance.new("ScrollingFrame", ContentPanel)
	page.Size = UDim2.new(1, -12, 1, -34)
	page.Position = UDim2.new(0, 6, 0, 32)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = Color3.fromRGB(180, 180, 180)
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false

	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	TabBtn.MouseButton1Click:Connect(function()
		selectTab(index)
	end)

	tabButtons[index] = { Button = TabBtn, Bar = ActiveBar }
	tabPages[index] = page
end

-- ==========================================
-- HÀM TẠO UI
-- ==========================================
local function CreateSlider(page, titleText, minVal, maxVal, defaultVal, callback)
	local currentVal = math.clamp(defaultVal or minVal, minVal, maxVal)

	local Card = Instance.new("Frame", page)
	Card.LayoutOrder = nextOrder(page)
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

	local sliding = false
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

	Hitbox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)
end

local function CreateToggle(page, titleText, defaultState, callback)
	local state = defaultState or false

	local Card = Instance.new("Frame", page)
	Card.LayoutOrder = nextOrder(page)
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
	BoxStroke.Color = THEME.Accent
	BoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	local InnerFill = Instance.new("Frame", BoxBtn)
	InnerFill.AnchorPoint = Vector2.new(0.5, 0.5)
	InnerFill.Position = UDim2.new(0.5, 0, 0.5, 0)
	InnerFill.Size = state and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
	InnerFill.BackgroundColor3 = THEME.Accent
	InnerFill.BorderSizePixel = 0
	Instance.new("UICorner", InnerFill).CornerRadius = UDim.new(0, 2)

	BoxBtn.MouseButton1Click:Connect(function()
		state = not state
		local targetSize = state and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 0, 0, 0)
		TweenService:Create(InnerFill, TweenInfo.new(0.14, Enum.EasingStyle.Quad), { Size = targetSize }):Play()
		if callback then callback(state) end
	end)
end

local function CreateDropdown(page, titleText, options, defaultValue, callback)
	local current = defaultValue or options[1]
	local isListOpen = false
	local ROW_H = 24
	local HEADER_H = 34
	local listHeight = #options * (ROW_H + 3)
	local optionButtons = {}

	local Card = Instance.new("Frame", page)
	Card.Size = UDim2.new(1, -4, 0, HEADER_H)
	Card.BackgroundColor3 = THEME.CardBg
	Card.BackgroundTransparency = 0.1
	Card.BorderSizePixel = 0
	Card.ClipsDescendants = true
	Card.LayoutOrder = nextOrder(page)
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local CardStroke = Instance.new("UIStroke", Card)
	CardStroke.Thickness = 1
	CardStroke.Color = Color3.fromRGB(255, 255, 255)
	CardStroke.Transparency = 0.91

	local Header = Instance.new("TextButton", Card)
	Header.Size = UDim2.new(1, 0, 0, HEADER_H)
	Header.BackgroundTransparency = 1
	Header.Text = ""
	Header.AutoButtonColor = false

	local Label = Instance.new("TextLabel", Header)
	Label.Size = UDim2.new(0.5, 0, 1, 0)
	Label.Position = UDim2.new(0, 10, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = titleText
	Label.TextColor3 = THEME.TextMain
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 11.5
	Label.TextXAlignment = Enum.TextXAlignment.Left

	local ValueLabel = Instance.new("TextLabel", Header)
	ValueLabel.Size = UDim2.new(0.5, -12, 1, 0)
	ValueLabel.Position = UDim2.new(0.5, 0, 0, 0)
	ValueLabel.BackgroundTransparency = 1
	ValueLabel.TextColor3 = THEME.Accent
	ValueLabel.Font = Enum.Font.GothamBold
	ValueLabel.TextSize = 11
	ValueLabel.TextXAlignment = Enum.TextXAlignment.Right

	local List = Instance.new("Frame", Card)
	List.Position = UDim2.new(0, 6, 0, HEADER_H + 2)
	List.Size = UDim2.new(1, -12, 0, listHeight)
	List.BackgroundTransparency = 1
	local listLayout = Instance.new("UIListLayout", List)
	listLayout.Padding = UDim.new(0, 3)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local function setListOpen(open)
		isListOpen = open
		Card.Size = UDim2.new(1, -4, 0, open and (HEADER_H + listHeight + 6) or HEADER_H)
	end

	local function refreshSelection()
		ValueLabel.Text = current .. "  ▼"
		for opt, btn in pairs(optionButtons) do
			local selected = (opt == current)
			btn.BackgroundColor3 = selected and THEME.Accent or THEME.InputBg
			btn.TextColor3 = selected and THEME.PanelBg or THEME.TextMain
			btn.Text = selected and ("●  " .. opt) or opt
		end
	end

	for i, option in ipairs(options) do
		local Btn = Instance.new("TextButton", List)
		Btn.LayoutOrder = i
		Btn.Size = UDim2.new(1, 0, 0, ROW_H)
		Btn.BorderSizePixel = 0
		Btn.AutoButtonColor = false
		Btn.Font = Enum.Font.GothamMedium
		Btn.TextSize = 11
		Btn.TextXAlignment = Enum.TextXAlignment.Left
		Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)
		local pad = Instance.new("UIPadding", Btn)
		pad.PaddingLeft = UDim.new(0, 8)
		optionButtons[option] = Btn
		Btn.MouseButton1Click:Connect(function()
			current = option
			refreshSelection()
			setListOpen(false)
			if callback then callback(option) end
		end)
	end

	refreshSelection()
	Header.MouseButton1Click:Connect(function()
		setListOpen(not isListOpen)
	end)
end

local function CreateStatus(page, initialText)
	local Card = Instance.new("Frame", page)
	Card.Size = UDim2.new(1, -4, 0, 30)
	Card.BackgroundColor3 = THEME.CardBg
	Card.BackgroundTransparency = 0.1
	Card.BorderSizePixel = 0
	Card.LayoutOrder = nextOrder(page)
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 5)

	local Label = Instance.new("TextLabel", Card)
	Label.Size = UDim2.new(1, -16, 1, 0)
	Label.Position = UDim2.new(0, 8, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = initialText
	Label.TextColor3 = THEME.TextMuted
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 10.5
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.TextTruncate = Enum.TextTruncate.AtEnd

	return function(text)
		if Label.Text ~= text then
			Label.Text = text
		end
	end
end

-- ==========================================
-- TAB TỰ ĐỘNG FARM
-- ==========================================
CreateDropdown(tabPages[1], "Vũ khí", WEAPON_OPTIONS, Config.Weapon, function(value)
	Config.Weapon = value
end)
local setStatus = CreateStatus(tabPages[1], "Trạng thái: đang tắt")
CreateToggle(tabPages[1], "Bay & Farm Boss", Config.Enabled, function(isOn)
	Config.Enabled = isOn
end)
CreateSlider(tabPages[1], "Độ cao bay (0-50)", 0, 50, Config.SliderValue, function(value)
	Config.SliderValue = value
end)

-- ==========================================
-- FARM CONFIG
-- ==========================================
local FARM = {
	BotIndex = 10,
	BotSpawn = nil,
	MaxSpeed = 160,
	Accel = 300,
	ArriveGain = 4,
	DescendRange = 40,
	CruiseClimb = 20,
	TurnSpeed = 6,
	LandSpeed = 120,
	LandTimeout = 2,
	StreamInterval = 2,
	SaveInterval = 3,
	AttackInterval = 0.2,
	AttackRange = 120,
	AttackMax = 20,
	SkillRange = 150,
	HoldForce = 1e5,
	GyroTorque = 4e5,
	GyroP = 20000,
	GyroD = 500
}

local SAVE_FILE = "BoHub_BossPos_" .. tostring(game.PlaceId) .. ".txt"

local function loadSavedBoss()
	if not (readfile and isfile) then return nil, nil end
	local okExists, exists = pcall(isfile, SAVE_FILE)
	if not (okExists and exists) then return nil, nil end
	local okRead, data = pcall(readfile, SAVE_FILE)
	if not okRead or type(data) ~= "string" then return nil, nil end
	local name, x, y, z = string.match(data, "^(.-)|([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)$")
	if not name then return nil, nil end
	return name, Vector3.new(tonumber(x), tonumber(y), tonumber(z))
end

local function saveBoss(name, pos)
	if not writefile then return end
	pcall(writefile, SAVE_FILE, string.format("%s|%.2f,%.2f,%.2f", name, pos.X, pos.Y, pos.Z))
end

local savedName, savedPos = loadSavedBoss()

local farmState = {
	active = false,
	landing = false,
	landY = nil,
	landTimer = 0,
	speed = 0,
	yaw = 0,
	orient = CFrame.new(),
	bot = nil,
	botName = savedName,
	lastGoal = savedPos,
	fighting = false,
	streamTimer = 0,
	saveTimer = 0,
	stateTimer = 0,
	prevAutoRotate = true,
	gyro = nil,
	hold = nil,
	collide = {}
}

local function getCharacterRig()
	local character = LocalPlayer.Character
	if not character then return nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then return nil end
	return character, humanoid, root
end

local function isEnemyAlive(enemy)
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function getEnemyAnchor(enemy)
	local hair = enemy:FindFirstChild("BrownSceneHair")
	local handle = hair and hair:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		return handle
	end
	local anyHandle = enemy:FindFirstChild("Handle", true)
	if anyHandle and anyHandle:IsA("BasePart") then
		return anyHandle
	end
	local rootPart = enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
	if rootPart and rootPart:IsA("BasePart") then
		return rootPart
	end
	return enemy:FindFirstChildWhichIsA("BasePart", true)
end

local function findBot()
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return nil end

	if farmState.bot and farmState.bot.Parent == folder and isEnemyAlive(farmState.bot) then
		return farmState.bot
	end

	if farmState.botName and farmState.lastGoal then
		local best, bestDist = nil, math.huge
		for _, enemy in ipairs(folder:GetChildren()) do
			if enemy.Name == farmState.botName and enemy:IsA("Model") and isEnemyAlive(enemy) then
				local anchor = getEnemyAnchor(enemy)
				if anchor then
					local d = (anchor.Position - farmState.lastGoal).Magnitude
					if d < bestDist then
						best, bestDist = enemy, d
					end
				end
			end
		end
		if best then
			farmState.bot = best
			return best
		end
	end

	local bot = folder:GetChildren()[FARM.BotIndex]
	if bot and bot:IsA("Model") and isEnemyAlive(bot) then
		farmState.bot = bot
		farmState.botName = bot.Name
		return bot
	end
	return nil
end

local function getGroundY(character, humanoid, root)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { character }
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then
		table.insert(ignore, enemies)
	end
	params.FilterDescendantsInstances = ignore
	local result = workspace:Raycast(root.Position, Vector3.new(0, -3000, 0), params)
	if result then
		return result.Position.Y + humanoid.HipHeight + root.Size.Y / 2
	end
	return nil
end

local function approach(current, goal, maxDelta)
	if current < goal then
		return math.min(current + maxDelta, goal)
	end
	return math.max(current - maxDelta, goal)
end

local function uprightRot()
	return CFrame.Angles(0, farmState.yaw, 0)
end

local function stepFlight(character, humanoid, root, hover, dt)
	local pos = root.Position
	local ground = getGroundY(character, humanoid, root)
	local horizontal = Vector3.new(hover.X - pos.X, 0, hover.Z - pos.Z).Magnitude
	local cruiseY = math.max(hover.Y, ground or hover.Y) + FARM.CruiseClimb
	local blend = math.clamp(horizontal / FARM.DescendRange, 0, 1)
	local target = Vector3.new(hover.X, hover.Y + (cruiseY - hover.Y) * blend, hover.Z)

	local offset = target - pos
	local dist = offset.Magnitude
	if dist < 0.01 then
		farmState.speed = 0
		return pos
	end

	local wanted = math.min(FARM.MaxSpeed, dist * FARM.ArriveGain)
	farmState.speed = approach(farmState.speed, wanted, FARM.Accel * dt)
	local step = math.min(farmState.speed * dt, dist)
	return pos + offset.Unit * step
end

local function applyPose(root, pos, dt, goalRot)
	farmState.orient = farmState.orient:Lerp(goalRot, math.clamp(dt * FARM.TurnSpeed, 0, 1))
	root.CFrame = CFrame.new(pos) * farmState.orient
	root.AssemblyLinearVelocity = Vector3.zero
	if farmState.gyro then
		farmState.gyro.CFrame = goalRot
	end
end

local function applyNoclip(character)
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") and farmState.collide[part] == nil then
			farmState.collide[part] = part.CanCollide
		end
	end
	for part in pairs(farmState.collide) do
		if part.Parent then
			part.CanCollide = false
		end
	end
end

local function restoreCollide()
	for part, canCollide in pairs(farmState.collide) do
		if part.Parent then
			part.CanCollide = canCollide
		end
	end
	farmState.collide = {}
end

local TOOL_CATEGORIES = {
	{ label = "Katana", words = { "katana" } },
	{ label = "Melee", words = { "melee", "combat", "fist" } },
	{ label = "Fruits", words = { "fruit" } },
	{ label = "Kiếm", words = { "sword" } },
	{ label = "Súng", words = { "gun" } }
}

local function toolCategory(tool)
	local text = string.lower(tool.Name .. " " .. (tool.ToolTip or ""))
	for _, entry in ipairs(TOOL_CATEGORIES) do
		for _, word in ipairs(entry.words) do
			if string.find(text, word, 1, true) then
				return entry.label
			end
		end
	end
	return nil
end

local function backpackHasCategory(choice)
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not backpack then return false end
	for _, tool in ipairs(backpack:GetChildren()) do
		if tool:IsA("Tool") and toolCategory(tool) == choice then
			return true
		end
	end
	return false
end

local function getWeaponTool(character, humanoid, choice, allowEquip)
	local held = character:FindFirstChildOfClass("Tool")
	if held and toolCategory(held) == choice then
		return held
	end
	if not allowEquip then return nil end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not backpack then return nil end
	for _, tool in ipairs(backpack:GetChildren()) do
		if tool:IsA("Tool") and toolCategory(tool) == choice then
			pcall(function()
				humanoid:EquipTool(tool)
			end)
			return nil
		end
	end
	return nil
end

local function nearbyTargets(origin, character)
	local list = {}
	local function consider(model)
		if #list >= FARM.AttackMax then return end
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local part = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
		if humanoid and humanoid.Health > 0 and part and (part.Position - origin).Magnitude <= FARM.AttackRange then
			table.insert(list, model)
		end
	end

	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then
		for _, model in ipairs(enemies:GetChildren()) do
			if model:IsA("Model") and model ~= character then
				consider(model)
			end
		end
	end
	return list
end

-- ==========================================
-- HITBOX + GÔM QUÁI + XOÁ HOẠT ẢNH
-- ==========================================
local handleState = {}

local function luuHandleState(handle)
	if handleState[handle] then return end
	handleState[handle] = {
		Size = handle.Size,
		Transparency = handle.Transparency,
		CanCollide = handle.CanCollide,
		Massless = handle.Massless,
	}
end

local function khoiPhucHandle(handle)
	local state = handleState[handle]
	if not state then return end
	if handle and handle.Parent then
		handle.Size = state.Size
		handle.Transparency = state.Transparency
		handle.CanCollide = state.CanCollide
		handle.Massless = state.Massless
	end
	handleState[handle] = nil
end

local function moRongHitbox(handle)
	if not handle then return end
	luuHandleState(handle)
	local s = math.clamp(Config.HitboxSize, 10, 100)
	handle.Size = Vector3.new(s, s, s)
	if Config.HitboxHideVisual then
		handle.Transparency = 1
		handle.CanCollide = false
		handle.Massless = true
	end
end

local function danhVoiHitbox(tool)
	if not Config.HitboxEnabled then return false end
	local handle = tool:FindFirstChild("Handle")
	if not handle then return false end
	moRongHitbox(handle)
	pcall(function()
		tool:Activate()
	end)
	task.delay(Config.HitboxRestoreDelay, function()
		khoiPhucHandle(handle)
	end)
	return true
end

local function xoaHoatAnhTool(tool)
	if not Config.XoaHoatAnh then return end
	if not tool then return end
	for _, child in ipairs(tool:GetDescendants()) do
		if child:IsA("Animation") then
			pcall(function()
				child:Destroy()
			end)
		end
	end
	local character = LocalPlayer.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if animator and not animator:GetAttribute("BoHubHooked") then
			animator:SetAttribute("BoHubHooked", true)
			local oldLoad = animator.LoadAnimation
			animator.LoadAnimation = function(self, anim)
				local track = oldLoad(self, anim)
				pcall(function()
					track:Stop()
				end)
				return track
			end
		end
	end
end

local function gomQuaiMoiFrame()
	if not Config.GomQuai then return end
	local character = LocalPlayer.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return end

	local origin = root.Position
	local count = 0
	for _, enemy in ipairs(enemies:GetChildren()) do
		if count >= Config.GomMaxPerFrame then break end
		if enemy:IsA("Model") then
			local humanoid = enemy:FindFirstChildOfClass("Humanoid")
			local hrp = enemy:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and hrp then
				local dist = (hrp.Position - origin).Magnitude
				if dist <= Config.GomRange and dist > Config.GomOffset then
					local dir = (hrp.Position - origin).Unit
					local targetPos = origin + dir * Config.GomOffset
					hrp.CFrame = CFrame.new(targetPos, origin)
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					pcall(function()
						humanoid:ChangeState(Enum.HumanoidStateType.Running)
					end)
					count = count + 1
				end
			end
		end
	end
end

local function resetFarmState()
	farmState.active = false
	farmState.landing = false
	farmState.landY = nil
	farmState.landTimer = 0
	farmState.speed = 0
	farmState.bot = nil
	farmState.fighting = false
	farmState.streamTimer = 0
	farmState.stateTimer = 0
	farmState.gyro = nil
	farmState.hold = nil
	farmState.collide = {}
end

local function startFarm(root, humanoid)
	local look = root.CFrame.LookVector
	farmState.yaw = math.atan2(-look.X, -look.Z)
	farmState.orient = root.CFrame.Rotation
	farmState.active = true
	farmState.landing = false
	farmState.speed = 0
	farmState.stateTimer = 0
	farmState.prevAutoRotate = humanoid.AutoRotate
	humanoid.AutoRotate = false
	humanoid.PlatformStand = false
	pcall(function()
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
	end)

	local gyro = Instance.new("BodyGyro")
	gyro.MaxTorque = Vector3.new(FARM.GyroTorque, FARM.GyroTorque, FARM.GyroTorque)
	gyro.P = FARM.GyroP
	gyro.D = FARM.GyroD
	gyro.CFrame = farmState.orient
	gyro.Parent = root
	farmState.gyro = gyro

	local hold = Instance.new("BodyVelocity")
	hold.MaxForce = Vector3.new(FARM.HoldForce, FARM.HoldForce, FARM.HoldForce)
	hold.Velocity = Vector3.zero
	hold.Parent = root
	farmState.hold = hold
end

local function stopFarm(humanoid, root)
	if farmState.gyro then farmState.gyro:Destroy() end
	if farmState.hold then farmState.hold:Destroy() end
	restoreCollide()
	if humanoid and humanoid.Parent then
		humanoid.AutoRotate = farmState.prevAutoRotate
		humanoid.PlatformStand = false
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.Landed)
		end)
	end
	if root and root.Parent then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(root.Position) * uprightRot()
	end
	resetFarmState()
end

local function landStep(root, humanoid, dt)
	farmState.landTimer = farmState.landTimer + dt
	local pos = root.Position
	local targetY = farmState.landY or pos.Y
	local newY = math.max(targetY, pos.Y - FARM.LandSpeed * dt)
	applyPose(root, Vector3.new(pos.X, newY, pos.Z), dt, uprightRot())
	if newY <= targetY + 0.05 or farmState.landTimer >= FARM.LandTimeout then
		stopFarm(humanoid, root)
	end
end

RunService.Stepped:Connect(function()
	if not (farmState.active or farmState.landing) then return end
	local character = LocalPlayer.Character
	if character then
		applyNoclip(character)
	end
end)

RunService.Heartbeat:Connect(function()
	gomQuaiMoiFrame()
end)

RunService.Heartbeat:Connect(function(dt)
	if not ScreenGui.Parent then
		if farmState.active or farmState.landing then
			local _, humanoid, root = getCharacterRig()
			stopFarm(humanoid, root)
		end
		return
	end
	dt = math.min(dt, 0.1)
	farmState.fighting = false

	local character, humanoid, root = getCharacterRig()
	if not character then
		if farmState.active or farmState.landing then
			resetFarmState()
		end
		return
	end

	if not Config.Enabled then
		if farmState.active and not farmState.landing then
			farmState.landing = true
			farmState.landTimer = 0
			farmState.landY = getGroundY(character, humanoid, root) or root.Position.Y
		end
		if farmState.landing then
			setStatus("Trạng thái: đang hạ xuống")
			landStep(root, humanoid, dt)
		else
			setStatus("Trạng thái: đang tắt")
		end
		return
	end
	farmState.landing = false

	local bot = findBot()
	local anchor = bot and getEnemyAnchor(bot) or nil
	if not anchor then
		bot = nil
	end

	local goal = nil
	if bot then
		goal = anchor.Position
		farmState.lastGoal = goal
		farmState.botName = bot.Name
		farmState.saveTimer = farmState.saveTimer - dt
		if farmState.saveTimer <= 0 then
			farmState.saveTimer = FARM.SaveInterval
			saveBoss(bot.Name, goal)
		end
	elseif farmState.lastGoal then
		goal = farmState.lastGoal
		farmState.streamTimer = farmState.streamTimer - dt
		if farmState.streamTimer <= 0 then
			farmState.streamTimer = FARM.StreamInterval
			local around = farmState.lastGoal
			task.spawn(function()
				pcall(function()
					LocalPlayer:RequestStreamAroundAsync(around)
				end)
			end)
		end
	elseif FARM.BotSpawn then
		goal = FARM.BotSpawn
	end

	if not farmState.active then
		if not goal then
			setStatus("Trạng thái: chưa biết vị trí boss, hãy đứng gần boss một lần")
			return
		end
		startFarm(root, humanoid)
	end

	farmState.stateTimer = farmState.stateTimer - dt
	if farmState.stateTimer <= 0 and humanoid.FloorMaterial ~= Enum.Material.Air then
		farmState.stateTimer = 0.3
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		end)
	end

	local newPos = root.Position
	if goal then
		local hover = goal + Vector3.new(0, Config.SliderValue, 0)
		newPos = stepFlight(character, humanoid, root, hover, dt)
	else
		farmState.speed = 0
	end

	if bot then
		farmState.fighting = (goal - root.Position).Magnitude <= FARM.SkillRange
		local held = character:FindFirstChildOfClass("Tool")
		local weaponText
		if held and toolCategory(held) == Config.Weapon then
			weaponText = "đang cầm " .. held.Name
		elseif backpackHasCategory(Config.Weapon) then
			weaponText = "đang lấy " .. Config.Weapon
		else
			weaponText = "không có " .. Config.Weapon .. " trong Backpack"
		end
		setStatus((farmState.fighting and "Trạng thái: đang đánh boss" or "Trạng thái: đang bay tới boss")
			.. " | " .. weaponText)
	else
		setStatus("Trạng thái: đang bay tới vị trí boss đã nhớ, chờ boss tải")
	end

	applyPose(root, newPos, dt, uprightRot())
end)

-- ==========================================
-- TAB SETTINGS
-- ==========================================
local function reduceLag()
	pcall(function()
		Lighting.GlobalShadows = false
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	pcall(function()
		for _, effect in ipairs(Lighting:GetChildren()) do
			if effect:IsA("BlurEffect") or effect:IsA("SunRaysEffect") or effect:IsA("ColorCorrectionEffect")
				or effect:IsA("BloomEffect") or effect:IsA("DepthOfFieldEffect") then
				effect.Enabled = false
			end
		end
	end)
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
				obj.Enabled = false
			end
		end
	end)
end

CreateToggle(tabPages[2], "Tự đánh quái (quái gần)", Config.AutoAttack, function(isOn)
	Config.AutoAttack = isOn
end)
for _, key in ipairs(SKILL_KEYS) do
	CreateToggle(tabPages[2], "Dùng skill " .. key .. " khi có quái gần", Config.Skills[key], function(isOn)
		Config.Skills[key] = isOn
	end)
end
CreateToggle(tabPages[2], "Tự bật Haki (Buso & Quan Sát)", Config.AutoHaki, function(isOn)
	Config.AutoHaki = isOn
end)
CreateToggle(tabPages[2], "Chống AFK", Config.AntiAFK, function(isOn)
	Config.AntiAFK = isOn
end)
CreateToggle(tabPages[2], "Giảm lag / tăng FPS", Config.LowGraphics, function(isOn)
	Config.LowGraphics = isOn
	if isOn then
		reduceLag()
	end
end)

-- Hitbox
CreateToggle(tabPages[2], "Bật tăng hitbox đánh", Config.HitboxEnabled, function(isOn)
	Config.HitboxEnabled = isOn
end)
CreateSlider(tabPages[2], "Kích thước hitbox (10-100)", 10, 100, Config.HitboxSize, function(value)
	Config.HitboxSize = value
end)

-- Gôm quái
CreateToggle(tabPages[2], "Gôm quái về gần", Config.GomQuai, function(isOn)
	Config.GomQuai = isOn
end)
CreateSlider(tabPages[2], "Bán kính gôm quái (10-80)", 10, 80, Config.GomRange, function(value)
	Config.GomRange = value
end)
CreateSlider(tabPages[2], "Khoảng cách quái đến người (1-10)", 1, 10, Config.GomOffset, function(value)
	Config.GomOffset = value
end)

-- Xoá hoạt ảnh
CreateToggle(tabPages[2], "Xoá hoạt ảnh đánh của tool", Config.XoaHoatAnh, function(isOn)
	Config.XoaHoatAnh = isOn
end)

-- ==========================================
-- VÒNG CHẠY NỀN
-- ==========================================
task.spawn(function()
	while true do
		task.wait(FARM.AttackInterval)
		if Config.AutoAttack then
			local character, humanoid, root = getCharacterRig()
			if character then
				local tool = getWeaponTool(character, humanoid, Config.Weapon, Config.Enabled)
				if tool then
					xoaHoatAnhTool(tool)
					danhVoiHitbox(tool)
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.3)
		if farmState.fighting then
			for _, key in ipairs(SKILL_KEYS) do
				if Config.Skills[key] then
					pcall(function()
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, nil)
						VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[key], false, nil)
					end)
				end
			end
		end
	end
end)

local busoTries = 0
local busoBuyTried = false
local lastKenPress = 0
task.spawn(function()
	while true do
		if Config.AutoHaki then
			local character, humanoid = getCharacterRig()
			if character and humanoid then
				if character:FindFirstChild("HasBuso") then
					busoTries = 0
				else
					local commF = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
					if commF then
						pcall(function()
							commF:InvokeServer("Buso")
						end)
						busoTries = busoTries + 1
						if busoTries >= 3 and not busoBuyTried then
							busoBuyTried = true
							pcall(function()
								commF:InvokeServer("BuyHaki", "Buso")
							end)
						end
					end
				end
				local onGround = humanoid.FloorMaterial ~= Enum.Material.Air
				local notFreefall = humanoid:GetState() ~= Enum.HumanoidStateType.Freefall
				if onGround and notFreefall
					and not character:FindFirstChild("Highlight")
					and os.clock() - lastKenPress >= 5 then
					lastKenPress = os.clock()
					pcall(function()
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.K, false, nil)
						task.wait(0.05)
						VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.K, false, nil)
					end)
				end
			end
		end
		task.wait(3)
	end
end)

task.spawn(function()
	while true do
		task.wait(60)
		if Config.AntiAFK then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

selectTab(1)

local isOpen = false
MainFrame.Visible = false
makeDraggable(Topbar, MainFrame)
makeDraggable(ToggleBtn, ToggleBtn, function()
	isOpen = not isOpen
	MainFrame.Visible = isOpen
end)