-- Bơ Hub | Glassmorphism UI + Toast Notification (No Gradient)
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
	Accent = Color3.fromRGB(145, 224, 58),       -- Xanh bơ chủ đạo (#91E03A)
	AccentMuted = Color3.fromRGB(88, 138, 42),   -- Xanh bơ trầm (thanh trượt)
	OuterGlass = Color3.fromRGB(16, 28, 22),     -- Nền kính ngoài
	PanelBg = Color3.fromRGB(10, 13, 12),        -- Nền 2 bảng tối bên trong
	CardBg = Color3.fromRGB(22, 26, 24),         -- Nền từng ô chức năng & thông báo
	InputBg = Color3.fromRGB(32, 38, 35),        -- Nền ô số
	TextMain = Color3.fromRGB(243, 244, 246),
	TextMuted = Color3.fromRGB(156, 163, 175)
}

local Config = {
	Enabled = false,
	SliderValue = 35
}

local FARM = {
	LevelMin = 1,
	LevelMax = 3000,
	MaxSpeed = 40,           -- Tốc độ bay tối đa (studs/giây)
	LandSpeed = 20,          -- Tốc độ hạ cánh khi tắt
	Responsiveness = 3,      -- Độ mượt khi tăng/giảm tốc
	AttackInterval = 0.2,    -- Khoảng cách giữa các lần đánh (giây)
	HipAngle = -80,          -- Góc gập đùi (độ)
	KneeAngle = 90           -- Góc gập gối (độ)
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BoHubGlassUI"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- ==========================================
-- HỆ THỐNG THÔNG BÁO GÓC DƯỚI BÊN PHẢI (3 GIÂY)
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

	-- Ảnh ở góc trên bên trái của thông báo
	local ToastIcon = Instance.new("ImageLabel", Toast)
	ToastIcon.Size = UDim2.new(0, 16, 0, 16)
	ToastIcon.Position = UDim2.new(0, 8, 0, 6)
	ToastIcon.BackgroundTransparency = 1
	ToastIcon.Image = ASSETS.AvocadoIcon
	ToastIcon.ImageTransparency = 1
	ToastIcon.ScaleType = Enum.ScaleType.Fit
	Instance.new("UICorner", ToastIcon).CornerRadius = UDim.new(0, 3)

	-- Tiêu đề nhỏ bên cạnh ảnh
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

	-- Dòng nội dung nhỏ gọn bên dưới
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

	-- Hiệu ứng hiện lên
	local fadeIn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(Toast, fadeIn, { BackgroundTransparency = 0.18 }):Play()
	TweenService:Create(ToastStroke, fadeIn, { Transparency = 0.72 }):Play()
	TweenService:Create(ToastIcon, fadeIn, { ImageTransparency = 0 }):Play()
	TweenService:Create(ToastTitle, fadeIn, { TextTransparency = 0 }):Play()
	TweenService:Create(ToastMsg, fadeIn, { TextTransparency = 0 }):Play()

	-- Chờ 3 giây rồi mờ dần và biến mất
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
-- HÀM KÉO THẢ (TOUCH + MOUSE)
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

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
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
-- 1. NÚT TRÒN ĐÓNG / MỞ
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
-- 2. KHUNG GLASSMORPHISM CHÍNH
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
-- 3. HAI BẢNG TỐI BÊN TRONG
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

local TabBtn = Instance.new("TextButton", Sidebar)
TabBtn.Size = UDim2.new(1, -10, 0, 28)
TabBtn.Position = UDim2.new(0, 5, 0, 36)
TabBtn.BackgroundTransparency = 1
TabBtn.Text = "   Tự động Farm"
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
SectionTitle.Text = "Tự động Farm"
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

local UIList = Instance.new("UIListLayout", ScrollList)
UIList.Padding = UDim.new(0, 6)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

-- ==========================================
-- 4. HÀM TẠO THANH KÉO & NÚT TÍCH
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

-- ==========================================
-- 5. BAY & FARM BOSS (ĐIỀU KHIỂN BỞI NÚT TÍCH)
-- ==========================================
local FARM = {
	LevelMin = 1,
	LevelMax = 3000,
	MaxSpeed = 80,           -- Tốc độ bay tối đa (studs/giây)
	RampTime = 0.6,          -- Thời gian tăng tốc từ từ khi bật (giây)
	RetargetInterval = 0.1,  -- Cập nhật đường bay mỗi bao lâu (giây)
	DescendRange = 30,       -- Khoảng cách ngang bắt đầu hạ xuống độ cao của boss
	LostHoldTime = 5,        -- Khi boss mất khỏi tầm nhìn, bay về vị trí cuối cùng trong bao lâu (giây)
	Responsiveness = 3,      -- Độ mượt khi gập/duỗi chân
	AttackInterval = 0.2,    -- Khoảng cách giữa các lần đánh (giây)
	HipAngle = -80,          -- Góc gập đùi (độ)
	KneeAngle = 90,          -- Góc gập gối (độ)
	GyroTorque = 4e5,
	GyroP = 20000,
	GyroD = 500
}

local farmState = {
	active = false,
	ramp = 0,
	legWeight = 0,
	enemy = nil,
	lastGoal = nil,
	lostTimer = 0,
	retargetTimer = 0,
	attackTimer = 0,
	tween = nil,
	goalCFrame = nil,
	holdCFrame = nil,
	gyro = nil,
	legMotors = {},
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

local function isLevelInRange()
	local data = LocalPlayer:FindFirstChild("Data")
	local levelValue = data and data:FindFirstChild("Level")
	if not levelValue or not levelValue:IsA("ValueBase") then return false end
	local level = levelValue.Value
	return typeof(level) == "number" and level >= FARM.LevelMin and level <= FARM.LevelMax
end

local function getEnemyAnchor(enemy)
	local handle = enemy:FindFirstChild("Handle", true)
	if handle and handle:IsA("BasePart") then
		return handle
	end
	local rootPart = enemy:FindFirstChild("HumanoidRootPart") or enemy.PrimaryPart
	if rootPart and rootPart:IsA("BasePart") then
		return rootPart
	end
	return enemy:FindFirstChildWhichIsA("BasePart", true)
end

local function isEnemyAlive(enemy)
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function isKilled(enemy)
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health <= 0
end

local function getEnemyLevel(enemy)
	local levelValue = enemy:FindFirstChild("Level")
	if levelValue and levelValue:IsA("ValueBase") then
		return levelValue.Value
	end
	return enemy:GetAttribute("Level") or 0
end

local function isValidTarget(enemy)
	local folder = workspace:FindFirstChild("Enemies")
	return enemy ~= nil and folder ~= nil and enemy.Parent == folder and isEnemyAlive(enemy) and getEnemyAnchor(enemy) ~= nil
end

local function findBestTarget()
	local folder = workspace:FindFirstChild("Enemies")
	if not folder then return nil end
	local best, bestLevel = nil, -math.huge
	for _, enemy in ipairs(folder:GetChildren()) do
		if enemy:IsA("Model") and isEnemyAlive(enemy) and getEnemyAnchor(enemy) then
			local level = getEnemyLevel(enemy)
			if level > bestLevel then
				best, bestLevel = enemy, level
			end
		end
	end
	return best
end

local function findGroundY(character, humanoid, root)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = workspace:Raycast(root.Position, Vector3.new(0, -1000, 0), params)
	if result then
		return result.Position.Y + humanoid.HipHeight + root.Size.Y / 2
	end
	return nil
end

-- Đường bay: giữ nguyên độ cao khi còn xa boss, chỉ hạ xuống khi đã gần đến boss
local function getWaypoint(character, humanoid, root, hoverPoint)
	local groundY = findGroundY(character, humanoid, root)
	local cruiseY = math.max(root.Position.Y, groundY or root.Position.Y)
	local horizontal = Vector3.new(hoverPoint.X - root.Position.X, 0, hoverPoint.Z - root.Position.Z).Magnitude
	local blend = math.clamp(horizontal / FARM.DescendRange, 0, 1)
	local y = hoverPoint.Y + (cruiseY - hoverPoint.Y) * blend
	return Vector3.new(hoverPoint.X, y, hoverPoint.Z)
end

local function moveTowards(root, waypoint, rotation)
	if farmState.tween then
		farmState.tween:Cancel()
		farmState.tween = nil
	end
	local distance = (waypoint - root.Position).Magnitude
	if distance <= 0.5 then
		farmState.goalCFrame = CFrame.new(waypoint) * rotation
		farmState.holdCFrame = farmState.goalCFrame
		return
	end
	farmState.holdCFrame = nil
	local speed = math.min(FARM.MaxSpeed * farmState.ramp, math.max(distance * 2, 6))
	farmState.goalCFrame = CFrame.new(waypoint) * rotation
	farmState.tween = TweenService:Create(root, TweenInfo.new(distance / speed, Enum.EasingStyle.Linear), { CFrame = farmState.goalCFrame })
	farmState.tween:Play()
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

local function collectLegMotors(character)
	farmState.legMotors = {}
	for _, motor in ipairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			if motor.Name:find("Hip") then
				table.insert(farmState.legMotors, { motor = motor, angle = FARM.HipAngle })
			elseif motor.Name:find("Knee") then
				table.insert(farmState.legMotors, { motor = motor, angle = FARM.KneeAngle })
			end
		end
	end
end

local function updateLegs(weight)
	for _, entry in ipairs(farmState.legMotors) do
		if entry.motor.Parent then
			entry.motor.Transform = CFrame.Angles(math.rad(entry.angle * weight), 0, 0)
		end
	end
end

local function attack(character, dt)
	farmState.attackTimer = farmState.attackTimer + dt
	local tool = character:FindFirstChildOfClass("Tool")
	if tool and farmState.attackTimer >= FARM.AttackInterval then
		farmState.attackTimer = 0
		tool:Activate()
	end
end

local function resetFarmState()
	farmState.active = false
	farmState.ramp = 0
	farmState.legWeight = 0
	farmState.enemy = nil
	farmState.lastGoal = nil
	farmState.lostTimer = 0
	farmState.retargetTimer = 0
	farmState.attackTimer = 0
	farmState.tween = nil
	farmState.goalCFrame = nil
	farmState.holdCFrame = nil
	farmState.gyro = nil
	farmState.legMotors = {}
	farmState.collide = {}
end

local function startFarm(character, humanoid, root)
	farmState.active = true
	farmState.ramp = 0.1
	farmState.retargetTimer = 0
	farmState.holdCFrame = root.CFrame
	humanoid.PlatformStand = true

	local gyro = Instance.new("BodyGyro")
	gyro.MaxTorque = Vector3.new(FARM.GyroTorque, FARM.GyroTorque, FARM.GyroTorque)
	gyro.P = FARM.GyroP
	gyro.D = FARM.GyroD
	gyro.CFrame = root.CFrame
	gyro.Parent = root
	farmState.gyro = gyro

	collectLegMotors(character)
end

-- Tắt là trả điều khiển ngay, không chờ hạ cánh
local function releaseFarm()
	if farmState.tween then
		farmState.tween:Cancel()
	end
	if farmState.gyro then
		farmState.gyro:Destroy()
	end
	updateLegs(0)
	restoreCollide()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
	resetFarmState()
end

RunService.Heartbeat:Connect(function(dt)
	if not ScreenGui.Parent then
		if farmState.active then releaseFarm() end
		return
	end

	local character, humanoid, root = getCharacterRig()
	if not character or not Config.Enabled then
		if farmState.active then releaseFarm() end
		return
	end
	if not farmState.active then
		startFarm(character, humanoid, root)
	end

	dt = math.min(dt, 0.1)
	local alpha = 1 - math.exp(-FARM.Responsiveness * dt)
	local _, yaw = root.CFrame:ToOrientation()
	local rotation = CFrame.Angles(0, yaw, 0)

	farmState.ramp = math.min(1, farmState.ramp + dt / FARM.RampTime)
	farmState.legWeight = farmState.legWeight + (1 - farmState.legWeight) * alpha
	updateLegs(farmState.legWeight)
	applyNoclip(character)
	root.AssemblyLinearVelocity = Vector3.zero
	farmState.gyro.CFrame = rotation

	local enemy = farmState.enemy
	if not isValidTarget(enemy) then
		if enemy and isKilled(enemy) then
			farmState.lastGoal = nil
		end
		enemy = isLevelInRange() and findBestTarget() or nil
		farmState.enemy = enemy
	end

	local hoverPoint = nil
	if enemy then
		hoverPoint = getEnemyAnchor(enemy).Position + Vector3.new(0, Config.SliderValue, 0)
		farmState.lastGoal = hoverPoint
		farmState.lostTimer = FARM.LostHoldTime
		attack(character, dt)
	elseif farmState.lastGoal and farmState.lostTimer > 0 then
		farmState.lostTimer = farmState.lostTimer - dt
		hoverPoint = farmState.lastGoal
	else
		farmState.lastGoal = nil
	end

	if farmState.tween and farmState.tween.PlaybackState == Enum.PlaybackState.Completed then
		farmState.tween = nil
		farmState.holdCFrame = farmState.goalCFrame
	end

	farmState.retargetTimer = farmState.retargetTimer - dt
	if farmState.retargetTimer <= 0 then
		farmState.retargetTimer = FARM.RetargetInterval
		local waypoint = root.Position
		if hoverPoint then
			waypoint = getWaypoint(character, humanoid, root, hoverPoint)
		end
		moveTowards(root, waypoint, rotation)
	end

	if farmState.holdCFrame then
		root.CFrame = farmState.holdCFrame
	end
end)

-- ==========================================
-- 6. THÊM CHỨC NĂNG & KÍCH HOẠT THÔNG BÁO
-- ==========================================
CreateSlider("Độ cao bay (dùng chung)", 0, 50, Config.SliderValue, function(value)
	Config.SliderValue = value
end)

CreateToggle("Bay & Farm Boss", Config.Enabled, function(isOn)
	Config.Enabled = isOn
end)

local isOpen = true
makeDraggable(Topbar, MainFrame)
makeDraggable(ToggleBtn, ToggleBtn, function()
	isOpen = not isOpen
	MainFrame.Visible = isOpen
end)

-- Hiện thông báo ngay khi tải xong script
ShowNotification("Bơ Hub", "Đã tải giao diện thành công!", 3)
