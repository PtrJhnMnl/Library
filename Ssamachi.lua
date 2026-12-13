--!nocheck

local CloneRef = cloneref or function(Service) return Service end

local UserInputService = CloneRef(game:GetService("UserInputService"))
local TweenService = CloneRef(game:GetService("TweenService"))
local HttpService = CloneRef(game:GetService("HttpService"))
local TextService = CloneRef(game:GetService("TextService"))
local CoreGui = CloneRef(game:GetService("CoreGui"))
local Players = CloneRef(game:GetService("Players"))

local env = (typeof(getgenv) == "function" and getgenv()) or _G

if env.__SsamachiUI and type(env.__SsamachiUI.Reset) == "function" then
	pcall(env.__SsamachiUI.Reset, env.__SsamachiUI)
end

local Ssamachi = { Version = "2.0.0", Flags = {}, _Windows = {}, _Guis = {} }
env.__SsamachiUI = Ssamachi

local Palette = {
	Background = Color3.fromRGB(10, 10, 11),
	Sidebar = Color3.fromRGB(5, 5, 6),
	Element = Color3.fromRGB(30, 30, 33),
	Well = Color3.fromRGB(62, 62, 67),
	Text = Color3.fromRGB(255, 255, 255),
	SubText = Color3.fromRGB(176, 176, 182),
	Accent = Color3.fromRGB(250, 204, 21),
	AccentText = Color3.fromRGB(20, 20, 22),
	Switch = Color3.fromRGB(250, 204, 21),
}

local Look = {
	Glass = 0.1,
	RowT = 0.3,
	RowHoverT = 0.1, 
	OnFill = Palette.Accent:Lerp(Palette.Background, 0.72), 
	Field = Palette.Sidebar:Lerp(Palette.Background, 0.2),
	Rim = Palette.Text, 
	RimT = 0.92, 
	RimHoverT = 0.84, 
	Dim = Palette.SubText 
}

local function MakeFont(Weight)
	return Font.new("rbxasset://fonts/families/BuilderSans.json", Weight, Enum.FontStyle.Normal)
end

local FontRegular = MakeFont(Enum.FontWeight.Medium)
local FontSemi = MakeFont(Enum.FontWeight.SemiBold)
local FontBold = MakeFont(Enum.FontWeight.Bold)

local function TextWidth(Text, Size, Font)
	local Ok, Bounds = pcall(function()
		return TextService:GetTextSize(tostring(Text), Size, Font, Vector2.new(1000, 200))
	end)

	return Ok and Bounds.X or (#tostring(Text) * Size * 0.62)
end

local Ease = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function New(Class, Props, Children)
	local Obj = Instance.new(Class)

	for K, V in (Props or {}) do
		if K ~= "Parent" then
			Obj[K] = V
		end
	end

	for _, Child in (Children or {}) do
		Child.Parent = Obj
	end

	if Props and Props.Parent then
		Obj.Parent = Props.Parent
	end

	return Obj
end

local function Corner(R)
	return New("UICorner", { CornerRadius = UDim.new(0, R or 4) })
end

local function Pad(T, R, B, L)
	return New("UIPadding", {
		PaddingTop = UDim.new(0, T),
		PaddingRight = UDim.new(0, R or T),
		PaddingBottom = UDim.new(0, B or T),
		PaddingLeft = UDim.new(0, L or R or T),
	})
end

local function List(Gap, Dir)
	return New("UIListLayout", {
		Padding = UDim.new(0, Gap or 6),
		FillDirection = Dir or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function PickFn(...)
	for I = 1, select("#", ...) do
		local F = select(I, ...)

		if typeof(F) == "function" then
			return F
		end
	end

	return nil
end

local function Tween(Obj, Props, T, Style)
	local Info = Ease

	if T ~= nil or Style ~= nil then
		Info = TweenInfo.new(T or 0.18, Style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end

	local Tw = TweenService:Create(Obj, Info, Props)

	Tw:Play()

	return Tw
end

local function Rim(Parent, T, Transparency)
	return New("UIStroke", {
		Parent = Parent,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Look.Rim,
		Transparency = Transparency or Look.RimT,
		Thickness = 1,
	})
end

local function SoftShadow(Parent, Radius, Z)
	local Holder = New("Frame", {
		Parent = Parent,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = Z or 0,
	})

	for I, Step in { { 2, 0.82 }, { 5, 0.88 }, { 9, 0.93 }, { 14, 0.96 } } do
		local Grow = Step[1]

		New("Frame", {
			Parent = Holder,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, math.floor(Grow / 2)),
			Size = UDim2.new(1, Grow * 2, 1, Grow * 2),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = Step[2],
			BorderSizePixel = 0,
			ZIndex = Z or 0,
		}, { Corner(Radius + Grow) })
	end

	return Holder
end

local function RowHover(Area, F, T)
	Area.MouseEnter:Connect(function()
		if not F:GetAttribute("lit") then
			Tween(F, { BackgroundTransparency = Look.RowHoverT })
		end
	end)

	Area.MouseLeave:Connect(function()
		if not F:GetAttribute("lit") then
			Tween(F, { BackgroundTransparency = Look.RowT })
		end
	end)
end

local function Bar(Parent, Color, W, H, X, Y, Rot)
	return New("Frame", {
		Parent = Parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, X or 0, 0.5, Y or 0),
		Size = UDim2.fromOffset(W, H),
		Rotation = Rot or 0,
		BackgroundColor3 = Color,
		BorderSizePixel = 0,
	}, { Corner(1) })
end

local function Chevron(Parent, Color, Transparency)
	local Holder = New("Frame", {
		Parent = Parent,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
	})

	local A = Bar(Holder, Color, 7, 2, -2, 0, 45)
	local B = Bar(Holder, Color, 7, 2, 2, 0, -45)

	A.BackgroundTransparency = Transparency or 0
	B.BackgroundTransparency = Transparency or 0

	return Holder
end

local Icons = {
	["activity"] = 10709752035,
	["arrow-up"] = 10709768939,
	["axe"] = 10709769508,
	["bell"] = 10709775704,
	["bomb"] = 10709781460,
	["bot"] = 10709782230,
	["box"] = 10709782497,
	["bug"] = 10709782845,
	["camera"] = 10709789686,
	["car"] = 10709789810,
	["chevrons-up"] = 10709797622,
	["code"] = 10709810463,
	["coins"] = 10709811110,
	["crosshair"] = 10709818534,
	["eye"] = 10723346959,
	["flag"] = 10723375890,
	["flame"] = 10723376114,
	["gamepad-2"] = 10723395215,
	["gauge"] = 10723395708,
	["gem"] = 10723396000,
	["gift"] = 10723396402,
	["globe"] = 10723404337,
	["hand"] = 10723405649,
	["heart"] = 10723406885,
	["home"] = 10723407389,
	["info"] = 10723415903,
	["key"] = 10723416652,
	["layers"] = 10723424505,
	["layout-grid"] = 10723424838,
	["list"] = 10723433811,
	["lock"] = 10723434711,
	["map"] = 10734886202,
	["map-pin"] = 10734886004,
	["moon"] = 10734897102,
	["mouse-pointer-2"] = 10734898194,
	["move"] = 10734900011,
	["music"] = 10734905958,
	["navigation"] = 10734906744,
	["package"] = 10734909540,
	["palette"] = 10734910430,
	["person-standing"] = 10734920149,
	["plane"] = 10734922971,
	["rocket"] = 10734934585,
	["scan"] = 10734942565,
	["search"] = 10734943674,
	["settings"] = 10734950309,
	["shield"] = 10734951847,
	["shopping-cart"] = 10734952479,
	["skull"] = 10734962068,
	["sprout"] = 10734965572,
	["star"] = 10734966248,
	["sun"] = 10734974297,
	["sword"] = 10734975486,
	["swords"] = 10734975692,
	["target"] = 10734977012,
	["terminal"] = 10734982144,
	["trophy"] = 10747363809,
	["user"] = 10747373176,
	["users"] = 10747373426,
	["wind"] = 10747382750,
	["wrench"] = 10747383470,
}

local EmojiIcons = {
	["⚔"] = "swords",
	["🗡"] = "sword",
	["🏃"] = "person-standing",
	["🚶"] = "person-standing",
	["👤"] = "user",
	["👥"] = "users",
	["👁"] = "eye",
	["👀"] = "eye",
	["⚙"] = "settings",
	["🏠"] = "home",
	["🏡"] = "home",
	["⭐"] = "star",
	["🌟"] = "star",
	["🛡"] = "shield",
	["📦"] = "package",
	["🗺"] = "map",
	["📍"] = "map-pin",
	["🌍"] = "globe",
	["🌎"] = "globe",
	["🌐"] = "globe",
	["🎨"] = "palette",
	["🔥"] = "flame",
	["❤"] = "heart",
	["ℹ"] = "info",
	["📋"] = "list",
	["🎮"] = "gamepad-2",
	["💰"] = "coins",
	["🪙"] = "coins",
	["💵"] = "coins",
	["🛒"] = "shopping-cart",
	["🎵"] = "music",
	["🎶"] = "music",
	["🔔"] = "bell",
	["💻"] = "code",
	["⌨"] = "terminal",
	["🐛"] = "bug",
	["🔧"] = "wrench",
	["🛠"] = "wrench",
	["🔨"] = "wrench",
	["🔍"] = "search",
	["🔎"] = "search",
	["🚗"] = "car",
	["✈"] = "plane",
	["💀"] = "skull",
	["☠"] = "skull",
	["🏆"] = "trophy",
	["🎁"] = "gift",
	["🔑"] = "key",
	["🔒"] = "lock",
	["☀"] = "sun",
	["🌙"] = "moon",
	["📷"] = "camera",
	["🖱"] = "mouse-pointer-2",
	["🚀"] = "rocket",
	["🤖"] = "bot",
	["💎"] = "gem",
	["🚩"] = "flag",
	["🏁"] = "flag",
	["💣"] = "bomb",
	["🪓"] = "axe",
	["🌱"] = "sprout",
	["🌿"] = "sprout",
	["🎯"] = "target",
	["⚡"] = "activity",
	["💨"] = "wind",
	["🧭"] = "navigation",
	["📈"] = "activity",
	["📊"] = "layout-grid",
	["🧱"] = "box",
	["✋"] = "hand",
	["🖐"] = "hand",
	["⏱"] = "gauge",
	["🏎"] = "gauge",
	["⬆"] = "arrow-up",
}

local function ResolveIcon(Icon)
	if type(Icon) == "number" then
		return "rbxassetid://" .. tostring(Icon)
	end

	if type(Icon) ~= "string" or Icon == "" then
		return nil
	end

	if string.find(Icon, "^rbxassetid://") or string.find(Icon, "^rbxthumb://") then
		return Icon
	end

	local Key = string.lower(string.gsub(Icon, "^lucide%-", ""))

	if Icons[Key] then
		return "rbxassetid://" .. Icons[Key]
	end

	local Bare = string.gsub(Icon, "\239\184\143", "")

	Bare = string.gsub(Bare, "%s", "")

	local Ok, First = pcall(function()
		return utf8.char(utf8.codepoint(Bare, 1))
	end)

	local Name = EmojiIcons[Bare] or (Ok and EmojiIcons[First])

	if Name then
		return "rbxassetid://" .. Icons[Name]
	end

	if (utf8.len(Icon) or 99) <= 3 then
		return nil, Icon
	end

	return nil
end

Ssamachi.Icons = Icons

local function Fire(Callback, ...)
	if type(Callback) ~= "function" then
		return
	end

	task.spawn(function(...)
		local Ok, Err = pcall(Callback, ...)

		if not Ok then
			warn("[Ssamachi UI] Callback Error: " .. tostring(Err))
		end
	end, ...)
end

local function Opt(O, ...)
	if type(O) ~= "table" then
		return {}
	end

	return O
end

local function Protect(Gui)
	pcall(function()
		if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
			syn.protect_gui(Gui)
		elseif typeof(protectgui) == "function" then
			protectgui(Gui)
		end
	end)
end

local function MountGui(Name, Order)
	local Gui = New("ScreenGui", {
		Name = Name,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = Order or 9999,
	})

	Protect(Gui)

	local Parented = false
	local Hui = PickFn(gethui, get_hidden_gui, gethiddengui)

	if Hui then
		Parented = pcall(function()
			Gui.Parent = Hui()
		end) and Gui.Parent ~= nil
	end

	if not Parented then
		Parented = pcall(function()
			Gui.Parent = CoreGui
		end) and Gui.Parent ~= nil
	end

	if not Parented then
		local Lp = Players.LocalPlayer

		if not Lp then
			Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
			Lp = Players.LocalPlayer
		end

		Gui.Parent = Lp and Lp:WaitForChild("PlayerGui")
	end

	table.insert(Ssamachi._Guis, Gui)

	return Gui
end

local MouseBinds = {
	[Enum.UserInputType.MouseButton2] = "RMB",
	[Enum.UserInputType.MouseButton3] = "MMB",
}

local function KeyName(Key)
	if Key == nil then
		return "None"
	end

	if MouseBinds[Key] then
		return MouseBinds[Key]
	end

	if typeof(Key) == "EnumItem" then
		return Key.Name
	end

	return tostring(Key)
end

local NotifyHolder
local function GetNotifyHolder()
	if NotifyHolder and NotifyHolder.Parent then
		return NotifyHolder
	end

	local Gui = MountGui("SsamachiUI_Notify", 10000)

	NotifyHolder = New("Frame", {
		Parent = Gui,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.new(0, 270, 1, -36),
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
		}),
	})

	return NotifyHolder
end

local NotifyMax = 5
local NotifyCount = 0
local NotifyShown = {}

function Ssamachi:Notify(O)
	if type(O) == "string" then
		O = { Content = O }
	end

	O = Opt(O)

	local Theme = Palette
	local Duration = tonumber(O.Duration) or 4
	local Holder = GetNotifyHolder()

	NotifyCount += 1

	local Wrap = New("Frame", {
		Parent = Holder,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = NotifyCount,
	})

	local Card = New("Frame", {
		Parent = Wrap,
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = Look.Glass,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(1, 48, 0, 0),
		ZIndex = 1,
	}, { Corner(8) })

	Rim(Card, Theme)

	local Shadow = SoftShadow(Wrap, 8, 0)

	New("Frame", {
		Parent = Card,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 2,
	}, {
		Pad(9, 12, 12, 12),
		List(3),
		New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 16),
			FontFace = FontSemi,
			TextSize = 14,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = tostring(O.Title or "Notice"),
			LayoutOrder = 1,
			ZIndex = 2,
		}),
		New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			FontFace = FontRegular,
			TextSize = 13,
			TextWrapped = true,
			TextColor3 = Theme.SubText,
			TextTransparency = 0.15,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = tostring(O.Content or ""),
			LayoutOrder = 2,
			ZIndex = 2,
		}),
	})

	local Timer = New("Frame", {
		Parent = Card,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -6),
		Size = UDim2.new(1, -24, 0, 2),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, { Corner(1) })

	local Hit = New("TextButton", {
		Parent = Card,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		ZIndex = 4,
	})

	local function Sync()
		local Height = Card.AbsoluteSize.Y

		Wrap.Size = UDim2.new(1, 0, 0, Height)
		Shadow.Size = UDim2.new(1, 0, 0, Height)
		Shadow.Position = Card.Position
	end

	Card:GetPropertyChangedSignal("AbsoluteSize"):Connect(Sync)
	Card:GetPropertyChangedSignal("Position"):Connect(Sync)
	Sync()

	local Entry = { Wrap = Wrap }

	local function Dismiss()
		if Entry.Gone then
			return
		end

		Entry.Gone = true

		for I, E in NotifyShown do
			if E == Entry then
				table.remove(NotifyShown, I)

				break
			end
		end

		if not Card.Parent then
			return
		end

		Tween(Card, { Position = UDim2.new(1, 48, 0, 0) }, 0.25, Enum.EasingStyle.Quint)

		task.delay(0.26, function()
			Wrap:Destroy()
		end)
	end

	Entry.Dismiss = Dismiss
	Hit.MouseButton1Click:Connect(Dismiss)

	table.insert(NotifyShown, Entry)

	while #NotifyShown > NotifyMax do
		NotifyShown[1].Dismiss()
	end

	Tween(Card, { Position = UDim2.new(0, 0, 0, 0) }, 0.35, Enum.EasingStyle.Quint)
	TweenService:Create(Timer, TweenInfo.new(Duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
	task.delay(Duration, Dismiss)
end

local Elements = {}
Elements.__index = Elements

local RowSize = 30

local function Row(self, Height)
	local T = self._Theme

	self._Order += 1

	return New("Frame", {
		Parent = self._Container,
		BackgroundColor3 = T.Element,
		BackgroundTransparency = Look.RowT,
		Size = UDim2.new(1, 0, 0, Height or RowSize),
		LayoutOrder = self._Order,
	}, { Corner(4) })
end

local function RowLabel(Parent, T, Text, Size)
	return New("TextLabel", {
		Parent = Parent,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 0),
		Size = Size or UDim2.new(1, -20, 1, 0),
		FontFace = FontRegular,
		TextSize = 14,
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = tostring(Text or ""),
	})
end

local function Field(Parent, T, Class, Props)
	Props.Parent = Parent
	Props.BackgroundColor3 = Look.Field
	Props.BackgroundTransparency = 0.25

	local Box = New(Class, Props, { Corner(4) })
	local St = Rim(Box, T)

	local function Focus(On)
		Tween(St, {
			Transparency = On and 0.45 or Look.RimT,
			Color = On and (Color3.new(1, 1, 1)) or Look.Rim,
		})
	end

	return Box, Focus
end

local function Unflag(H)
	if H._Flag and Ssamachi.Flags[H._Flag] == H then
		Ssamachi.Flags[H._Flag] = nil
	end
end

local function BaseHandle(Frame, Label)
	local H = {}

	function H:SetText(Text)
		if Label then
			Label.Text = tostring(Text)
		end
	end

	function H:SetVisible(V)
		Frame.Visible = V and true or false
	end

	function H:Destroy()
		Unflag(H)
		Frame:Destroy()
	end

	H.Instance = Frame

	return H
end

local function RegisterFlag(O, Handle, Window, Save, Load)
	if type(O.Flag) == "string" and O.Flag ~= "" then
		Handle._Flag = O.Flag
		Handle._Window = Window

		Handle._Save = Save or function()
			return Handle:Get()
		end

		Handle._Load = Load or function(V)
			if V ~= Handle:Get() then
				Handle:Set(V)
			end
		end

		Ssamachi.Flags[O.Flag] = Handle
		table.insert(Window._Flagged, Handle)
	end
end

local function MarkDirty(H)
	local W = H._Window

	if not (W and H._Flag and W._AutoSave and W._AutoArmed) or W._Loading or W._Destroyed then
		return
	end

	W._SavePending = true
	W._SaveToken += 1

	local Token = W._SaveToken

	task.delay(1, function()
		if W._SaveToken == Token and W._SavePending and not W._Destroyed then
			W:SaveConfig()
		end
	end)
end

function Elements:CreateButton(O)
	O = Opt(O)

	local T = self._Theme
	local F = Row(self)
	local Label = RowLabel(F, T, O.Name or "Button", UDim2.new(1, -40, 1, 0))
	local Icon = Chevron(F, T.Text, 0.5)

	Icon.Rotation = -90

	local Button = New("TextButton", {
		Parent = F,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		AutoButtonColor = false,
	})

	RowHover(Button, F, T)

	Button.MouseButton1Click:Connect(function()
		F.BackgroundColor3 = Look.OnFill

		F.BackgroundTransparency = 0.15

		Tween(F, { BackgroundColor3 = T.Element, BackgroundTransparency = Look.RowHoverT }, 0.4)

		Icon.Position = UDim2.new(1, -6, 0.5, 0)

		Tween(Icon, { Position = UDim2.new(1, -10, 0.5, 0) }, 0.3)

		Fire(O.Callback)
	end)

	local H = BaseHandle(F, Label)

	function H:Fire()
		Fire(O.Callback)
	end

	return H
end

function Elements:CreateToggle(O)
	O = Opt(O)

	local T = self._Theme
	local F = Row(self)
	local Gradient = New("UIGradient", {
		Parent = F,
		Transparency = NumberSequence.new(0),
	})

	local Label = RowLabel(F, T, O.Name or "Toggle", UDim2.new(1, -60, 1, 0))
	local Track = New("Frame", {
		Parent = F,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0, 32, 0, 18),
		BackgroundColor3 = T.Well,
	}, { Corner(9) })

	local Knob = New("Frame", {
		Parent = Track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.new(0, 13, 0, 13),
		BackgroundColor3 = Color3.fromRGB(225, 225, 228),
		ZIndex = 2,
	}, { Corner(7) })

	local Button = New("TextButton", {
		Parent = F,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		ZIndex = 3,
	})

	RowHover(Button, F, T)

	local Value = false
	local Gen = 0
	local Dead = false
	local H = BaseHandle(F, Label)

	function H:Set(V, Silent)
		V = V and true or false

		if V ~= Value or not Silent then
			Gen += 1
		end

		Value = V
		MarkDirty(H)
		F:SetAttribute("lit", Value)

		Gradient.Transparency = Value and NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.45),
			NumberSequenceKeypoint.new(1, 0.85),
		}) or NumberSequence.new(0)

		Tween(F, {
			BackgroundColor3 = Value and Look.OnFill or T.Element,
			BackgroundTransparency = Value and 0.05 or Look.RowT,
		}, 0.25)

		Label.FontFace = Value and FontSemi or FontRegular

		Tween(Track, { BackgroundColor3 = Value and T.Switch or T.Well })

		Tween(Knob, {
			Position = UDim2.new(0, Value and 23 or 9, 0.5, 0),
			BackgroundColor3 = Value and Color3.new(1, 1, 1) or Color3.fromRGB(225, 225, 228),
		}, 0.25)

		if not Silent then
			local Mine = Gen

			Fire(O.Callback, Value, function()
				return Value and Gen == Mine and not Dead
			end)
		end
	end

	function H:_Shutdown()
		if Dead then
			return
		end

		if Value then
			H:Set(false)
		else
			Gen += 1
		end

		Dead = true
	end

	function H:Destroy()
		H:_Shutdown()
		Unflag(H)
		F:Destroy()
	end

	function H:Get()
		return Value
	end

	Button.MouseButton1Click:Connect(function()
		H:Set(not Value)
	end)

	if O.Default == true then
		H:Set(true)
	else
		H:Set(false, true)
	end

	table.insert(self._Window._Toggles, H)
	RegisterFlag(O, H, self._Window)

	return H
end

function Elements:CreateSlider(O)
	O = Opt(O)

	local T = self._Theme
	local Min = tonumber(O.Min) or 0
	local Max = tonumber(O.Max) or 100

	if Max <= Min then
		Max = Min + 1
	end

	local Step = tonumber(O.Step) or 1

	if Step <= 0 then
		Step = 0.01
	end

	local Suffix = tostring(O.Suffix or "")

	local function Places(N)
		local D = 0

		while D < 6 and math.abs(N * 10 ^ D - math.floor(N * 10 ^ D + 0.5)) > 1E-9 do
			D += 1
		end

		return D
	end

	local Decimals = math.max(Places(Step), Places(Min))

	local function Clean(V)
		local M = 10 ^ Decimals

		return math.floor(V * M + 0.5) / M
	end

	local F = Row(self, 46)
	local Label = RowLabel(F, T, O.Name or "Slider", UDim2.new(0.55, -10, 0, 24))

	Label.TextColor3 = Look.Dim

	local ValueBox = New("TextBox", {
		Parent = F,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0.42, -10, 0, 24),
		FontFace = FontSemi,
		TextSize = 14,
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
		ClearTextOnFocus = false,
	})

	local Track = New("Frame", {
		Parent = F,
		Position = UDim2.new(0, 10, 0, 34),
		Size = UDim2.new(1, -20, 0, 3),
		BackgroundColor3 = T.Well,
		BackgroundTransparency = 0.3,
	}, { Corner(2) })

	local Fill = New("Frame", {
		Parent = Track,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = T.Accent,
		ZIndex = 2,
	}, {
		Corner(2),
		New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(150, 150, 150), Color3.new(1, 1, 1)) }),
	})

	local Knob = New("Frame", {
		Parent = Track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 3,
	}, { Corner(6) })

	New("UIStroke", { Parent = Knob, Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1 })
	RowHover(F, F, T)

	local Hit = New("TextButton", {
		Parent = F,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 24),
		Size = UDim2.new(1, 0, 1, -24),
		Text = "",
		ZIndex = 4,
	})

	local Value = Min
	local H = BaseHandle(F, Label)

	local function Format(V)
		if Step % 1 == 0 then
			return tostring(math.floor(V + 0.5))
		end

		return string.format("%." .. tostring(math.min(4, Decimals)) .. "f", V)
	end

	local function Show()
		if not ValueBox:IsFocused() then
			ValueBox.Text = Format(Value) .. Suffix
		end
	end

	function H:Set(V, Silent)
		V = tonumber(V) or Min
		V = Clean(math.clamp(Min + math.floor((V - Min) / Step + 0.5) * Step, Min, Max))

		local Changed = V ~= Value

		Value = V

		local Rel = (Value - Min) / (Max - Min)

		Fill.Size = UDim2.new(Rel, 0, 1, 0)
		Knob.Position = UDim2.new(Rel, 0, 0.5, 0)

		Show()

		if Changed then
			MarkDirty(H)
		end

		if Changed and not Silent then
			Fire(O.Callback, Value)
		end
	end

	function H:Get()
		return Value
	end

	ValueBox.Focused:Connect(function()
		ValueBox.Text = Format(Value)
	end)

	ValueBox.FocusLost:Connect(function()
		local N = tonumber(tostring(ValueBox.Text):match("%-?%d+%.?%d*"))

		if N == nil then
			Show()
		else
			H:Set(N)
		end
	end)

	local Dragging = false

	local function FromX(X)
		local Rel = math.clamp((X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)

		H:Set(Min + Rel * (Max - Min))
	end

	Hit.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			Tween(Knob, { Size = UDim2.fromOffset(15, 15) })
			FromX(Input.Position.X)
		end
	end)

	self._Window:_Connect(UserInputService.InputChanged:Connect(function(Input)
		if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			FromX(Input.Position.X)
		end
	end))

	self._Window:_Connect(UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			if Dragging then
				Tween(Knob, { Size = UDim2.fromOffset(12, 12) })
			end
			Dragging = false
		end
	end))

	Value = Min - 1
	H:Set(O.Default ~= nil and O.Default or Min, true)
	RegisterFlag(O, H, self._Window)

	return H
end

function Elements:CreateDropdown(O)
	O = Opt(O)

	local T = self._Theme
	local Multi = O.Multi == true
	local Options = type(O.Options) == "table" and O.Options or {}
	local F = Row(self)

	F.ClipsDescendants = true

	local Label = RowLabel(F, T, O.Name or "Dropdown", UDim2.new(0.5, -10, 0, RowSize))
	local Body
	local Selected = {}
	local Single = nil
	local Open = false
	local Segmented = false
	local H = BaseHandle(F, Label)
	local ValueLabel, Arrow, SearchBox, OptionsFrame
	local OptionButtons = {}
	local Marks = {}
	local OptHeight, OptGap, ListTop, ListBottom, ListMax = 24, 2, 3, 4, 120
	local SearchOn = false

	local function Matches(Option)
		if not SearchBox or SearchBox.Text == "" then
			return true
		end

		return string.find(string.lower(tostring(Option)), string.lower(SearchBox.Text), 1, true) ~= nil
	end

	local function VisibleCount()
		local N = 0

		for _, Option in Options do
			if Matches(Option) then
				N += 1
			end
		end

		return N
	end

	local function Fit(Instant)
		local Height = RowSize
		local ListHeight = 0

		if Segmented then
			Height = 56
		elseif Open and #Options > 0 then
			ListHeight = math.clamp(VisibleCount() * (OptHeight + OptGap) - OptGap, OptHeight, ListMax)
			Height = RowSize + (SearchOn and 32 or ListTop) + ListHeight + ListBottom
		end

		if OptionsFrame then
			OptionsFrame.Size = UDim2.new(1, -12, 0, ListHeight)
		end

		local Size = UDim2.new(1, 0, 0, Height)

		if Instant then
			F.Size = Size
		else
			Tween(F, { Size = Size }, 0.25)
		end

		if Arrow then
			Tween(Arrow, { Rotation = Open and 180 or 0 })
		end
	end

	local function Render()
		if ValueLabel then
			if Multi then
				local Names = {}

				for _, Option in Options do
					if Selected[Option] then
						table.insert(Names, tostring(Option))
					end
				end

				ValueLabel.Text = #Names > 0 and table.concat(Names, ", ") or "None"
			else
				ValueLabel.Text = Single ~= nil and tostring(Single) or "None"
			end
		end

		for Option, B in OptionButtons do
			local On = Multi and Selected[Option] or (not Multi and Single == Option)

			B.BackgroundTransparency = On and 0 or 1
			B.TextTransparency = On and 0 or 0.4

			if Marks[Option] then
				Marks[Option].Visible = On and true or false
			end
		end
	end

	local function Value()
		if Multi then
			local Out = {}

			for _, Option in Options do
				if Selected[Option] then
					table.insert(Out, Option)
				end
			end

			return Out
		end

		return Single
	end

	local function Filter()
		for Option, B in OptionButtons do
			B.Visible = Matches(Option)
		end

		Fit()
	end

	local function Pick(Option)
		if Multi then
			Selected[Option] = not Selected[Option] or nil
		else
			Single = Option

			if not Segmented then
				Open = false

				Fit()
			end
		end

		Render()
		MarkDirty(H)
		Fire(O.Callback, Value())
	end

	local function Build()
		if Body then
			Body:Destroy()
		end

		OptionButtons, Marks, ValueLabel, Arrow, SearchBox, OptionsFrame = {}, {}, nil, nil, nil, nil
		Segmented = not Multi and #Options >= 2 and #Options <= 3
		Body = New("Frame", {
			Parent = F,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
		})

		if Segmented then
			Open = false
			Label.Size = UDim2.new(1, -20, 0, 26)

			local Seg = New("Frame", {
				Parent = Body,
				Position = UDim2.new(0, 6, 0, 26),
				Size = UDim2.new(1, -12, 0, 24),
				BackgroundColor3 = Look.Field,
				BackgroundTransparency = 0.3,
			}, {
				Corner(4),
				Pad(2),
				New("UIListLayout", {
					Padding = UDim.new(0, 3),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})

			local N = #Options

			for I, Option in Options do
				local B = New("TextButton", {
					Parent = Seg,
					BackgroundColor3 = T.Well,
					BackgroundTransparency = 1,
					Size = UDim2.new(1 / N, -(3 * (N - 1)) / N, 1, 0),
					FontFace = FontSemi,
					TextSize = 13,
					TextColor3 = T.Text,
					TextTransparency = 0.4,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = tostring(Option),
					AutoButtonColor = false,
					LayoutOrder = I,
				}, { Corner(3) })

				B.MouseEnter:Connect(function()
					B.TextTransparency = 0
				end)

				B.MouseLeave:Connect(Render)

				B.MouseButton1Click:Connect(function()
					Pick(Option)
				end)

				OptionButtons[Option] = B
			end
		else
			Label.Size = UDim2.new(0.5, -10, 0, RowSize)

			local Head = New("TextButton", {
				Parent = Body,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, RowSize),
				Text = "",
			})

			ValueLabel = New("TextLabel", {
				Parent = Head,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -28, 0, 0),
				Size = UDim2.new(0.5, -28, 1, 0),
				FontFace = FontRegular,
				TextSize = 13,
				TextColor3 = Look.Dim,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Text = "",
			})

			Arrow = Chevron(Head, T.Text, 0.45)
			RowHover(Head, F, T)

			Head.MouseButton1Click:Connect(function()
				Open = not Open

				if SearchBox then
					SearchBox.Text = ""
				end

				Filter()
			end)

			SearchOn = #Options > 3

			if SearchOn then
				SearchBox = New("TextBox", {
					Parent = Body,
					BackgroundColor3 = Look.Field,
					BackgroundTransparency = 0.2,
					Position = UDim2.new(0, 8, 0, RowSize + 4),
					Size = UDim2.new(1, -16, 0, 22),
					FontFace = FontRegular,
					TextSize = 12,
					TextColor3 = T.Text,
					PlaceholderColor3 = Look.Dim:Lerp(Look.Field, 0.35),
					PlaceholderText = "Search",
					Text = "",
					ClearTextOnFocus = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, { Corner(4), Pad(0, 8, 0, 8) })

				SearchBox:GetPropertyChangedSignal("Text"):Connect(Filter)
			end

			OptionsFrame = New("ScrollingFrame", {
				Parent = Body,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 6, 0, RowSize + (SearchOn and 32 or ListTop)),
				Size = UDim2.new(1, -12, 0, 0),
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = T.Text,
				ScrollBarImageTransparency = 0.75,
				ScrollingDirection = Enum.ScrollingDirection.Y,
			}, { List(OptGap) })

			for I, Option in Options do
				local B = New("TextButton", {
					Parent = OptionsFrame,
					BackgroundColor3 = T.Well,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, OptHeight),
					FontFace = FontRegular,
					TextSize = 13,
					TextColor3 = T.Text,
					TextTransparency = 0.4,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = tostring(Option),
					AutoButtonColor = false,
					LayoutOrder = I,
				}, { Corner(4), Pad(0, 10, 0, 18) })

				Marks[Option] = New("Frame", {
					Parent = B,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, -10, 0.5, 0),
					Size = UDim2.fromOffset(3, 12),
					BackgroundColor3 = T.Accent,
					Visible = false,
				}, { Corner(2) })

				B.MouseEnter:Connect(function()
					B.TextTransparency = 0
				end)

				B.MouseLeave:Connect(Render)

				B.MouseButton1Click:Connect(function()
					Pick(Option)
				end)

				OptionButtons[Option] = B
			end
		end

		Render()
		Filter()
		Fit(true)
	end

	function H:Set(V, Silent)
		if Multi then
			Selected = {}

			if type(V) == "table" then
				for _, X in V do
					Selected[X] = true
				end
			elseif V ~= nil then
				Selected[V] = true
			end
		else
			Single = V
		end

		Render()
		MarkDirty(H)

		if not Silent then
			Fire(O.Callback, Value())
		end
	end

	function H:Get()
		return Value()
	end

	function H:Refresh(NewOptions, Keep)
		Options = type(NewOptions) == "table" and NewOptions or {}

		local Dropped = false

		if not Keep then
			Selected = {}
			Single = nil
			MarkDirty(H)
		else
			for X in Selected do
				if not table.find(Options, X) then
					Selected[X] = nil
					Dropped = true
				end
			end

			if Single ~= nil and not table.find(Options, Single) then
				Single = nil
				Dropped = true
			end
		end

		Build()

		if Dropped then
			MarkDirty(H)
			Fire(O.Callback, Value())
		end
	end

	Build()

	if O.Default ~= nil then
		H:Set(O.Default, true)
	end

	RegisterFlag(O, H, self._Window, nil, function(V)
		H:Set(V)
	end)

	return H
end

function Elements:CreateInput(O)
	O = Opt(O)

	local T = self._Theme
	local F = Row(self)
	local Label = RowLabel(F, T, O.Name or "Input", UDim2.new(0.45, -12, 1, 0))
	local Box, Focus = Field(F, T, "TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.new(0.55, -4, 0, 22),
		FontFace = FontRegular,
		TextSize = 13,
		TextColor3 = T.Text,
		PlaceholderColor3 = Look.Dim:Lerp(Look.Field, 0.35),
		PlaceholderText = tostring(O.Placeholder or "Type here..."),
		Text = tostring(O.Default or ""),
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	Pad(0, 8).Parent = Box
	RowHover(F, F, T)

	Box.Focused:Connect(function()
		Focus(true)
	end)

	local function Parse(Text)
		if O.Numeric then
			return tonumber(Text)
		end

		return Text
	end

	local Last = Parse(Box.Text)
	local H

	Box.FocusLost:Connect(function(Enter)
		Focus(false)

		if O.OnEnterOnly and not Enter then
			return
		end

		local V = Parse(Box.Text)

		if V == nil then
			Box.Text = Last ~= nil and tostring(Last) or ""
			return
		end

		Last = V
		MarkDirty(H)
		Fire(O.Callback, V)

		if O.ClearOnSubmit then
			Box.Text = ""
		end
	end)

	H = BaseHandle(F, Label)

	function H:Set(V, Silent)
		local Text = V == nil and "" or tostring(V)
		local P = Parse(Text)

		if P == nil and O.Numeric then
			Box.Text = Last ~= nil and tostring(Last) or ""
			return
		end

		Box.Text = Text

		if P ~= nil then
			Last = P
		end

		MarkDirty(H)

		if not Silent and P ~= nil then
			Fire(O.Callback, P)
		end
	end

	function H:Get()
		return Parse(Box.Text)
	end

	RegisterFlag(O, H, self._Window)

	return H
end

function Elements:CreateKeybind(O)
	O = Opt(O)

	local T = self._Theme
	local F = Row(self)
	local Label = RowLabel(F, T, O.Name or "Keybind", UDim2.new(1, -104, 1, 0))
	local Button, Focus = Field(F, T, "TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.new(0, 80, 0, 22),
		FontFace = FontSemi,
		TextSize = 13,
		TextColor3 = T.Text,
		Text = "",
		AutoButtonColor = false,
	})

	RowHover(F, F, T)

	local function ToKey(K)
		if K == "MouseButton2" or K == "MouseButton3" then
			return Enum.UserInputType[K]
		end

		if type(K) == "string" then
			local Ok, V = pcall(function()
				return Enum.KeyCode[K]
			end)

			K = Ok and V or nil
		end

		if typeof(K) ~= "EnumItem" then
			return nil
		end

		if K.EnumType == Enum.UserInputType and not MouseBinds[K] then
			return nil
		end

		return K
	end

	local Key = ToKey(O.Default)
	local Listening = false
	local H = BaseHandle(F, Label)
	local W = self._Window

	local function Render()
		Button.Text = Listening and "..." or KeyName(Key)

		Focus(Listening)

		if Listening then
			W._Binding = H
		elseif W._Binding == H then
			W._Binding = nil
		end
	end

	function H:Set(K, Silent)
		Key = ToKey(K)

		Render()
		MarkDirty(H)

		if not Silent then
			Fire(O.Changed, Key)
		end
	end

	function H:Get()
		return Key
	end

	Button.MouseButton1Click:Connect(function()
		Listening = true
		Render()
	end)

	self._Window:_Connect(UserInputService.InputBegan:Connect(function(Input, GameProcessed)
		if Listening then
			local InputType = Input.UserInputType

			if InputType == Enum.UserInputType.Keyboard or MouseBinds[InputType] then
				W._BindInput = Input
			end

			if InputType == Enum.UserInputType.Keyboard then
				Listening = false

				if Input.KeyCode == Enum.KeyCode.Escape then
					Render()
				elseif Input.KeyCode == Enum.KeyCode.Backspace then
					H:Set(nil)
				else
					H:Set(Input.KeyCode)
				end
			elseif MouseBinds[InputType] then
				Listening = false
				H:Set(InputType)
			elseif InputType == Enum.UserInputType.MouseButton1 or InputType == Enum.UserInputType.Touch then
				Listening = false
				Render()
			end

			return
		end

		if GameProcessed or Key == nil or W._Binding or Input == W._BindInput then
			return
		end

		if Input.KeyCode == Key or Input.UserInputType == Key then
			Fire(O.Callback)
		end
	end))

	Render()

	RegisterFlag(O, H, self._Window, function()
		return Key and Key.Name or ""
	end, function(V)
		if ToKey(V) ~= Key then
			H:Set(V)
		end
	end)

	return H
end

function Elements:CreateLabel(Text)
	local Color = nil

	if type(Text) == "table" then
		Color = Text.Color
		Text = Text.Text or Text.Name
	end

	local T = self._Theme
	self._Order += 1

	local F = New("Frame", {
		Parent = self._Container,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = self._Order,
	})

	local Label = RowLabel(F, T, Text or "")

	Label.Position = UDim2.new(0, 4, 0, 0)
	Label.Size = UDim2.new(1, -8, 1, 0)

	local Dim = Look.Dim

	Label.TextColor3 = typeof(Color) == "Color3" and Color or Dim
	Label.TextSize = 13

	local H = BaseHandle(F, Label)

	function H:SetColor(C)
		Label.TextColor3 = typeof(C) == "Color3" and C or Dim
	end

	function H:SetText(NewText, C)
		Label.Text = tostring(NewText)

		if C ~= nil then
			H:SetColor(C)
		end
	end

	return H
end

function Elements:CreateParagraph(O)
	O = Opt(O)

	local T = self._Theme
	self._Order += 1

	local F = New("Frame", {
		Parent = self._Container,
		BackgroundColor3 = T.Element,
		BackgroundTransparency = Look.RowT,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._Order,
	}, { Corner(4), Pad(8, 10, 9, 10), List(3) })

	local Title = New("TextLabel", {
		Parent = F,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		FontFace = FontSemi,
		TextSize = 14,
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(O.Title or ""),
		LayoutOrder = 1,
	})

	local Content = New("TextLabel", {
		Parent = F,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		FontFace = FontRegular,
		TextSize = 13,
		TextWrapped = true,
		TextColor3 = Look.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(O.Content or ""),
		LayoutOrder = 2,
	})

	local H = BaseHandle(F, Title)

	function H:SetContent(Text)
		Content.Text = tostring(Text)
	end

	function H:Set(O2)
		O2 = Opt(O2)

		if O2.Title ~= nil then
			Title.Text = tostring(O2.Title)
		end

		if O2.Content ~= nil then
			Content.Text = tostring(O2.Content)
		end
	end

	return H
end

function Elements:CreateDivider(O)
	O = Opt(O)

	local T = self._Theme
	self._Order += 1

	local F = New("Frame", {
		Parent = self._Container,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, O.Space and 8 or 9),
		LayoutOrder = self._Order,
	})

	if not O.Space then
		New("Frame", {
			Parent = F,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0),
			Size = UDim2.new(1, -8, 0, 1),
			BackgroundColor3 = Look.Rim,
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
		})
	end

	return BaseHandle(F, nil)
end

local function ImageId(V)
	if type(V) == "number" then
		return "rbxassetid://" .. math.floor(V)
	end

	V = tostring(V or "")

	if V:match("^%d+$") then
		return "rbxassetid://" .. V
	end

	return V
end

function Elements:CreateImage(O)
	if type(O) ~= "table" then
		O = { Image = O }
	end

	local F = Row(self, 140)
	local Img = New("ImageLabel", {
		Parent = F,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 0, 8),
		Size = UDim2.new(1, -16, 1, -16),
		ScaleType = Enum.ScaleType.Fit,
		Image = ImageId(O.Image),
	}, { Corner(4) })

	local H = BaseHandle(F, nil)

	function H:Set(V)
		Img.Image = ImageId(V)
	end

	function H:Get()
		return Img.Image
	end

	H.Image = Img

	return H
end

function Elements:CreateProgress(O)
	O = Opt(O)

	local T = self._Theme
	local Max = tonumber(O.Max) or 100

	if Max <= 0 then
		Max = 100
	end

	local F = Row(self, 40)
	local Label = RowLabel(F, T, O.Name or "Progress", UDim2.new(0.65, -10, 0, 24))

	Label.TextColor3 = Look.Dim

	local ValueLabel = New("TextLabel", {
		Parent = F,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0.35, -10, 0, 24),
		FontFace = FontSemi,
		TextSize = 14,
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
	})

	local Track = New("Frame", {
		Parent = F,
		Position = UDim2.new(0, 10, 0, 28),
		Size = UDim2.new(1, -20, 0, 4),
		BackgroundColor3 = T.Well,
		BackgroundTransparency = 0.3,
		ClipsDescendants = true,
	}, { Corner(2) })

	local Fill = New("Frame", {
		Parent = Track,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = T.Accent,
	}, {
		Corner(2),
		New("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(150, 150, 150), Color3.new(1, 1, 1)) }),
	})

	local Value = 0
	local H = BaseHandle(F, Label)

	function H:Set(V)
		Value = math.clamp(tonumber(V) or 0, 0, Max)

		local Rel = Value / Max

		Tween(Fill, { Size = UDim2.new(Rel, 0, 1, 0) }, 0.35)
		ValueLabel.Text = tostring(math.floor(Rel * 100 + 0.5)) .. "%"
	end

	function H:Get()
		return Value
	end

	function H:SetMax(M)
		M = tonumber(M)

		if M and M > 0 then
			Max = M
			H:Set(Value)
		end
	end

	H:Set(O.Value or O.Default or 0)

	return H
end

function Elements:CreateStat(O)
	O = Opt(O)

	local T = self._Theme
	local F = Row(self)
	local Label = RowLabel(F, T, O.Name or "Stat", UDim2.new(0.55, -10, 1, 0))
	local ValueLabel = New("TextLabel", {
		Parent = F,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0.45, -10, 1, 0),
		FontFace = FontBold,
		TextSize = 15,
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
	})

	local Decimals = math.clamp(math.floor(tonumber(O.Decimals) or 0), 0, 4)
	local Prefix, Suffix = tostring(O.Prefix or ""), tostring(O.Suffix or "")

	local function Format(N)
		local S = string.format("%." .. Decimals .. "f", N)
		local Int, Rest = S:match("^(-?%d+)(.*)$")

		if Int then
			Int = Int:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(-?),", "%1")
			S = Int .. Rest
		end

		return Prefix .. S .. Suffix
	end

	local Shown = New("NumberValue", { Value = 0 })

	Shown.Changed:Connect(function(V)
		ValueLabel.Text = Format(V)
	end)

	local Value = tonumber(O.Value or O.Default) or 0

	Shown.Value = Value
	ValueLabel.Text = Format(Value)

	local H = BaseHandle(F, Label)

	function H:Set(V)
		V = tonumber(V) or 0

		if V == Value then
			return
		end

		local Up = V > Value

		Value = V
		TweenService:Create(Shown, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Value = V }):Play()
		ValueLabel.TextColor3 = Up and T.Switch or T.Accent

		Tween(ValueLabel, { TextColor3 = T.Text }, 0.8)
	end

	function H:Add(N)
		H:Set(Value + (tonumber(N) or 0))
	end

	function H:Get()
		return Value
	end

	local Destroy = H.Destroy

	function H:Destroy()
		Shown:Destroy()
		Destroy(H)
	end

	return H
end

function Elements:CreateColorPicker(O)
	O = Opt(O)

	local T = self._Theme
	local F = Row(self)

	F.ClipsDescendants = true

	local Label = RowLabel(F, T, O.Name or "Colour", UDim2.new(1, -70, 0, RowSize))
	local Head = New("TextButton", {
		Parent = F,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, RowSize),
		Text = "",
	})

	RowHover(Head, F, T)

	local Swatch = New("Frame", {
		Parent = Head,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(30, 16),
	}, { Corner(4) })

	Rim(Swatch, T, 0.75)

	local PanelHeight = 118
	local Panel = New("Frame", {
		Parent = F,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, RowSize),
		Size = UDim2.new(1, 0, 0, PanelHeight),
	})

	local Sv = New("Frame", {
		Parent = Panel,
		Position = UDim2.new(0, 10, 0, 4),
		Size = UDim2.new(1, -52, 0, 100),
		BackgroundColor3 = Color3.new(1, 0, 0),
	}, { Corner(4) })

	New("Frame", {
		Parent = Sv,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, {
		Corner(4),
		New("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})

	New("Frame", {
		Parent = Sv,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
	}, {
		Corner(4),
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})

	local SvDot = New("Frame", {
		Parent = Sv,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { Corner(5) })

	New("UIStroke", { Parent = SvDot, Color = Color3.new(1, 1, 1), Thickness = 2 })

	local HueKeys = {}

	for I = 0, 6 do
		table.insert(HueKeys, ColorSequenceKeypoint.new(I / 6, Color3.fromHSV((I % 6) / 6, 1, 1)))
	end

	local HueBar = New("Frame", {
		Parent = Panel,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 4),
		Size = UDim2.new(0, 14, 0, 100),
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, {
		Corner(4),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(HueKeys) }),
	})

	local HueMark = New("Frame", {
		Parent = HueBar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, 4, 0, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 3,
	}, { Corner(1) })

	New("UIStroke", { Parent = HueMark, Color = Color3.new(0, 0, 0), Transparency = 0.5 })

	local Hex, Focus = Field(Panel, T, "TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 4),
		Size = UDim2.new(0, 0, 0, 0),
		Visible = false,
		Text = "",
	})

	Hex.Parent = Head
	Hex.AnchorPoint = Vector2.new(1, 0.5)
	Hex.Position = UDim2.new(1, -46, 0.5, 0)
	Hex.Size = UDim2.fromOffset(68, 20)
	Hex.FontFace = FontRegular
	Hex.TextSize = 12
	Hex.TextColor3 = T.Text
	Hex.ClearTextOnFocus = false

	local Hue, Sat, Val = 0, 1, 1
	local Open = false
	local H = BaseHandle(F, Label)

	local function Color()
		return Color3.fromHSV(Hue, Sat, Val)
	end

	local function Render()
		local C = Color()

		Swatch.BackgroundColor3 = C
		Sv.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
		SvDot.Position = UDim2.new(Sat, 0, 1 - Val, 0)
		HueMark.Position = UDim2.new(0.5, 0, Hue, 0)

		if not Hex:IsFocused() then
			Hex.Text = "#" .. C:ToHex():upper()
		end
	end

	local function Changed(Silent)
		Render()
		MarkDirty(H)

		if not Silent then
			Fire(O.Callback, Color())
		end
	end

	function H:Set(C, Silent)
		if type(C) == "string" then
			local Ok, Parsed = pcall(Color3.fromHex, C)

			C = Ok and Parsed or nil
		end

		if typeof(C) ~= "Color3" then
			return
		end

		local Hh, Ss, Vv = C:ToHSV()

		if Ss > 0 then
			Hue = Hh
		end

		Sat, Val = Ss, Vv

		Changed(Silent)
	end

	function H:Get()
		return Color()
	end

	Head.MouseButton1Click:Connect(function()
		Open = not Open
		Hex.Visible = Open

		Tween(F, { Size = UDim2.new(1, 0, 0, Open and RowSize + PanelHeight or RowSize) }, 0.25)
	end)

	Hex.Focused:Connect(function()
		Focus(true)
	end)

	Hex.FocusLost:Connect(function()
		Focus(false)

		local Text = Hex.Text:gsub("#", ""):gsub("%s", "")
		local Ok, C = pcall(Color3.fromHex, Text)

		if Ok and #Text == 6 then
			H:Set(C)
		else
			Render()
		end
	end)

	local Dragging

	local function Update(Pos)
		if Dragging == "sv" then
			local P, S = Sv.AbsolutePosition, Sv.AbsoluteSize

			Sat = math.clamp((Pos.X - P.X) / math.max(S.X, 1), 0, 1)
			Val = 1 - math.clamp((Pos.Y - P.Y) / math.max(S.Y, 1), 0, 1)

			Changed()
		elseif Dragging == "hue" then
			local P, S = HueBar.AbsolutePosition, HueBar.AbsoluteSize

			Hue = math.clamp((Pos.Y - P.Y) / math.max(S.Y, 1), 0, 0.999)

			Changed()
		end
	end

	local function Begin(Kind)
		return function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = Kind
				Update(Input.Position)
			end
		end
	end

	Sv.InputBegan:Connect(Begin("sv"))
	HueBar.InputBegan:Connect(Begin("hue"))

	self._Window:_Connect(UserInputService.InputChanged:Connect(function(Input)
		if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			Update(Input.Position)
		end
	end))

	self._Window:_Connect(UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = nil
		end
	end))

	H:Set(typeof(O.Default) == "Color3" and O.Default or (type(O.Default) == "string" and O.Default) or T.Accent, true)

	RegisterFlag(O, H, self._Window, function()
		return Color():ToHex()
	end, function(V)
		if type(V) == "string" then
			H:Set(V)
		end
	end)

	return H
end

local function Container(Window, Frame, TabItem)
	return setmetatable({
		_Window = Window,
		_Tab = TabItem,
		_Theme = Window._Theme,
		_Container = Frame,
		_Order = 0,
	}, Elements)
end

local Tab = setmetatable({}, { __index = Elements })
Tab.__index = Tab

function Tab:CreateSection(Name)
	if type(Name) == "table" then
		Name = Name.Name or Name.Title
	end

	local T = self._Theme
	self._Order += 1

	local F = New("Frame", {
		Parent = self._Container,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self._Order,
	}, { List(4) })

	local Header = New("TextLabel", {
		Parent = F,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 18),
		FontFace = FontSemi,
		TextSize = 12,
		TextColor3 = Look.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = tostring(Name or "Section"),
		LayoutOrder = 0,
	}, { Pad(6, 0, 0, 3) })

	local S = Container(self._Window, F, self._Tab)

	function S:SetText(Text)
		Header.Text = tostring(Text)
	end

	function S:Destroy()
		F:Destroy()
	end

	S.Instance = F

	return S
end

local Window = {}

Window.__index = Window

function Window:_Connect(Conn)
	table.insert(self._Conns, Conn)

	return Conn
end

function Window:_Pop(From, To, Duration)
	local V = self._PopValue

	if not V then
		return
	end

	V.Value = From
	TweenService:Create(V, TweenInfo.new(Duration or 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Value = To }):Play()
end

function Window:Toggle(V)
	if V == nil then
		V = not self._Shown
	end

	V = V and true or false

	if V == self._Shown then
		return
	end

	self._Shown = V
	self._VisToken += 1

	local Token = self._VisToken

	if V then
		self._Main.Visible = true
		self:_Pop(0.94, 1, 0.3)
	else
		self:_Pop(1, 0.95, 0.12)

		task.delay(0.12, function()
			if self._VisToken == Token and not self._Shown and not self._Destroyed then
				self._Main.Visible = false
			end
		end)
	end
end

function Window:SetTitle(Text)
	self._Title.Text = tostring(Text)
end

function Window:Destroy()
	if self._Destroyed then
		return
	end

	self._Destroyed = true

	if self._SavePending then
		pcall(self.SaveConfig, self)
	end

	for _, ToggleItem in self._Toggles do
		pcall(ToggleItem._Shutdown, ToggleItem)
	end

	self._Toggles = {}

	for _, C in self._Conns do
		pcall(function()
			C:Disconnect()
		end)
	end

	self._Conns = {}

	for FlagName, FlagHandle in Ssamachi.Flags do
		if FlagHandle._Window == self then
			Ssamachi.Flags[FlagName] = nil
		end
	end

	for I, W in Ssamachi._Windows do
		if W == self then
			table.remove(Ssamachi._Windows, I)

			break
		end
	end

	if self._Gui then
		self._Gui:Destroy()
	end
end

function Window:SelectTab(TabItem)
	local T = self._Theme

	for _, Other in self._Tabs do
		local On = Other == TabItem

		Other._Selected = On

		Tween(Other._Button, { BackgroundTransparency = On and 0.05 or 1 })
		Tween(Other._ButtonLabel, { TextColor3 = On and T.Text or Look.Dim })

		if Other._Icon then
			Tween(Other._Icon, { ImageColor3 = On and T.Text or Look.Dim })
		end

		Tween(Other._Stroke, { Transparency = On and Look.RimT or 1 })

		Other._ButtonLabel.FontFace = On and FontSemi or FontRegular

		if On and not Other._Page.Visible then
			Other._Page.Position = UDim2.new(0, 0, 0, 8)
			Other._Page.Visible = true

			Tween(Other._Page, { Position = UDim2.new(0, 0, 0, 0) }, 0.3)
		elseif not On then
			Other._Page.Visible = false
		end
	end

	self._Current = TabItem
end

function Window:CreateTab(O)
	if type(O) == "string" then
		O = { Name = O }
	end

	O = Opt(O)

	local T = self._Theme
	local Index = #self._Tabs + 1
	local Button = New("TextButton", {
		Parent = self._TabList,
		BackgroundColor3 = Look.OnFill,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 28),
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = Index,
	}, {
		Corner(5),
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.55),
			}),
		}),
	})

	local Stroke = Rim(Button, T, 1)
	local Image, Emoji = ResolveIcon(O.Icon)
	local TextX = Image and 32 or 10
	local IconImage

	if Image then
		IconImage = New("ImageLabel", {
			Parent = Button,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(15, 15),
			Image = Image,
			ImageColor3 = Look.Dim,
		})
	end

	local LabelText = (Emoji and (Emoji .. "  ") or "") .. tostring(O.Name or ("Tab " .. Index))
	local ButtonLabel = New("TextLabel", {
		Parent = Button,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, TextX, 0, 0),
		Size = UDim2.new(1, -TextX - 4, 1, 0),
		FontFace = FontRegular,
		TextSize = 14,
		TextColor3 = Look.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = LabelText,
	})

	local Page = New("ScrollingFrame", {
		Parent = self._Pages,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = T.Text,
		ScrollBarImageTransparency = 0.75,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
	}, { Pad(1, 10, 10, 8), List(4) })

	local TabItem = Container(self, Page)

	setmetatable(TabItem, Tab)

	TabItem._Tab = TabItem
	TabItem._Page = Page
	TabItem._Button = Button
	TabItem._ButtonLabel = ButtonLabel
	TabItem._Stroke = Stroke
	TabItem._Icon = IconImage
	TabItem._LabelWidth = TextWidth(LabelText, 15, Enum.Font.GothamMedium)

	function TabItem:Select()
		self._Window:SelectTab(self)
	end

	Button.MouseButton1Click:Connect(function()
		self:SelectTab(TabItem)
	end)

	Button.MouseEnter:Connect(function()
		if not TabItem._Selected then
			Tween(ButtonLabel, { TextColor3 = T.Text })

			if IconImage then
				Tween(IconImage, { ImageColor3 = T.Text })
			end
		end
	end)

	Button.MouseLeave:Connect(function()
		if not TabItem._Selected then
			Tween(ButtonLabel, { TextColor3 = Look.Dim })

			if IconImage then
				Tween(IconImage, { ImageColor3 = Look.Dim })
			end
		end
	end)

	table.insert(self._Tabs, TabItem)
	self._ApplySide()

	if Index == 1 then
		self:SelectTab(TabItem)
	end

	return TabItem
end

local ConfigRoot = "Ssamachi"

local function CleanName(S, Fallback)
	S = tostring(S or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")

	if S == "" then
		return Fallback
	end

	return S:sub(1, 60)
end

local function CanFiles()
	return type(writefile) == "function" and type(readfile) == "function"
end

function Window:_ConfigPath(Name)
	return self._ConfigDir .. "/" .. CleanName(Name, "Default") .. ".json"
end

function Window:SaveConfig(Name)
	Name = Name or self._ConfigName

	self._SavePending = false

	if not CanFiles() then
		return false, "This Executor can't Save files"
	end

	local Values = {}

	for _, H in self._Flagged do
		if Ssamachi.Flags[H._Flag] == H then
			local Ok, V = pcall(H._Save)

			if Ok and V ~= nil then
				Values[H._Flag] = V
			end
		end
	end

	local Ok, Err = pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(self._ConfigDir) then
			makefolder(self._ConfigDir)
		end

		writefile(self:_ConfigPath(Name), HttpService:JSONEncode({ Version = 1, Flags = Values }))
	end)

	if not Ok then
		return false, tostring(Err)
	end

	return true
end

function Window:LoadConfig(Name)
	Name = Name or self._ConfigName

	self._AutoArmed = true

	if not CanFiles() then
		return false, "This Executor can't Read files"
	end

	local Path = self:_ConfigPath(Name)
	local Exists = true

	if type(isfile) == "function" then
		local Ok, Res = pcall(isfile, Path)

		Exists = Ok and Res
	end

	if not Exists then
		return false, "No Saved Config Called " .. CleanName(Name, "Default")
	end

	local Ok, Data = pcall(function()
		return HttpService:JSONDecode(readfile(Path))
	end)

	if not Ok or type(Data) ~= "table" or type(Data.Flags) ~= "table" then
		return false, "That Config File Couldn't be Read"
	end

	self._Loading = true

	for _, H in self._Flagged do
		local V = Data.Flags[H._Flag]

		if V ~= nil and Ssamachi.Flags[H._Flag] == H then
			pcall(H._Load, V)
		end
	end

	self._Loading = false

	return true
end

function Window:ListConfigs()
	local Out = {}

	if type(listfiles) ~= "function" then
		return Out
	end

	local Ok, Files = pcall(listfiles, self._ConfigDir)

	if not Ok or type(Files) ~= "table" then
		return Out
	end

	for _, F in Files do
		local N = tostring(F):match("([^/\\]+)%.json$")

		if N then
			table.insert(Out, N)
		end
	end

	table.sort(Out)

	return Out
end

function Window:DeleteConfig(Name)
	Name = Name or self._ConfigName

	if type(delfile) ~= "function" then
		return false, "This Executor can't Delete files"
	end

	local Path = self:_ConfigPath(Name)

	if type(isfile) == "function" then
		local Ok, Res = pcall(isfile, Path)

		if not (Ok and Res) then
			return false, "No Saved Config Called " .. CleanName(Name, "Default")
		end
	end

	local Ok, Err = pcall(delfile, Path)

	if not Ok then
		return false, tostring(Err)
	end

	return true
end

function Ssamachi:CreateWindow(O)
	O = Opt(O)

	local Theme = Palette
	local Size = typeof(O.Size) == "UDim2" and O.Size or UDim2.fromOffset(470, 360)

	if Size.X.Scale ~= 0 or Size.Y.Scale ~= 0 then
		local Cam = workspace.CurrentCamera
		local Viewport = Cam and Cam.ViewportSize or Vector2.new(1280, 720)

		Size = UDim2.fromOffset(
			math.max(380, math.floor(Size.X.Scale * Viewport.X + Size.X.Offset)),
			math.max(240, math.floor(Size.Y.Scale * Viewport.Y + Size.Y.Offset))
		)
	end

	local ToggleKey = typeof(O.ToggleKey) == "EnumItem" and O.ToggleKey or Enum.KeyCode.RightShift
	local HeaderHeight, SideWidth = 44, 125
	local TitleText = tostring(O.Title or "Ssamachi UI")
	local Gui = MountGui("SsamachiUI")
	local Config = type(O.Config) == "table" and O.Config or {}
	local ConfigName = CleanName(Config.Name or "Default", "Default")
	local ConfigFolder = CleanName(Config.Folder, "")

	if ConfigFolder == "" then
		ConfigFolder = ConfigRoot
	end

	local self = setmetatable({
		_Theme = Theme,
		_Conns = {},
		_Tabs = {},
		_Toggles = {},
		_Gui = Gui,
		_Flagged = {},
		_SaveToken = 0,
		_Shown = true,
		_VisToken = 0,
		_AutoSave = Config.Auto == true,
		_ConfigName = ConfigName,
		_ConfigDir = ConfigFolder,
	}, Window)

	local Root = New("Frame", {
		Parent = Gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = Size,
		BackgroundTransparency = 1,
	})

	self._Main = Root

	SoftShadow(Root, 10, 0)

	local Main = New("Frame", {
		Parent = Root,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = Look.Glass,
		ClipsDescendants = true,
		ZIndex = 1,
	}, { Corner(10) })

	Rim(Main, Theme, 0.9)

	local Scale = New("UIScale", { Parent = Root })
	local FitScale, PopScale = 1, 1

	local function ApplyScale()
		Scale.Scale = FitScale * PopScale
	end

	local function Rescale()
		local Cam = workspace.CurrentCamera

		if not Cam then
			return
		end

		local Viewport = Cam.ViewportSize
		local W, H = Size.X.Offset + 40, Size.Y.Offset + 40

		FitScale = math.clamp(math.min(Viewport.X / W, Viewport.Y / H), 0.5, 1)
		ApplyScale()
	end

	Rescale()

	if workspace.CurrentCamera then
		self:_Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(Rescale))
	end

	self._PopValue = New("NumberValue", { Value = 1 })

	self._PopValue.Changed:Connect(function(V)
		PopScale = V
		ApplyScale()
	end)

	local Top = New("Frame", {
		Parent = Main,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, HeaderHeight),
	})

	local Logo = New("Frame", {
		Parent = Top,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = Theme.Accent,
	}, { Corner(5) })

	New("TextLabel", {
		Parent = Logo,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		FontFace = FontBold,
		TextSize = 14,
		TextColor3 = Theme.AccentText,
		Text = string.upper(string.sub(TitleText:gsub("^%s+", ""), 1, 1)),
	})

	local Titles = New("Frame", {
		Parent = Top,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 41, 0, 0),
		Size = UDim2.new(1, -53, 1, 0),
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	})

	self._Title = New("TextLabel", {
		Parent = Titles,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 17),
		FontFace = FontBold,
		TextSize = 16,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = TitleText,
		LayoutOrder = 1,
	})

	local SubtitleText = tostring(O.Subtitle or "")

	New("TextLabel", {
		Parent = Titles,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 12),
		FontFace = FontRegular,
		TextSize = 11,
		TextColor3 = Look.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = SubtitleText,
		Visible = SubtitleText ~= "",
		LayoutOrder = 2,
	})

	local Divider = New("Frame", {
		Parent = Main,
		Position = UDim2.new(0, SideWidth, 0, HeaderHeight),
		Size = UDim2.new(0, 1, 1, -HeaderHeight),
		BackgroundColor3 = Look.Rim,
		BackgroundTransparency = Look.RimT,
		BorderSizePixel = 0,
	})

	local Lp = Players.LocalPlayer

	if not Lp then
		pcall(function()
			Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		end)

		Lp = Players.LocalPlayer
	end

	local ProfileHeight = Lp and 52 or 0

	self._TabList = New("ScrollingFrame", {
		Parent = Main,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, HeaderHeight),
		Size = UDim2.new(0, SideWidth, 1, -HeaderHeight - ProfileHeight),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	}, { Pad(1, 8, 6, 8), List(3) })

	local Profile

	if Lp then
		Profile = New("Frame", {
			Parent = Main,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 8, 1, -8),
			Size = UDim2.new(0, SideWidth - 16, 0, 38),
			BackgroundColor3 = Theme.Element,
			BackgroundTransparency = Look.RowT,
		}, { Corner(6) })

		local Avatar = New("Frame", {
			Parent = Profile,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = Theme.Well,
			BackgroundTransparency = 1,
		}, { Corner(13) })

		local Initial = New("TextLabel", {
			Parent = Avatar,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			FontFace = FontBold,
			TextSize = 15,
			TextColor3 = Theme.Text,
			Text = string.upper(string.sub(Lp.Name, 1, 1)),
		})

		local Pic = New("ImageLabel", {
			Parent = Avatar,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Image = "",
			ZIndex = 2,
		}, { Corner(13) })

		task.spawn(function()
			local Ok, Url = pcall(function()
				return Players:GetUserThumbnailAsync(Lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)

			if Ok and Url and Pic.Parent then
				Pic.Image = Url
			end
		end)

		local NameLabel = New("TextLabel", {
			Parent = Profile,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 38, 0, 5),
			Size = UDim2.new(1, -42, 0, 15),
			FontFace = FontSemi,
			TextSize = 13,
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = Lp.DisplayName,
		})

		local SubLabel = New("TextLabel", {
			Parent = Profile,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 38, 0, 20),
			Size = UDim2.new(1, -42, 0, 13),
			FontFace = FontRegular,
			TextSize = 11,
			TextColor3 = Look.Dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = "@" .. Lp.Name,
		})

		local HideFile = ConfigRoot .. "/profile-hidden.txt"
		local Hidden = false

		pcall(function()
			Hidden = type(isfile) == "function" and isfile(HideFile) and readfile(HideFile) == "1"
		end)

		local Loaded = false

		local function ShowProfile()
			NameLabel.Text = Hidden and "Hidden" or Lp.DisplayName
			SubLabel.Text = Hidden and "Click to Show" or ("@" .. Lp.Name)
			Pic.Visible = not Hidden
			Initial.Visible = Hidden or not Loaded
			Initial.Text = Hidden and "?" or string.upper(string.sub(Lp.Name, 1, 1))
			Avatar.BackgroundTransparency = (Hidden or not Loaded) and 0.2 or 1
		end

		Pic:GetPropertyChangedSignal("Image"):Connect(function()
			Loaded = Pic.Image ~= ""
			ShowProfile()
		end)

		local Hit = New("TextButton", {
			Parent = Profile,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Text = "",
			ZIndex = 3,
		})

		RowHover(Hit, Profile, Theme)

		Hit.MouseButton1Click:Connect(function()
			Hidden = not Hidden
			ShowProfile()

			pcall(function()
				if type(writefile) == "function" then
					if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(ConfigRoot) then
						makefolder(ConfigRoot)
					end

					writefile(HideFile, Hidden and "1" or "0")
				end
			end)
		end)

		ShowProfile()
	end

	self._Pages = New("Frame", {
		Parent = Main,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, SideWidth + 1, 0, HeaderHeight),
		Size = UDim2.new(1, -SideWidth - 1, 1, -HeaderHeight),
		ClipsDescendants = true,
	})

	local function ApplySide()
		local W = 125

		if Lp then
			W = math.max(W, TextWidth(Lp.DisplayName, 13, Enum.Font.GothamMedium) + 54)
			W = math.max(W, TextWidth("@" .. Lp.Name, 11, Enum.Font.Gotham) + 54)
		end

		for _, Other in self._Tabs do
			W = math.max(W, Other._LabelWidth + (Other._Icon and 34 or 14) + 8)
		end

		SideWidth = math.floor(math.clamp(W, 125, 200))
		Divider.Position = UDim2.new(0, SideWidth, 0, HeaderHeight)

		self._TabList.Size = UDim2.new(0, SideWidth, 1, -HeaderHeight - ProfileHeight)
		self._Pages.Position = UDim2.new(0, SideWidth + 1, 0, HeaderHeight)
		self._Pages.Size = UDim2.new(1, -SideWidth - 1, 1, -HeaderHeight)

		if Profile then
			Profile.Size = UDim2.new(0, SideWidth - 16, 0, 38)
		end
	end

	self._ApplySide = ApplySide

	ApplySide()

	local Grip
	local MinWidth, MinHeight = 380, 240

	Grip = New("TextButton", {
		Parent = Root,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	})

	local GripLines = {
		Bar(Grip, Theme.Text, 10, 2, 0, 0, -45),
		Bar(Grip, Theme.Text, 5, 2, 3, 3, -45),
	}

	for _, G in GripLines do
		G.ZIndex = 5

		G.BackgroundTransparency = 0.7
	end

	local function GripLook(On)
		for _, G in GripLines do
			Tween(G, { BackgroundTransparency = On and 0.2 or 0.7, BackgroundColor3 = On and Theme.Accent or Theme.Text })
		end
	end

	local Resizing, ResizeStart, ResizeFrom, ResizePos

	Grip.MouseEnter:Connect(function()
		GripLook(true)
	end)

	Grip.MouseLeave:Connect(function()
		if not Resizing then
			GripLook(false)
		end
	end)

	Grip.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Resizing = true
			ResizeStart = Input.Position
			ResizeFrom = Vector2.new(Size.X.Offset, Size.Y.Offset)
			ResizePos = Root.Position

			GripLook(true)
		end
	end)

	self:_Connect(UserInputService.InputChanged:Connect(function(Input)
		if Resizing and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			local S = math.max(Scale.Scale, 0.01)
			local D = (Input.Position - ResizeStart) / S
			local Viewport = Gui.AbsoluteSize / S
			local W = math.floor(math.clamp(ResizeFrom.X + D.X, MinWidth, math.max(MinWidth, Viewport.X - 20)))
			local H = math.floor(math.clamp(ResizeFrom.Y + D.Y, MinHeight, math.max(MinHeight, Viewport.Y - 20)))

			Size = UDim2.fromOffset(W, H)
			Root.Size = Size

			local Dw, Dh = (W - ResizeFrom.X) * S / 2, (H - ResizeFrom.Y) * S / 2

			Root.Position = UDim2.new(ResizePos.X.Scale, ResizePos.X.Offset + Dw, ResizePos.Y.Scale, ResizePos.Y.Offset + Dh)
		end
	end))

	self:_Connect(UserInputService.InputEnded:Connect(function(Input)
		if Resizing and (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
			Resizing = false
			GripLook(false)
		end
	end))

	local function ClampPos(Pos)
		local Viewport = Gui.AbsoluteSize
		local AreaSize = Root.AbsoluteSize

		if Viewport.X <= 0 or Viewport.Y <= 0 then
			return Pos
		end

		local Keep = math.min(80, AreaSize.X / 2)
		local Cx = Viewport.X * Pos.X.Scale + Pos.X.Offset
		local Cy = Viewport.Y * Pos.Y.Scale + Pos.Y.Offset

		Cx = math.clamp(Cx, Keep - AreaSize.X / 2, Viewport.X - Keep + AreaSize.X / 2)
		Cy = math.clamp(Cy, AreaSize.Y / 2, math.max(AreaSize.Y / 2, Viewport.Y - HeaderHeight * Scale.Scale + AreaSize.Y / 2))

		return UDim2.new(Pos.X.Scale, Cx - Viewport.X * Pos.X.Scale, Pos.Y.Scale, Cy - Viewport.Y * Pos.Y.Scale)
	end

	self:_Connect(Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		Root.Position = ClampPos(Root.Position)
	end))

	local Dragging, DragStart, StartPos

	Top.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			DragStart = Input.Position
			StartPos = Root.Position
		end
	end)

	self:_Connect(UserInputService.InputChanged:Connect(function(Input)
		if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			local D = Input.Position - DragStart

			Root.Position = ClampPos(UDim2.new(StartPos.X.Scale, StartPos.X.Offset + D.X, StartPos.Y.Scale, StartPos.Y.Offset + D.Y))
		end
	end))

	self:_Connect(UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = false
		end
	end))

	self:_Connect(UserInputService.InputBegan:Connect(function(Input, GameProcessed)
		if not GameProcessed and Input.KeyCode == ToggleKey and not self._Binding and Input ~= self._BindInput then
			self:Toggle()
		end
	end))

	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local Mobile = New("TextButton", {
			Parent = Gui,
			Position = UDim2.new(0, 12, 0, 60),
			Size = UDim2.new(0, 104, 0, 36),
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = Look.Glass,
			FontFace = FontSemi,
			TextSize = 15,
			TextColor3 = Theme.Text,
			Text = "Ssamachi",
			AutoButtonColor = false,
		}, { Corner(8) })

		Rim(Mobile, Theme, Look.RimHoverT)

		local PressAt, PressFrom, Moved

		Mobile.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
				PressAt, PressFrom, Moved = Input.Position, Mobile.Position, false
			end
		end)

		self:_Connect(UserInputService.InputChanged:Connect(function(Input)
			if PressAt and (Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseMovement) then
				local D = Input.Position - PressAt

				if D.Magnitude > 6 then
					Moved = true
				end

				if Moved then
					Mobile.Position = UDim2.new(0, PressFrom.X.Offset + D.X, 0, PressFrom.Y.Offset + D.Y)
				end
			end
		end))

		self:_Connect(UserInputService.InputEnded:Connect(function(Input)
			if PressAt and (Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1) then
				if not Moved then
					self:Toggle()
				end

				PressAt = nil
			end
		end))
	end

	if self._AutoSave then
		task.delay(0.3, function()
			if not self._Destroyed then
				self:LoadConfig()
			end
		end)
	end

	table.insert(Ssamachi._Windows, self)
	self:_Pop(0.92, 1, 0.35)

	return self
end

function Ssamachi:Reset()
	for _, W in table.clone(self._Windows) do
		pcall(function()
			W:Destroy()
		end)
	end

	for _, G in self._Guis do
		pcall(function()
			G:Destroy()
		end)
	end

	self._Windows = {}
	self._Guis = {}
	self.Flags = {}

	NotifyHolder = nil
	NotifyShown = {}
end

local SynTable = typeof(syn) == "table" and syn or {}
local GetIdentity = PickFn(
	rawget(env, "getthreadidentity") or getthreadidentity,
	rawget(env, "get_thread_identity"),
	rawget(env, "getidentity"),
	rawget(env, "getthreadcontext") or getthreadcontext,
	rawget(env, "get_thread_context"),
	SynTable.get_thread_identity,
	SynTable.get_thread_context
)

local SetIdentity = PickFn(
	rawget(env, "setthreadidentity") or setthreadidentity,
	rawget(env, "set_thread_identity"),
	rawget(env, "setidentity"),
	rawget(env, "setthreadcontext") or setthreadcontext,
	rawget(env, "set_thread_context"),
	SynTable.set_thread_identity,
	SynTable.set_thread_context
)

local LibIdentity = nil

if GetIdentity then
	local Ok, Id = pcall(GetIdentity)

	if Ok and type(Id) == "number" then
		LibIdentity = Id
	end
end

local RelayJobs, RelayId = {}, 0
local Relay = Instance.new("BindableFunction")

Relay.OnInvoke = function(Id)
	local Job = RelayJobs[Id]

	RelayJobs[Id] = nil

	if Job then
		Job()
	end
end

local function IsCapabilityError(Err)
	Err = tostring(Err)

	for _, Msg in { "lacking capability", "cannot access", "lacking permission", "current identity" } do
		if Err:find(Msg, 1, true) then
			return true
		end
	end

	return false
end

local function Elevated(Fn)
	return function(...)
		local FirstError

		if SetIdentity and LibIdentity and GetIdentity then
			local IdOk, Current = pcall(GetIdentity)

			if IdOk and type(Current) == "number" and Current ~= LibIdentity then
				local Raised = pcall(SetIdentity, LibIdentity)
				local Res = table.pack(pcall(Fn, ...))

				if Raised then
					pcall(SetIdentity, Current)
				end

				if Res[1] then
					return table.unpack(Res, 2, Res.N)
				end

				if not IsCapabilityError(Res[2]) then
					error(Res[2], 0)
				end

				FirstError = Res[2]
			end
		end

		if not FirstError then
			local Res = table.pack(pcall(Fn, ...))

			if Res[1] then
				return table.unpack(Res, 2, Res.N)
			end

			if not IsCapabilityError(Res[2]) then
				error(Res[2], 0)
			end

			FirstError = Res[2]
		end

		local Args = table.pack(...)
		local Out

		RelayId += 1

		local Id = RelayId

		RelayJobs[Id] = function()
			Out = table.pack(pcall(Fn, table.unpack(Args, 1, Args.N)))
		end

		local Invoked = pcall(function()
			Relay:Invoke(Id)
		end)

		RelayJobs[Id] = nil

		if not Invoked or not Out then
			error(FirstError, 0)
		end

		if Out[1] then
			return table.unpack(Out, 2, Out.N)
		end

		error(Out[2], 0)
	end
end

local Guarded = setmetatable({}, { __mode = "k" })
local function Guard(Obj)
	if type(Obj) ~= "table" or Guarded[Obj] then
		return Obj
	end

	Guarded[Obj] = true

	for K, V in Obj do
		if type(K) == "string" and type(V) == "function" and K:sub(1, 1) ~= "_" then
			Obj[K] = Elevated(V)
		end
	end

	return Obj
end

local function GuardMethods(Tbl)
	for K, V in Tbl do
		if type(K) == "string" and type(V) == "function" and K:sub(1, 1) ~= "_" then
			local Call = Elevated(V)

			Tbl[K] = function(...)
				local Res = table.pack(Call(...))

				Guard(Res[1])

				return table.unpack(Res, 1, Res.N)
			end
		end
	end
end

GuardMethods(Elements)
GuardMethods(Tab)
GuardMethods(Window)
GuardMethods(Ssamachi)

return Ssamachi
