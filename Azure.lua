local library = {}
local Objects = {BackgroundColor = {}, AccentColor = {}, TextColor = {}, GrayContrastColor = {}, DarkContrastColor = {}, ToggleColor = {}, KnobColor = {}, BorderColor = {}, SubColor = {}, LabelColor = {}, TrackStroke = {}}
local ToggleObjects = {}
local ObjectsSearch = {}
local Highlighted = {}
local showsearch = true
--["http://www.roblox.com/asset/?id=5865572413","http://www.roblox.com/asset/?id=5865316406","http://www.roblox.com/asset/?id=5868605950","http://www.roblox.com/asset/?id=6021404469","http://www.roblox.com/asset/?id=5054982349","http://www.roblox.com/asset/?id=5118428654","rbxassetid://4695575676","http://www.roblox.com/asset/?id=5674514673","rbxassetid://5113592272","rbxassetid://5113600420"]

local Themes = {
	BackgroundColor = Color3.fromRGB(46, 52, 64),
	GrayContrastColor = Color3.fromRGB(36, 41, 51),
	AccentColor = Color3.fromRGB(51, 57, 71),
	DarkContrastColor = Color3.fromRGB(36, 41, 51),
	TextColor = Color3.fromRGB(255, 255, 255),
	ToggleColor = Color3.fromRGB(136, 192, 208),
	KnobColor = Color3.fromRGB(236, 239, 244),
	BorderColor = Color3.fromRGB(61, 68, 85),
	SubColor = Color3.fromRGB(255, 255, 255),
	LabelColor = Color3.fromRGB(255, 255, 255),
}

local ts = game:GetService("TweenService")
local uis = game:GetService("UserInputService")
local mouse = game:GetService("Players").LocalPlayer:GetMouse()
local rs = game:GetService("RunService")
local txts = game:GetService("TextService")
local playergui = game:GetService("Players").LocalPlayer.PlayerGui
local categoryopacity,categorytopacity = 0,0
local textcolorsave = Color3.fromRGB(255,255,255)

-- easing defaults
local quad = Enum.EasingStyle.Quad
local OUT = Enum.EasingDirection.Out

-- helpers
local Refreshers = {}
local Searchables = {}
local rowCounter = 0

-- register
local function register(row, label, sec)
	rowCounter = rowCounter + 1
	row.LayoutOrder = rowCounter
	table.insert(Searchables, {row = row, label = tostring(label), sec = sec})
end

-- decorate
local function decorate(inst, radius, stroke)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	-- fill
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		inst.Image = ""
		local function sync()
			inst.BackgroundColor3 = inst.ImageColor3
			inst.BackgroundTransparency = inst.ImageTransparency
		end
		sync()
		inst:GetPropertyChangedSignal("ImageColor3"):Connect(sync)
		inst:GetPropertyChangedSignal("ImageTransparency"):Connect(sync)
	end
	if stroke then
		local s = Instance.new("UIStroke")
		s.Thickness = 1
		s.Color = Themes.BorderColor
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = inst
		table.insert(Objects.BorderColor, s)
		return s
	end
end

local function brighten(c, k)
	return Color3.new(math.min(c.R * k, 1), math.min(c.G * k, 1), math.min(c.B * k, 1))
end

-- hover brighten
local function hoverBrighten(btn)
	btn.MouseEnter:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1, quad, OUT), {ImageColor3 = brighten(Themes.AccentColor, 1.18)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1, quad, OUT), {ImageColor3 = Themes.AccentColor}):Play()
	end)
end

-- hover tint
local function hoverTint(btn)
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = Color3.fromRGB(128, 140, 170)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = btn
	btn.MouseEnter:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1, quad, OUT), {BackgroundTransparency = 0.84}):Play()
	end)
	btn.MouseLeave:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1, quad, OUT), {BackgroundTransparency = 1}):Play()
	end)
end

-- pointer
local pointerPos = Vector2.new(0, 0)
local pointerTouch = false
local function pointerX() return pointerTouch and pointerPos.X or mouse.X end
local function pointerY() return pointerTouch and pointerPos.Y or mouse.Y end
local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
uis.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		pointerTouch = true
		pointerPos = Vector2.new(i.Position.X, i.Position.Y)
	elseif i.UserInputType == Enum.UserInputType.MouseButton1 then
		pointerTouch = false
	end
end)
uis.InputChanged:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		pointerTouch = true
		pointerPos = Vector2.new(i.Position.X, i.Position.Y)
	elseif i.UserInputType == Enum.UserInputType.MouseMovement then
		pointerTouch = false
	end
end)
library.mobile = uis.TouchEnabled

function library.create(what, propri)
	local instance = Instance.new(what)

	for i, v in next, propri do
		if instance[i] and propri ~= "Parent" then
			instance[i] = v
		end
	end

	return instance
end

function library.initiate(setting)

	if game:GetService("CoreGui"):FindFirstChild("Azure") then
		game:GetService("CoreGui").Azure:Destroy()
	end

	for k in pairs(Searchables) do Searchables[k] = nil end

	local firstcategory = true

	local categoryopendname

	local main = {}

	main.screengui = library.create("ScreenGui" ,{
		Name = "Azure",
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		ResetOnSpawn = false,
	})

	main.notifyframe = library.create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderSizePixel = 0,
		Position = UDim2.new(1, -310, 0, 0),
		Size = UDim2.new(0, 300, 1, -10),
	})

	main.notifylayout = library.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	})

	-- A notification keeps its own header when it has a real one (AutoBuy, Items, Error ...).
	-- Simple ones (Done, Notify, Antler ...) just say Azure.
	local genericTitles = {[""] = true, notify = true, notification = true, antler = true, azure = true, done = true,
		info = true, success = true, complete = true, completed = true, ok = true, message = true}
	function main.pickTitle(title)
		if title == nil then return nil end
		title = tostring(title)
		if genericTitles[title:lower()] then return nil end
		return title
	end

	function main.notify(NotificationType, NotificationText, Duration, CallBack, Options)

		Options = Options or {}

		local Notifications = main.notifyframe:GetChildren()
		if #Notifications >= 6 then
			ts:Create(Notifications[2], TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(0, 300, 0, 0)}):Play()
			wait(.09)
			Notifications[2]:Destroy()
		end
		local returnwhat = false

		NotificationText = tostring(NotificationText)
		local textSize = txts:GetTextSize(NotificationText, 13, Enum.Font.Gotham, Vector2.new(270, 1000))
		local height = 8 + 16 + 2 + textSize.Y + 8 + 2 + (Options.Progress and 12 or 0)

		local NotificationTemplate = Instance.new(CallBack and "ImageButton" or "ImageLabel")
		NotificationTemplate.Name = "NotificationTemplate"
		NotificationTemplate.BackgroundTransparency = 1
		NotificationTemplate.BorderSizePixel = 0
		NotificationTemplate.ClipsDescendants = true
		NotificationTemplate.Size = UDim2.new(0, 300, 0, 0)
		-- notification fill
		NotificationTemplate.Image = ""
		NotificationTemplate.BackgroundColor3 = Themes.BackgroundColor
		NotificationTemplate.BackgroundTransparency = 0

		local nCorner = Instance.new("UICorner")
		nCorner.CornerRadius = UDim.new(0, 9)
		nCorner.Parent = NotificationTemplate
		local nStroke = Instance.new("UIStroke")
		nStroke.Color = Themes.BorderColor
		nStroke.Thickness = 1
		nStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		nStroke.Parent = NotificationTemplate

		if CallBack then
			NotificationTemplate.AutoButtonColor = false
			NotificationTemplate.MouseEnter:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.1, quad, OUT), {BackgroundColor3 = brighten(Themes.BackgroundColor, 1.18)}):Play()
			end)
			NotificationTemplate.MouseLeave:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.1, quad, OUT), {BackgroundColor3 = Themes.BackgroundColor}):Play()
			end)
			NotificationTemplate.MouseButton1Click:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(0, 300, 0, 0)}):Play()
				wait(.09)
				NotificationTemplate:Destroy()
				if CallBack then
					CallBack(true)
				end
				returnwhat = true
			end)
		end

		-- header: every notification says Azure
		local Title = Instance.new("TextLabel")
		Title.Name = "Title"
		Title.BackgroundTransparency = 1
		Title.Position = UDim2.new(0, 15, 0, 8)
		Title.Size = UDim2.new(1, -27, 0, 16)
		Title.Font = Enum.Font.GothamBold
		Title.Text = Options.Title and tostring(Options.Title) or "Azure"
		Title.TextColor3 = Themes.TextColor
		Title.TextSize = 13
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.Parent = NotificationTemplate

		local Text = Instance.new("TextLabel")
		Text.Name = "Text"
		Text.BackgroundTransparency = 1
		Text.Position = UDim2.new(0, 15, 0, 26)
		Text.Size = UDim2.new(1, -27, 0, textSize.Y)
		Text.Font = Enum.Font.Gotham
		Text.Text = NotificationText
		Text.TextColor3 = Themes.TextColor
		Text.TextSize = 13
		Text.TextWrapped = true
		Text.TextXAlignment = Enum.TextXAlignment.Left
		Text.TextYAlignment = Enum.TextYAlignment.Top
		Text.Parent = NotificationTemplate

		-- progress
		local handle
		local fill
		if Options.Progress then
			local track = Instance.new("Frame")
			track.Name = "ProgressTrack"
			track.BackgroundColor3 = Themes.DarkContrastColor
			track.BorderSizePixel = 0
			track.Position = UDim2.new(0, 15, 1, -14)
			track.Size = UDim2.new(1, -30, 0, 4)
			Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
			track.Parent = NotificationTemplate
			fill = Instance.new("Frame")
			fill.Name = "Progress"
			fill.BackgroundColor3 = Themes.ToggleColor
			fill.BorderSizePixel = 0
			fill.Size = UDim2.new(0, 0, 1, 0)
			Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
			fill.Parent = track

			local function close(delayTime)
				task.delay(delayTime or 0, function()
					if NotificationTemplate.Parent then
						ts:Create(NotificationTemplate, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(0, 300, 0, 0)}):Play()
						wait(.09)
						NotificationTemplate:Destroy()
					end
				end)
			end
			handle = {}
			function handle:SetProgress(p)
				p = math.clamp(p, 0, 1)
				ts:Create(fill, TweenInfo.new(0.12, quad, OUT), {Size = UDim2.new(p, 0, 1, 0)}):Play()
				if p >= 1 then
					close(0.5)
				end
			end
			function handle:SetText(t)
				Text.Text = tostring(t)
			end
			-- final message
			function handle:Finish(t, hold, full)
				Text.Text = tostring(t)
				if full then
					ts:Create(fill, TweenInfo.new(0.12, quad, OUT), {Size = UDim2.new(1, 0, 1, 0)}):Play()
				end
				close(hold or 3)
			end
			function handle:Close()
				close(0)
			end
		end

		NotificationTemplate.Name = #Notifications + 1
		NotificationTemplate.Parent = main.notifyframe
		ts:Create(NotificationTemplate, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, height)}):Play()
		if not Options.Progress then
		spawn(function()
			delay((Duration or 4), function()
				if not returnwhat then
					if CallBack then
						CallBack(false)
					end
				end
				ts:Create(NotificationTemplate, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(0, 300, 0, 0)}):Play()
				wait(.09)
				NotificationTemplate:Destroy()
			end)
		end)
		end
		return handle
	end

	main.mainframe = library.create("ImageLabel", {
		Name = "MainFrame",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		AnchorPoint = Vector2.new(0,0),
		Position = UDim2.new(0.367, 0,0.303, 0),
		Image = "rbxassetid://3570695787",
		ImageColor3 = Themes.BackgroundColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.10,
	})
	table.insert(Objects.BackgroundColor, main.mainframe)
	decorate(main.mainframe, 6, true)

	-- backdrop
	main.art = Instance.new("Frame")
	main.art.Name = "BackdropArt"
	main.art.BackgroundTransparency = 1
	main.art.BorderSizePixel = 0
	main.art.Size = UDim2.new(1, 0, 1, 0)
	main.art.ClipsDescendants = true
	main.art.Visible = false
	local artCorner = Instance.new("UICorner")
	artCorner.CornerRadius = UDim.new(0, 6)
	artCorner.Parent = main.art
	main.art.Parent = main.mainframe

	-- art frame
	main.artShapes = Instance.new("Frame")
	main.artShapes.Name = "ArtShapes"
	main.artShapes.BackgroundTransparency = 1
	main.artShapes.BorderSizePixel = 0
	main.artShapes.Position = UDim2.new(0, 2, 0, 2)
	main.artShapes.Size = UDim2.new(1, -4, 1, -4)
	main.artShapes.ClipsDescendants = true

	library.ArtObjects = {root = main.art, presets = {Streaks = {}, Gradient = {}, Silk = {}, Satin = {}, Flow = {}, Layers = {}, Blush = {}, Pastel = {}}}
	local P = library.ArtObjects.presets

	local function mk(px, py, size, rot)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(px, 0, py, 0)
		f.Size = size
		f.Rotation = rot or 0
		f.BorderSizePixel = 0
		f.BackgroundTransparency = 1
		f.Visible = false
		-- base layers
		f.Parent = (size == UDim2.new(1, 0, 1, 0)) and main.art or main.artShapes
		return f
	end

	local function round(f)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
	end

	-- shape
	local function addShape(preset, f, ci, t)
		round(f)
		table.insert(P[preset], {kind = "bg", f = f, ci = ci, t = t})
	end

	-- streak
	local function addStreak(preset, x, y, w, h, rot, t, ci)
		local f = mk(x, y, UDim2.new(w, 0, 0, h), rot)
		f.BackgroundTransparency = 0
		round(f)
		local g = Instance.new("UIGradient")
		g.Parent = f
		table.insert(P[preset], {kind = "streak", f = f, g = g, ci = ci, t = t})
	end

	-- glow
	local function addGlow(preset, x, y, w, h, ci)
		addShape(preset, mk(x, y, UDim2.new(0, w, 0, h)), ci, 0.9)
		addShape(preset, mk(x, y, UDim2.new(0, w * 0.7, 0, h * 0.7)), ci, 0.86)
		addShape(preset, mk(x, y, UDim2.new(0, w * 0.43, 0, h * 0.43)), ci, 0.8)
	end

	-- blob
	local function addBlob(preset, x, y, size, ci)
		local layers = {{1, 0.94}, {0.8, 0.91}, {0.6, 0.87}, {0.42, 0.82}, {0.26, 0.75}}
		for _, l in ipairs(layers) do
			addShape(preset, mk(x, y, UDim2.new(0, size * l[1], 0, size * l[1])), ci, l[2])
		end
	end

	-- ring
	local function addWave(preset, x, y, w, h, rot, t, ci, thick)
		local f = mk(x, y, UDim2.new(w, 0, h, 0), rot)
		round(f)
		local st = Instance.new("UIStroke")
		st.Thickness = thick or 2
		st.Parent = f
		table.insert(P[preset], {kind = "stroke", f = f, st = st, ci = ci, t = t})
	end

	-- streaks
	addGlow("Streaks", 0.1, 0.06, 300, 130, 2)
	addGlow("Streaks", 0.9, 0.97, 320, 120, 2)
	addStreak("Streaks", 0.3, 0.12, 1.1, 46, -4, 0.72, 1)
	addStreak("Streaks", 0.55, 0.27, 1.2, 24, 3, 0.66, 1)
	addStreak("Streaks", 0.4, 0.41, 1.0, 64, -6, 0.78, 1)
	addStreak("Streaks", 0.65, 0.57, 1.2, 30, 5, 0.68, 1)
	addStreak("Streaks", 0.35, 0.71, 1.1, 52, -3, 0.74, 1)
	addStreak("Streaks", 0.6, 0.85, 1.2, 36, 4, 0.68, 1)
	addStreak("Streaks", 0.5, 0.97, 1.0, 70, -2, 0.72, 1)
	addStreak("Streaks", 0.5, 0.34, 1.3, 3, -5, 0.5, 1)
	addStreak("Streaks", 0.45, 0.64, 1.2, 2, 4, 0.54, 1)
	addStreak("Streaks", 0.55, 0.79, 1.3, 3, -3, 0.5, 1)

	local function addBand(preset, x, y, w, h, rot, t, ci, fade)
		local f = mk(x, y, UDim2.new(w, 0, h, 0), rot)
		f.BackgroundTransparency = 0
		round(f)
		local g = Instance.new("UIGradient")
		g.Rotation = fade or 90
		g.Parent = f
		table.insert(P[preset], {kind = "band", f = f, g = g, ci = ci, t = t})
	end
	local function addFlow(preset, x, y, w, h, rot, t, ci, ci2, ang, spread, fade)
		-- sweep
		local layers = 8
		local layerT = t ^ (1 / layers)
		for i = 1, layers do
			local k = 1 - (i - 1) / (layers - 1) * (spread or 0.28)
			local f = mk(x, y, UDim2.new(w * k, 0, h * k, 0), rot)
			f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			f.BackgroundTransparency = 0
			round(f)
			local g = Instance.new("UIGradient")
			g.Rotation = ang or 45
			g.Parent = f
			table.insert(P[preset], {kind = "flow", f = f, g = g, ci = ci, ci2 = ci2, t = layerT, fade = fade})
		end
	end

	-- gradient
	local gf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	gf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	gf.BackgroundTransparency = 0
	local gg = Instance.new("UIGradient")
	gg.Parent = gf
	table.insert(P.Gradient, {kind = "grad", f = gf, g = gg, t = 0.45})
	addShape("Gradient", mk(0.66, 0.55, UDim2.new(1.3, 0, 1.2, 0), -28), 2, 0.55)
	addShape("Gradient", mk(0.15, 1.0, UDim2.new(1.0, 0, 0.7, 0), 14), 3, 0.68)
	addShape("Gradient", mk(0.0, 0.2, UDim2.new(0.55, 0, 1.0, 0), 8), 1, 0.7)

	-- silk
	local silkIds = {
		glow = "135484994529049",
		ribbon = "129705836791683",
		sparkles = "133155852931099",
	}
	local slf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	slf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	slf.BackgroundTransparency = 0
	local slg = Instance.new("UIGradient")
	slg.Parent = slf
	table.insert(P.Silk, {kind = "grad", f = slf, g = slg, t = 0.10})
	local function addSilkImage(id, t, ci, ci2, ang)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, 0, 1, 0) -- image size
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Image = "rbxassetid://" .. id
		f.ScaleType = Enum.ScaleType.Stretch
		f.ImageColor3 = Color3.fromRGB(255, 255, 255)
		f.Visible = false
		f.Parent = main.art
		local g = Instance.new("UIGradient")
		g.Rotation = ang
		g.Parent = f
		table.insert(P.Silk, {kind = "img", f = f, g = g, ci = ci, ci2 = ci2, t = t})
	end
	addSilkImage(silkIds.glow, 0.75, 0, 3, 0) -- glow
	addSilkImage(silkIds.ribbon, 0.15, 0, 3, 0) -- ribbon
	addSilkImage(silkIds.sparkles, 0.25, 0, 0, 0) -- sparkles

	-- satin
	local satinId = "93685287236120"
	local stf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	stf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	stf.BackgroundTransparency = 0
	local stg = Instance.new("UIGradient")
	stg.Parent = stf
	table.insert(P.Satin, {kind = "grad", f = stf, g = stg, t = 0.10})
	local satin = Instance.new("ImageLabel")
	satin.AnchorPoint = Vector2.new(0.5, 0.5)
	satin.Position = UDim2.new(0.5, 0, 0.5, 0)
	satin.Size = UDim2.new(1, 0, 1, 0) -- image size
	satin.BackgroundTransparency = 1
	satin.BorderSizePixel = 0
	satin.Image = "rbxassetid://" .. satinId
	satin.ScaleType = Enum.ScaleType.Stretch
	satin.ImageColor3 = Color3.fromRGB(255, 255, 255)
	satin.Visible = false
	satin.Parent = main.art
	local satinGrad = Instance.new("UIGradient")
	satinGrad.Parent = satin
	table.insert(P.Satin, {kind = "img", f = satin, g = satinGrad, ci = 0, ci2 = 0, t = 0.05})

	-- flow
	local ff = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	ff.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ff.BackgroundTransparency = 0
	local fg = Instance.new("UIGradient")
	fg.Parent = ff
	table.insert(P.Flow, {kind = "grad", f = ff, g = fg, t = 0.35})
	-- flow shapes
	addFlow("Flow", 0.02, 0.00, 0.45, 0.74, 0, 0.45, 0, 1, 45, 0.02, 0.8) -- top left
	addFlow("Flow", 0.26, 0.22, 0.73, 0.43, 42, 0.72, 0, 1, 60, 0.02, 0.8) -- lobe
	addFlow("Flow", 0.85, -0.10, 0.80, 1.30, 0, 0.50, 0, 2, 30, 0.02, 0.8) -- top right
	addFlow("Flow", 0.95, 0.00, 0.52, 0.85, 0, 0.72, 0, 2, 30, 0.02, 0.8) -- top right inner
	addFlow("Flow", 0.05, 1.25, 0.73, 1.18, 0, 0.45, 0, 1, 30, 0.02, 0.8) -- bottom left
	addFlow("Flow", 0.95, 1.12, 0.77, 1.25, 0, 0.52, 3, 2, 60, 0.02, 0.8) -- bottom right

	-- layers
	local layerIds = {
		topleft = "81056264222655",
		scurve = "133085707271085",
		topright = "89835062105433",
		midright = "134064468922163",
		hill = "140298986804302",
		swell = "115492393881645",
	}
	local lyf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	lyf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	lyf.BackgroundTransparency = 0
	local lyg = Instance.new("UIGradient")
	lyg.Parent = lyf
	table.insert(P.Layers, {kind = "grad", f = lyf, g = lyg, t = 0.35})
	local function addImage(id, t, ci, ci2, ang)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, 0, 1, 0) -- image size
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Image = "rbxassetid://" .. id
		f.ScaleType = Enum.ScaleType.Stretch
		f.ImageColor3 = Color3.fromRGB(255, 255, 255)
		f.Visible = false
		f.Parent = main.art
		local g = Instance.new("UIGradient")
		g.Rotation = ang
		g.Parent = f
		table.insert(P.Layers, {kind = "img", f = f, g = g, ci = ci, ci2 = ci2, t = t})
	end
	addImage(layerIds.topleft, 0.60, 0, 1, 45) -- top left
	addImage(layerIds.scurve, 0.78, 2, 1, 60) -- S curve
	addImage(layerIds.topright, 0.70, 0, 2, 30) -- top right
	addImage(layerIds.midright, 0.70, 2, 1, 45) -- mid right
	addImage(layerIds.hill, 0.50, 0, 1, 30) -- bottom left
	addImage(layerIds.swell, 0.50, 3, 2, 60) -- bottom right

	-- blush
	local blushIds = {
		wave = "98897948829945",
		highlight = "112391703628162",
	}
	local bhf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	bhf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bhf.BackgroundTransparency = 0
	local bhg = Instance.new("UIGradient")
	bhg.Parent = bhf
	table.insert(P.Blush, {kind = "grad2", f = bhf, g = bhg, t = 0})
	local function addBlushImage(id, ci)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, 0, 1, 0) -- image size
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Image = "rbxassetid://" .. id
		f.ScaleType = Enum.ScaleType.Stretch
		f.ImageColor3 = Color3.fromRGB(255, 255, 255)
		f.Visible = false
		f.Parent = main.art
		local g = Instance.new("UIGradient")
		g.Parent = f
		table.insert(P.Blush, {kind = "img", f = f, g = g, ci = ci, ci2 = ci, t = 0})
	end
	addBlushImage(blushIds.wave, 3) -- wave
	addBlushImage(blushIds.highlight, 0) -- highlight

	-- pastel
	local pastelIds = {
		lavender = "112212287557691",
		blue = "136856193947792",
		paleblue = "111806944719107",
		white = "96710287136986",
	}
	local psf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	psf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	psf.BackgroundTransparency = 0
	table.insert(P.Pastel, {kind = "bg", ci = 1, f = psf, t = 0})
	local function addPastelImage(id, ci, lighten)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, 0, 1, 0) -- image size
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Image = "rbxassetid://" .. id
		f.ScaleType = Enum.ScaleType.Stretch
		f.ImageColor3 = Color3.fromRGB(255, 255, 255)
		f.Visible = false
		f.Parent = main.art
		local g = Instance.new("UIGradient")
		g.Parent = f
		table.insert(P.Pastel, {kind = "img", f = f, g = g, ci = ci, ci2 = ci, t = 0, lighten = lighten})
	end
	addPastelImage(pastelIds.lavender, 2) -- lavender
	addPastelImage(pastelIds.blue, 3) -- blue
	addPastelImage(pastelIds.paleblue, 3, 0.62) -- pale blue
	addPastelImage(pastelIds.white, 0) -- white

	-- corners
	for _, layer in ipairs(main.art:GetChildren()) do
		if (layer:IsA("Frame") or layer:IsA("ImageLabel")) and not layer:FindFirstChildOfClass("UICorner") and layer.Size == UDim2.new(1, 0, 1, 0) then
			local lc = Instance.new("UICorner")
			lc.CornerRadius = UDim.new(0, 6)
			lc.Parent = layer
		end
	end
	main.artShapes.Parent = main.art

	if setting.default then
		main.mainframe.Size = setting.default
	else
		main.mainframe.Size = UDim2.new(0, 572, 0, 353)
	end

	-- window size
	main.mainframe.AnchorPoint = Vector2.new(0.5, 0.5)
	main.mainframe.Position = UDim2.new(0.5, 0, 0.5, 0)

	main.backshadow = library.create("ImageLabel", {
		Name = "RoundShadow",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, -45, 0, -33),
		Size = UDim2.new(1, 90, 1, 90),
		ZIndex = 0,
		Image = "http://www.roblox.com/asset/?id=5865572413",
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(50, 50, 50, 50),
	})

	main.navbar = library.create("ImageLabel", {
		Name = "TopNavBar",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 0, 38),
		Image = "http://www.roblox.com/asset/?id=5865316406",
		ImageColor3 = Themes.DarkContrastColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.10,
	})
	main.navbar.ClipsDescendants = true
	table.insert(Objects.DarkContrastColor, main.navbar)
	decorate(main.navbar, 6)

	local function hasi(v, p)
		local x = v[p]
	end
	local function has(v, p)
		return pcall(function()
			hasi(v, p)
		end)
	end

	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local delta = input.Position - dragStart
		main.mainframe:TweenPosition(UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y), 'Out', 'Quad', 0.06, true)
	end

	main.navbar.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			dragStart = input.Position
			startPos = main.mainframe.Position
			repeat
				wait()
			until input.UserInputState == Enum.UserInputState.End
			dragging = false
		end
	end)

	main.navbar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	uis.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)

	main.logo = library.create("TextLabel", {
		Name = "Logo",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0, 200, 0, 38),
		Font = Enum.Font.GothamBold,
		Text = "Azure",
		TextColor3 = Themes.TextColor,
		TextSize = 20.000,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	table.insert(Objects.TextColor, main.logo)

	main.categorybutton = library.create("ImageButton", {
		Name = "Button",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.new(1, -37, 0, 5),
		Size = UDim2.new(0, 32, 0, 28),
		ZIndex = 2,
	})

	main.categorybuttonframe = library.create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 14),
		Size = UDim2.new(0, 32, 0, 28),
	})
	main.categorybuttonframe.ClipsDescendants = true

	main.categorybuttonimagefirst = library.create("ImageLabel", {
		Name = "first",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 8),
		Size = UDim2.new(0, 20, 0, 3),
		Image = "rbxassetid://3570695787",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.050,
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.categorybuttonimagefirst)

	main.categorybuttonimagesecond = library.create("ImageLabel", {
		Name = "second",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 14),
		Size = UDim2.new(0, 20, 0, 3),
		Image = "rbxassetid://3570695787",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.050,
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.categorybuttonimagesecond)

	main.categorybuttonimagethird = library.create("ImageLabel", {
		Name = "third",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 20),
		Size = UDim2.new(0, 20, 0, 3),
		Image = "rbxassetid://3570695787",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.050,
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.categorybuttonimagethird)

	main.closebuttonmark = library.create("ImageLabel", {
		Name = "CloseMark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0.366666704, 0, 0.464285702, 0),
		Size = UDim2.new(0, 0, 0, 0),
		Image = "http://www.roblox.com/asset/?id=5868605950",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.closebuttonmark)

	main.searchbutton = library.create("ImageButton", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(1, -69, 0, 5),
		Size = UDim2.new(0, 32, 0, 28),
		AutoButtonColor = false,
		ImageTransparency = 1,
	})

	if setting.resize then

		local min = setting.min or UDim2.new(0, 380, 0, 260)
		local max = setting.max or UDim2.new(0, 800, 0, 520)

		-- handle
		main.resizablebutton = library.create("Frame", {
			Name = "Resizable",
			Size = UDim2.new(0, 32, 0, 32),
			Position = UDim2.new(1, 0, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 99,
			Active = true,
		})
		local glow = Instance.new("ImageLabel")
		glow.Name = "Glow"
		glow.Size = UDim2.new(0, 96, 0, 96)
		glow.BackgroundTransparency = 1
		glow.Image = "rbxassetid://120997033468887"
		glow.Position = UDim2.new(0.5, -16, 0.5, -16)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.ImageTransparency = 0.8
		glow.ZIndex = 99
		glow.Parent = main.resizablebutton
		main.resizablebutton.Parent = main.mainframe

		-- blocker
		local blocker = Instance.new("Frame")
		blocker.Name = "ResizeBlocker"
		blocker.BackgroundTransparency = 1
		blocker.BorderSizePixel = 0
		blocker.Size = UDim2.new(1, 0, 1, 0)
		blocker.ZIndex = 98
		blocker.Active = false
		blocker.Parent = main.mainframe

		-- drag
		local resizing = false
		local startSize
		local startPointer
		local function fade(t, d)
			ts:Create(glow, TweenInfo.new(d), {ImageTransparency = t}):Play()
		end

		main.resizablebutton.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				blocker.Active = true
				startSize = main.mainframe.Size
				startPointer = input.Position
				fade(0.35, 0.1)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						blocker.Active = false
						fade(0.8, 0.17)
					end
				end)
			end
		end)

		uis.InputChanged:Connect(function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - startPointer
				local size = UDim2.new(
					0, math.clamp(startSize.X.Offset + d.X, min.X.Offset, max.X.Offset),
					0, math.clamp(startSize.Y.Offset + d.Y, min.Y.Offset, max.Y.Offset)
				)
				ts:Create(main.mainframe, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = size}):Play()
			end
		end)

		-- hover
		main.resizablebutton.MouseEnter:Connect(function()
			if not resizing then
				fade(0.35, 0.1)
			end
		end)
		main.resizablebutton.MouseLeave:Connect(function()
			if not resizing then
				fade(0.8, 0.17)
			end
		end)

	end

	main.categoryhandler = library.create("ImageLabel", {
		Name = "CategoryHandler",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 0, 0, 38),
		Size = UDim2.new(1, 0, 1, -38),
		ImageTransparency = 1.000,
	})

	main.categoryhandlerscrolling = library.create("ScrollingFrame", {
		Name = "CategoryHandlerScrolling",
		Active = true,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	})

	main.categoryhandlerlayout = library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})

	-- row padding
	main.categoryhandlerpadding = library.create("UIPadding", {
		PaddingTop = UDim.new(0,7),
		PaddingBottom = UDim.new(0,7),
		PaddingLeft = UDim.new(0,7),
		PaddingRight = UDim.new(0,7),
	})
	main.categoryhandlerinnerpadding = library.create("UIPadding", {
		PaddingTop = UDim.new(0,2),
		PaddingBottom = UDim.new(0,2),
		PaddingLeft = UDim.new(0,2),
		PaddingRight = UDim.new(0,2),
	})

	main.categories = library.create("ImageLabel", {
		Name = "Categories",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 0, 0, 38),
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1.000,
	})

	main.closebuttonmarksearch = library.create("ImageLabel", {
		Name = "CloseMark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0.366666704, 0, 0.464285702, 0),
		Size = UDim2.new(0, 0, 0, 0),
		Image = "http://www.roblox.com/asset/?id=5868605950",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.closebuttonmarksearch)

	main.searchicon = library.create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 24, 0, 24),
		Image = "http://www.roblox.com/asset/?id=6021404469",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.searchicon)

	main.searchbox = library.create("TextBox", {
		Name = "SearchBox",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, -38),
		Size = UDim2.new(1, -82, 1, 0),
		PlaceholderColor3 = Color3.fromRGB(154, 165, 184),
		PlaceholderText = "Search...",
		ClearTextOnFocus = false,
		Text = "",
		TextColor3 = Themes.TextColor,
		TextSize = 14.000,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	table.insert(Objects.TextColor, main.searchbox)

	main.searchscrollingback = library.create("ImageLabel", {
		Name = "SearchScrollingBack",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 0, 0, 38),
		Size = UDim2.new(1, 0, 1, -38),
		ImageTransparency = 1.000,
	})

	main.searchscrolling = library.create("ScrollingFrame", {
		Name = "SearchScrolling",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 1, 0),
		Visible = false,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	})

	main.searchscrollinglayout = library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})

	main.searchscrollingpadding = library.create("UIPadding", {
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
	})

	local showcategories = false
	local searching = false

	hoverTint(main.categorybutton)
	hoverTint(main.searchbutton)

	-- search results
	main.searchresults = library.create("ImageLabel", {
		Name = "SearchResults",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Image = "rbxassetid://3570695787",
		ImageColor3 = Themes.GrayContrastColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.10,
	})
	table.insert(Objects.GrayContrastColor, main.searchresults)
	decorate(main.searchresults, 10, true)
	library.create("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
	}).Parent = main.searchresults
	library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}).Parent = main.searchresults
	main.searchresults.Parent = main.searchscrolling
	main.searchscrollinglayout.Parent = main.searchscrolling
	main.searchscrollingpadding.Parent = main.searchscrolling

	local function openPane()
		return main.categories[categoryopendname].ScrollingFrame
	end

	-- burger
	local function burgerX(on, instant)
		local ti = TweenInfo.new(instant and 0 or 0.18, quad, OUT)
		local a, b, c = main.categorybuttonimagefirst, main.categorybuttonimagesecond, main.categorybuttonimagethird
		if not on then
			ts:Create(a, ti, {Position = UDim2.new(0, 16, 0, 14), Rotation = 45}):Play()
			ts:Create(b, ti, {ImageTransparency = 1}):Play()
			ts:Create(c, ti, {Position = UDim2.new(0, 16, 0, 14), Rotation = -45}):Play()
		else
			ts:Create(a, ti, {Position = UDim2.new(0, 16, 0, 8), Rotation = 0}):Play()
			ts:Create(b, ti, {ImageTransparency = 0}):Play()
			ts:Create(c, ti, {Position = UDim2.new(0, 16, 0, 20), Rotation = 0}):Play()
		end
	end
	main.burgerX = burgerX

	local searchid = 0

	local function norm(t)
		return (t:gsub("%s", "")):lower()
	end

	local function showOpenPane()
		for _, v in pairs(main.categories:GetChildren()) do
			v.ScrollingFrame.Visible = false
		end
		openPane().Visible = true
	end

	local function runSearch()
		searchid = searchid + 1
		local id = searchid
		local q = norm(main.searchbox.Text)
		local target, pane
		if q ~= "" then
			for _, s in ipairs(Searchables) do
				if s.row.Parent and norm(s.label):find(q, 1, true) then
					local p = s.sec and s.sec.Parent
					if p and p:IsA("ScrollingFrame") then
						target, pane = s.row, p
						break
					end
				end
			end
		end
		if not pane then
			showOpenPane()
			return
		end
		for _, v in pairs(main.categories:GetChildren()) do
			v.ScrollingFrame.Visible = false
		end
		pane.Visible = true
		rs.Heartbeat:Wait()
		if id ~= searchid then
			return
		end
		local y = target.AbsolutePosition.Y - pane.AbsolutePosition.Y + pane.CanvasPosition.Y - 8
		ts:Create(pane, TweenInfo.new(0.25, quad, OUT), {CanvasPosition = Vector2.new(0, math.max(0, y))}):Play()
	end

	local function toggleSearch()
		searching = not searching
		showsearch = not searching
		if searching then
			main.logo.Visible = false
			main.searchbox.Position = UDim2.new(0, 12, 0, 0)
			burgerX(false)
			if showcategories then
				showcategories = false
				main.categoryhandlerscrolling.Visible = false
				showOpenPane()
			end
			main.searchbox.Text = ""
			main.searchbox:CaptureFocus()
		else
			searchid = searchid + 1
			main.searchbox.Position = UDim2.new(0, 12, 0, -38)
			main.searchbox.Text = ""
			main.logo.Visible = true
			burgerX(true)
			showOpenPane()
		end
	end

	main.searchbox:GetPropertyChangedSignal("Text"):Connect(function()
		if searching then
			runSearch()
		end
	end)

	main.searchbutton.MouseButton1Click:Connect(toggleSearch)

	main.categorybutton.MouseButton1Click:Connect(function()
		if searching then
			return toggleSearch()
		end
		showcategories = not showcategories
		if showcategories then
			burgerX(false)
			main.categoryhandlerscrolling.Visible = true
			for i,v in pairs(main.categories:GetChildren()) do
				v.ScrollingFrame.Visible = false
			end

			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15, quad, OUT), {ImageTransparency = categoryopacity}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15, quad, OUT), {TextTransparency = categorytopacity}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15, quad, OUT), {TextTransparency = categorytopacity}):Play()
						wait(.02)
					end
				end
			end
		else
			burgerX(true)
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15, quad, OUT), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15, quad, OUT), {TextTransparency = 1}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15, quad, OUT), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			main.categoryhandlerscrolling.Visible = false
			openPane().Visible = true
		end
	end)

	function main.category(name)

		local category = {}

		local searchpp = false

		category.categorybuttonback = library.create("Frame", {
			Name = name,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Size = UDim2.new(1, 0, 0, 36),
		})

		category.categorybutton = library.create("ImageButton", {
			Name = name,
			ImageTransparency = 1,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Size = UDim2.new(1, 0, 0, 36),
			AutoButtonColor = false,
			Image = "rbxassetid://3570695787",
			ImageColor3 = Themes.AccentColor,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(100, 100, 100, 100),
			SliceScale = 0.09,
		})
		table.insert(Objects.AccentColor, category.categorybutton)
		decorate(category.categorybutton, 9, true)
		hoverBrighten(category.categorybutton)

		category.text = library.create("TextLabel", {
			Name = "Text",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			TextTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 14, 0, 0),
			Size = UDim2.new(1, -44, 1, 0),
			Font = Enum.Font.GothamBold,
			Text = name,
			TextColor3 = Themes.TextColor,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		table.insert(Objects.TextColor, category.text)

		category.chevron = library.create("TextLabel", {
			Name = "Chevron",
			Visible = false,
			BackgroundTransparency = 1.000,
			TextTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -28, 0, 0),
			Size = UDim2.new(0, 14, 1, 0),
			Font = Enum.Font.SourceSansBold,
			Text = "\u{203A}",
			TextColor3 = Themes.SubColor,
			TextSize = 24,
		})
		table.insert(Objects.SubColor, category.chevron)

		category.categorycontainer = library.create("ImageLabel", {
			Name = name.."Container",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, -38),
			ImageTransparency = 1.000,
		})
		category.categorycontainer.ClipsDescendants = true

		category.categoryscrolling = library.create("ScrollingFrame", {
			Visible = false,
			Active = true,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Size = UDim2.new(1, 0, 1, 0),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollBarThickness = 0,
		})

		category.categoryscrollinglayout = library.create("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		})

		category.categoryscrollingpadding = library.create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 9),
			PaddingRight = UDim.new(0, 9),
		})

		category.categorybutton.MouseButton1Click:Connect(function()
			ts:Create(category.categorybutton, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(0, 2, 0, 3)}):Play()
			wait(.09)
			ts:Create(category.categorybutton, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(0, 0, 0, 0)}):Play()
			showcategories = false
			burgerX(true)
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15, quad, OUT), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15, quad, OUT), {TextTransparency = 1}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15, quad, OUT), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			category.categoryscrolling.Visible = true
			main.categoryhandlerscrolling.Visible = false
			categoryopendname = name.."Container"
		end)

		function category.section(name)

			local sections = {}

			sections.section = library.create("ImageLabel", {
				Name = name.."Section",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1.000,
				Size = UDim2.new(1, 0, 0, 0),
				Image = "rbxassetid://3570695787",
				ImageColor3 = Themes.GrayContrastColor,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(100, 100, 100, 100),
				SliceScale = 0.10,
			})
			table.insert(Objects.GrayContrastColor, sections.section)
			decorate(sections.section, 10, true)

			sections.text = library.create("TextLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1.000,
				BorderSizePixel = 0,
				LayoutOrder = -1,
				Size = UDim2.new(1, -4, 0, 19),
				Font = Enum.Font.GothamBold,
				Text = name,
				TextColor3 = Themes.TextColor,
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
			table.insert(Objects.TextColor, sections.text)

			sections.sectionlayout = library.create("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})

			sections.sectionpadding = library.create("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 9),
				PaddingLeft = UDim.new(0, 9),
				PaddingRight = UDim.new(0, 9),
			})

			function sections.button(name, callback, animated)

				local buttons = {}

				buttons.buttonback = library.create("Frame", {
					Name = name.."Button",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(1, 0, 0, 38),
				})

				buttons.button = library.create("ImageButton", {
					Name = name.."Button",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, buttons.button)
				decorate(buttons.button, 9, true)
				hoverBrighten(buttons.button)

				buttons.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -26, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, buttons.text)

				buttons.button.MouseButton1Click:Connect(function()
					if animated ~= false then
						task.spawn(function()
							ts:Create(buttons.button, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(0.96, 0, 0.86, 0)}):Play()
							task.wait(.09)
							ts:Create(buttons.button, TweenInfo.new(0.12, quad, OUT), {Size = UDim2.new(1, 0, 1, 0)}):Play()
						end)
					end

					if callback then
						callback()
					end
				end)

				register(buttons.buttonback, name, sections.section)
				buttons.buttonback.Parent = sections.section
				buttons.button.Parent = buttons.buttonback
				buttons.text.Parent = buttons.button

				return buttons

			end

			function sections.toggle(name, callback, default)

				local toggles = {}

				local toggled = false

				toggles.toggle = library.create("ImageButton", {
					Name = name.."Toggle",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, toggles.toggle)
				decorate(toggles.toggle, 9, true)

				toggles.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -80, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, toggles.text)

				-- track
				toggles.showback = library.create("ImageLabel", {
					Name = "ToggleTrack",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(1, -13, 0.5, 0),
					Size = UDim2.new(0, 40, 0, 22),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.070,
				})

				-- knob
				toggles.show = library.create("ImageLabel", {
					Name = "ToggleKnob",
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 2, 0.5, 0),
					Size = UDim2.new(0, 18, 0, 18),
					Image = "rbxassetid://3570695787",
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.050,
					ImageColor3 = Themes.KnobColor,
				})

				local function render(animate)
					local info = TweenInfo.new(animate and 0.12 or 0, quad, OUT)
					ts:Create(toggles.show, info, {Position = toggled and UDim2.new(0, 20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)}):Play()
					ts:Create(toggles.showback, info, {ImageColor3 = toggled and Themes.ToggleColor or Themes.DarkContrastColor}):Play()
				end

				function toggles.refreshColors()
					toggles.showback.ImageColor3 = toggled and Themes.ToggleColor or Themes.DarkContrastColor
					toggles.show.ImageColor3 = Themes.KnobColor
				end
				table.insert(ToggleObjects, toggles)

				if default then
					toggled = default
					callback(default)
					render(false)
				end

				toggles.toggle.MouseButton1Click:Connect(function()
					toggled = not toggled
					render(true)
					callback(toggled)
				end)

				function toggles:ChangeState(NewState)
					toggled = NewState
					render(true)
					callback(toggled)
				end

				register(toggles.toggle, name, sections.section)
				toggles.toggle.Parent = sections.section
				toggles.text.Parent = toggles.toggle
				toggles.showback.Parent = toggles.toggle
				toggles.show.Parent = toggles.showback

				return toggles

			end

			function sections.slider(name, callback, min, max, default, changablevalue, overmax)

				local sliders = {}

				local Value = 0

				local connection

				sliders.background = library.create("ImageLabel", {
					Name = name.."Slider",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 50),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, sliders.background)
				decorate(sliders.background, 9, true)
				register(sliders.background, name, sections.section)

				sliders.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 13, 0, 6),
					Size = UDim2.new(1, -80, 0, 22),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, sliders.text)

				if not changablevalue then
						sliders.value = library.create("TextLabel", {
							Name = "Value",
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1.000,
							BorderSizePixel = 0,
							Position = UDim2.new(1, -61, 0, 6),
							Size = UDim2.new(0, 48, 0, 22),
							Font = Enum.Font.GothamBold,
							Text = "0",
							TextColor3 = Themes.SubColor,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Right,
						})
						table.insert(Objects.SubColor, sliders.value)
				else
						sliders.value = library.create("TextBox", {
							Name = "Value",
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1.000,
							BorderSizePixel = 0,
							Position = UDim2.new(1, -61, 0, 6),
							Size = UDim2.new(0, 48, 0, 22),
							Font = Enum.Font.GothamBold,
							Text = "0",
							TextColor3 = Themes.SubColor,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Right,
						})
						table.insert(Objects.SubColor, sliders.value)
					sliders.value.FocusLost:Connect(function()
						local typed = tonumber(sliders.value.Text)
						if not typed then
							sliders.value.Text = tostring(Value)
						elseif typed < min then
							-- too low is only fixed once typing is finished, so 20 can be typed with a minimum of 16
							Value = min
							sliders.value.Text = tostring(min)
						end
					end)
					sliders.value:GetPropertyChangedSignal("Text"):Connect(function()
						if not connection then
							local number = tonumber(sliders.value.Text)
							if not tonumber(number) then
								sliders.value.Text = (sliders.value.Text:gsub("%D", ""))
							elseif number < min then
								-- still typing, left alone until the box loses focus
							elseif number > max and not overmax then
								Value = max
								sliders.value.Text = tostring(max)
							elseif number >= max and overmax then
								Value = number
								if Value > 10000 then
									Value = 10000
									sliders.value.Text = "10000"
								end
								if callback then
									callback(number)
								end
								ts:Create(sliders.inner, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(1, 0, 0, 5)}):Play()
								ts:create(sliders.circle, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(1, -7, 0, -4)}):Play()
							elseif number >= min and number <= max then
								Value = number
								if callback then
									callback(number)
								end
								local scale = (number - min) / (max - min)
								ts:Create(sliders.inner, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
								ts:create(sliders.circle, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
							end
						end
					end)
				end

					sliders.slider = library.create("ImageButton", {
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 35),
						Size = UDim2.new(1, -26, 0, 5),
						AutoButtonColor = false,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.DarkContrastColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.025,
					})
					table.insert(Objects.DarkContrastColor, sliders.slider)

					sliders.inner = library.create("ImageLabel", {
						Name = "Inner",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(0, 0, 0, 5),
						Image = "rbxassetid://3570695787",
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.025,
						ImageColor3 = Themes.ToggleColor,
					})
					table.insert(Objects.ToggleColor, sliders.inner)

					sliders.circle = library.create("ImageLabel", {
						Name = "Circle",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						Position = UDim2.new(0, -7, 0, -4),
						Size = UDim2.new(0, 14, 0, 14),
						Image = "rbxassetid://3570695787",
						ScaleType = Enum.ScaleType.Slice,
						ImageColor3 = Themes.KnobColor,
						SliceCenter = Rect.new(100, 100, 100, 100),
					})
					table.insert(Objects.KnobColor, sliders.circle)

				sliders.circletransparency = library.create("ImageLabel", {
					Name = "CircleTrasparency",
						Visible = false,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, 24, 0, 24),
					Image = "rbxassetid://3570695787",
					ImageTransparency = 1,
					ZIndex = 2,
					ImageColor3 = Themes.KnobColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
				})
				table.insert(Objects.KnobColor, sliders.circletransparency)

				sliders.circle.MouseEnter:Connect(function()
					if not connection then
						ts:create(sliders.circletransparency, TweenInfo.new(0.1, quad, OUT), {ImageTransparency = 0.9}):Play()
					end
				end)

				sliders.circle.MouseLeave:Connect(function()
					if not connection then
						ts:create(sliders.circletransparency, TweenInfo.new(0.1, quad, OUT), {ImageTransparency = 1}):Play()
					end
				end)

				if tonumber(default) and not overmax then
					sliders.value.Text = tostring(default)
					if callback then
						callback(default)
					end
					local scale = (default - min) / (max - min)
					ts:Create(sliders.inner, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
					ts:create(sliders.circle, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
				elseif tonumber(default) and overmax then
					sliders.value.Text = tostring(default)
					if callback then
						callback(default)
					end
					local scale
					if tonumber(default) >= max then
						scale = 1
					elseif tonumber(default) < max then
						scale = (default - min) / (max - min)
					end
					ts:Create(sliders.inner, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
					ts:create(sliders.circle, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
				end

				local precise = (min%1 > 0)
				-- hit area
				sliders.hit = library.create("TextButton", {
					Name = "Hit",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					Position = UDim2.new(0, 0, 0.5, -15),
					Size = UDim2.new(1, 0, 0, 30),
				})
				sliders.hit.Parent = sliders.slider

				local function startDrag()
					if connection then return end
					category.categoryscrolling.ScrollingEnabled = false
					ts:create(sliders.circletransparency, TweenInfo.new(0.1, quad, OUT), {ImageTransparency = 0.7}):Play()

					connection = rs.Heartbeat:Connect(function()
						local scale = math.clamp(pointerX() - sliders.slider.AbsolutePosition.X, 0, sliders.slider.AbsoluteSize.X) / sliders.slider.AbsoluteSize.X
						if precise then
							Value = string.format("%.1f", min + ((max - min) * scale))
						else
							Value = math.floor(min + ((max - min) * scale))
						end
						sliders.value.Text = tostring(Value)

						if callback then
							callback(Value)
						end

						ts:Create(sliders.inner, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
						ts:create(sliders.circle, TweenInfo.new(0.08, quad, OUT), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
					end)

					uis.InputEnded:Connect(function(Check)
						if isPress(Check) then
							if connection then
								category.categoryscrolling.ScrollingEnabled = true
								ts:create(sliders.circletransparency, TweenInfo.new(0.1, quad, OUT), {ImageTransparency = 1}):Play()
								connection:Disconnect()
								connection = nil
							end
						end
					end)

				end
				sliders.slider.MouseButton1Down:Connect(startDrag)
				sliders.hit.MouseButton1Down:Connect(startDrag)


				sliders.background.Parent = sections.section
				sliders.text.Parent = sliders.background
				sliders.value.Parent = sliders.background
				sliders.slider.Parent = sliders.background
				sliders.inner.Parent = sliders.slider
				sliders.circle.Parent = sliders.slider
				sliders.circletransparency.Parent = sliders.circle

				-- set
				function sliders:Set(v, silent)
					v = tonumber(v) or min
					v = math.clamp(v, min, max)
					if not precise then v = math.floor(v + 0.5) end
					Value = v
					sliders.value.Text = tostring(v)
					local scale = 0
					if max > min then scale = (v - min) / (max - min) end
					sliders.inner.Size = UDim2.new(scale, 0, 0, 5)
					sliders.circle.Position = UDim2.new(scale, -7, 0, -4)
					if callback and not silent then
						callback(v)
					end
				end

				return sliders

			end

			function sections.textbox(name, callback, placeholder)

				local textboxes = {}

				textboxes.background = library.create("ImageLabel", {
					Name = name.."Textbox",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, textboxes.background)
				local tbStroke = decorate(textboxes.background, 9, true)
				register(textboxes.background, name, sections.section)

				textboxes.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -190, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, textboxes.text)

				textboxes.textboxbox = library.create("ImageLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -13, 0.5, 0),
					Size = UDim2.new(0, 150, 0, 26),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.07,
				})
				table.insert(Objects.DarkContrastColor, textboxes.textboxbox)

				textboxes.textbox = library.create("TextBox", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 9, 0, 0),
					Size = UDim2.new(1, -18, 1, 0),
					Font = Enum.Font.GothamBold,
					PlaceholderText = "",
					Text = "",
					TextColor3 = Themes.TextColor,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
				})
				table.insert(Objects.TextColor, textboxes.textbox)

				if placeholder then
					textboxes.textbox.PlaceholderText = placeholder
				end

				textboxes.textbox.Focused:Connect(function()
					ts:Create(tbStroke, TweenInfo.new(0.15, quad, OUT), {Color = Themes.ToggleColor}):Play()
				end)

				textboxes.textbox.FocusLost:Connect(function()
					ts:Create(tbStroke, TweenInfo.new(0.2, quad, OUT), {Color = Themes.BorderColor}):Play()
					local text = textboxes.textbox.Text

					if callback then
						callback(text)
					end
				end)

				textboxes.background.Parent = sections.section
				textboxes.text.Parent = textboxes.background
				textboxes.textboxbox.Parent = textboxes.background
				textboxes.textbox.Parent = textboxes.textboxbox

				return textboxes

			end

			function sections.label(name)

				local labels = {}

				labels.background = library.create("ImageLabel", {
					Name = name.."Label",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, labels.background)
				decorate(labels.background, 9, true)
				register(labels.background, name, sections.section)

				labels.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -26, 1, 0),
					Font = Enum.Font.GothamBold,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					Text = name,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, labels.text)

				labels.background.Parent = sections.section
				labels.text.Parent = labels.background

				return labels

			end

			function sections.keybind(name, callback, default)

				local keybinds = {}

				local bind = nil

				local changing

				local inputconnection

				local checkconnection
					keybinds.background = library.create("ImageLabel", {
						Name = name.."KeyBind",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					table.insert(Objects.AccentColor, keybinds.background)
					decorate(keybinds.background, 9, true)
					register(keybinds.background, name, sections.section)

					keybinds.text = library.create("TextLabel", {
						Name = "Text",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 0),
						Size = UDim2.new(1, -190, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = name,
						TextColor3 = Themes.LabelColor,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.LabelColor, keybinds.text)

					keybinds.keybind = library.create("ImageButton", {
						Name = "Button",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(1, -13, 0.5, 0),
						Size = UDim2.new(0, 30, 0, 26),
						AutoButtonColor = false,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.DarkContrastColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.07,
					})
					table.insert(Objects.DarkContrastColor, keybinds.keybind)

					keybinds.key = library.create("TextLabel", {
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(1, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = "None",
						TextColor3 = Themes.TextColor,
						TextSize = 12,
					})
					table.insert(Objects.TextColor, keybinds.key)

					-- key box
					local function fitKey()
						local w = txts:GetTextSize(keybinds.key.Text, 12, Enum.Font.GothamBold, Vector2.new(1000, 26)).X
						keybinds.keybind.Size = UDim2.new(0, math.max(30, w + 18), 0, 26)
					end
					keybinds.key:GetPropertyChangedSignal("Text"):Connect(fitKey)
					fitKey()

					keybinds.background.Parent = sections.section
					keybinds.keybind.Parent = keybinds.background
					keybinds.text.Parent = keybinds.background
					keybinds.key.Parent = keybinds.keybind

				if default then
					bind = default
					keybinds.key.Text = bind.Name
				end

				keybinds.keybind.MouseButton1Click:Connect(function()
					changing = true
					keybinds.key.Text = "..."
					connection = uis.InputBegan:Connect(function(i)
						if i.UserInputType.Name == "Keyboard" and i.KeyCode ~= Enum.KeyCode.Backspace then
							keybinds.key.Text = i.KeyCode.Name
							bind = i.KeyCode
							if connection then
								connection:Disconnect()
								connection = nil
								wait(.1)
								changing = false
							end
						elseif i.KeyCode == Enum.KeyCode.Backspace then
							keybinds.key.Text = "None"
							bind = nil
							if connection then
								connection:Disconnect()
								connection = nil
								wait(.1)
								changing = false
							end
						end
					end)
				end)

				inputconnection = uis.InputBegan:Connect(function(i, GPE)
					if bind and i.KeyCode == bind and not GPE and not connection then
						if callback and not changing then
							callback(i.KeyCode)
						end
					end
				end)

				checkconnection = game:GetService("CoreGui").ChildRemoved:Connect(function(child)
					if child.Name == "Azure" then
						if inputconnection then
							inputconnection:Disconnect()
							inputconnection = nil
						end
						if checkconnection then
							checkconnection:Disconnect()
							checkconnection = nil
						end
					end
				end)


				return keybinds

			end

			function sections.dropdown(name, callback, options, playerlist, search, beforeopen)
				local ddret
				if search then

					local tableA = {}

					local dropdowns = {}
					ddret = dropdowns

					local listopend = false

					local SearchLock = true

					local selectedvalue
					local lastText = name --What the box showed before you started searching

					if options and not playerlist then
						tableA = {}
						tableA = options
					elseif options and playerlist then
						tableA = {}
						for i,v in pairs(options) do
							table.insert(tableA, v)
						end
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end
						end
					elseif not options and playerlist then
						tableA = {}
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end
						end
					end

					dropdowns.background = library.create("ImageLabel", {
						Name = name.."DropDown",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					dropdowns.background.ClipsDescendants = true
					dropdowns.background.Image = ""
					dropdowns.background.BackgroundTransparency = 1

					-- header
					dropdowns.header = library.create("ImageLabel", {
						Name = "Header",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 1, 0, 1),
						Size = UDim2.new(1, -2, 0, 36),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					table.insert(Objects.AccentColor, dropdowns.header)
					decorate(dropdowns.header, 9, true)

					dropdowns.background2 = library.create("ImageLabel", {
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						ImageTransparency = 1,
					})

					dropdowns.textbox = library.create("TextBox", {
						ClearTextOnFocus = false,
						Active = true,
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 0),
						Selectable = true,
						Size = UDim2.new(1, -60, 1, 0),
						Font = Enum.Font.GothamBold,
						TextColor3 = Themes.LabelColor,
						TextSize = 13,
						Text = name,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.LabelColor, dropdowns.textbox)

					dropdowns.arrow = library.create("ImageButton", {
						Name = "Arrow",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(1, -44, 0, 0),
						Size = UDim2.new(0, 44, 1, 0),
						AutoButtonColor = false,
						ImageTransparency = 1,
						Image = "http://www.roblox.com/asset/?id=5054982349",
					})

					dropdowns.chevron = library.create("ImageLabel", {
            Name = "Chevron",
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1.000,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.new(0, 28, 0, 28),
            Rotation = 90,
            ImageColor3 = Themes.TextColor,
            Image = "http://www.roblox.com/asset/?id=5054982349",
          })
          table.insert(Objects.TextColor, dropdowns.chevron)

					dropdowns.backgroundlist = library.create("ImageLabel", {
						Name = "Backgroundlist",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 1, 0, 43),
						Size = UDim2.new(1, -2, 0, 0),
						ZIndex = 2,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})

					dropdowns.list = library.create("ScrollingFrame", {
						BackgroundColor3 = Color3.fromRGB(29, 29, 35),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 6, 0, 6),
						Size = UDim2.new(1, -12, 1, -12),
						ZIndex = 2,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						ScrollBarThickness = 3,
						ScrollBarImageColor3 = Color3.fromRGB(150, 158, 176),
						ScrollBarImageTransparency = 1,
						VerticalScrollBarInset = Enum.ScrollBarInset.Always,
					})

					dropdowns.listlayout = library.create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					})

					dropdowns.listpadding = library.create("UIPadding", {
						PaddingBottom = UDim.new(0, 1),
						PaddingLeft = UDim.new(0, 1),
						PaddingRight = UDim.new(0, 4),
						PaddingTop = UDim.new(0, 1),
					})

					-- scrollbar
					local barTween
					local barTick = 0
					dropdowns.list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						barTick = barTick + 1
						local mine = barTick
						if barTween then barTween:Cancel() end
						dropdowns.list.ScrollBarImageTransparency = 0
						delay(0.7, function()
							if mine == barTick then
								barTween = ts:Create(dropdowns.list, TweenInfo.new(0.25, quad, OUT), {ScrollBarImageTransparency = 1})
								barTween:Play()
							end
						end)
					end)

					local function HideShowList()
						local listH = math.min(math.max(#tableA * 36 - 4, 0) + (#tableA > 0 and 2 or 0), 160)
						dropdowns.backgroundlist.Size = UDim2.new(1, -2, 0, listH + 12)
						ts:Create(dropdowns.chevron, TweenInfo.new(0.1, quad, OUT), {Rotation = listopend and 0 or 90}):Play()
						ts:Create(dropdowns.background, TweenInfo.new(0.1, quad, OUT), {Size = UDim2.new(1, 0, 0, listopend and (57 + listH) or 38)}):Play()
					end

					local function recolor()
						for _, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								local t = b:FindFirstChildOfClass("TextLabel")
								if t then
									t.TextColor3 = Themes.LabelColor
									local on = (selectedvalue ~= nil and t.Text == selectedvalue) or b:GetAttribute("hov") == true
									b.BackgroundColor3 = on and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor
								end
								local st = b:FindFirstChildOfClass("UIStroke")
								if st then st.Color = Themes.BorderColor end
							end
						end
					end
					table.insert(Refreshers, recolor)

					local function RefreshList()

						for a, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b:Destroy()
							end
						end

						for i, v in pairs(tableA) do
							local button = library.create("ImageButton", {
								Name = string.lower(v),
								BackgroundColor3 = Themes.DarkContrastColor,
								BackgroundTransparency = 0,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 0, 32),
								ZIndex = 2,
								AutoButtonColor = false,
								Image = "",
							})

							local bcorner = Instance.new("UICorner")
							bcorner.CornerRadius = UDim.new(0, 8)
							bcorner.Parent = button
							local bstroke = Instance.new("UIStroke")
							bstroke.Thickness = 1
							bstroke.Color = Themes.BorderColor
							bstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							bstroke.Parent = button

							local buttontext = library.create("TextLabel", {
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderSizePixel = 0,
								Position = UDim2.new(0, 10, 0, 0),
								Size = UDim2.new(1, -10, 1, 0),
								ZIndex = 2,
								Font = Enum.Font.GothamBold,
								Text = v,
								TextColor3 = Themes.LabelColor,
								TextSize = 13,
								TextXAlignment = Enum.TextXAlignment.Left,
							})

							button.MouseEnter:Connect(function()
								button:SetAttribute("hov", true)
								ts:Create(button, TweenInfo.new(0.1, quad, OUT), {BackgroundColor3 = brighten(Themes.AccentColor, 1.18)}):Play()
							end)
							button.MouseLeave:Connect(function()
								button:SetAttribute("hov", false)
								local sel = selectedvalue ~= nil and buttontext.Text == selectedvalue
								ts:Create(button, TweenInfo.new(0.1, quad, OUT), {BackgroundColor3 = sel and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor}):Play()
							end)

							button.Parent = dropdowns.list
							buttontext.Parent = button

							button.MouseButton1Click:Connect(function()
								if listopend then

									listopend = not listopend
									dropdowns.textbox.Text = v
									lastText = v
									selectedvalue = v
									recolor()

									HideShowList()

									if callback then
										callback(v)
									end
								end
							end)
						end
						recolor()
					end

					local Found = {}
					local searchtable = {}

					for f,h in pairs(tableA) do
						table.insert(searchtable, string.lower(h))
					end

					RefreshList()

					dropdowns.textbox.Focused:Connect(function()
						if dropdowns.textbox.Text ~= "" then
							lastText = dropdowns.textbox.Text
						end
						dropdowns.textbox.Text = ""
						SearchLock = false
						if not listopend then
							if beforeopen then
								local newtable = beforeopen()
								tableA = newtable
								for f,h in pairs(tableA) do
									table.insert(searchtable, string.lower(h))
								end
							end
							if options and playerlist then
								tableA = {}
								for i,v in pairs(options) do
									table.insert(tableA, v)
								end
								local list = game:GetService("Players")
								for a,b in pairs(list:GetChildren()) do
									if b:IsA("Player") then
										table.insert(tableA, b.Name)
									end
								end
							elseif not options and playerlist then
								tableA = {}
								local list = game:GetService("Players")
								for i,v in pairs(list:GetChildren()) do
									if v:IsA("Player") then
										table.insert(tableA, v.Name)
									end
								end
							end
							listopend = not listopend
							HideShowList()
							RefreshList()
						end
					end)

					dropdowns.textbox.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
							if not dropdowns.textbox:IsFocused() then
								dropdowns.textbox:CaptureFocus()
							end
						end
					end)

					dropdowns.arrow.MouseButton1Click:Connect(function()
						listopend = not listopend
						if beforeopen then
							local newtable = beforeopen()
							tableA = newtable
							for f,h in pairs(tableA) do
								table.insert(searchtable, string.lower(h))
							end
						end
						if options and playerlist then
							tableA = {}
							for i,v in pairs(options) do
								table.insert(tableA, v)
							end
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end
							end
						elseif not options and playerlist then
							tableA = {}
							local list = game:GetService("Players")
							for i,v in pairs(list:GetChildren()) do
								if v:IsA("Player") then
									table.insert(tableA, v.Name)
								end
							end
						end
						HideShowList()
						RefreshList()
					end)

					-- show the options that contain what was typed, hide the rest
					local function Search()
						local q = string.lower(dropdowns.textbox.Text)
						for _, b in ipairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b.Visible = q == "" or string.find(b.Name, q, 1, true) ~= nil
							end
						end
					end

					local function Nil()
						for i, v in pairs(dropdowns.list:GetChildren()) do
							if not v:IsA("UIListLayout") and not v:IsA("UIPadding") and v.Visible == false then
								v.Visible = true
							end
						end
					end

					dropdowns.textbox:GetPropertyChangedSignal("Text"):Connect(function()
						if not SearchLock then
							Search()
						end
						if dropdowns.textbox.Text == "" then
							Nil()
						end
					end)

					dropdowns.textbox.FocusLost:Connect(function()
						SearchLock = true
						dropdowns.textbox.Text = lastText
					end)

					function dropdowns:Set(v, silent)
						selectedvalue = v
						lastText = tostring(v)
						dropdowns.textbox.Text = tostring(v)
						recolor()
						if callback and not silent then
							callback(v)
						end
					end

					register(dropdowns.background, name, sections.section)
					dropdowns.background.Parent = sections.section
					dropdowns.header.Parent = dropdowns.background
					dropdowns.background2.Size = UDim2.new(1, 0, 1, 0)
					dropdowns.background2.Parent = dropdowns.header
					dropdowns.arrow.Parent = dropdowns.background2
					dropdowns.chevron.Parent = dropdowns.background2
					dropdowns.textbox.Parent = dropdowns.background2
					-- no search icon: pressing the row turns the text into a search box
					dropdowns.textbox.Position = UDim2.new(0, 13, 0, 0)
					dropdowns.textbox.Size = UDim2.new(1, -60, 1, 0)
					dropdowns.backgroundlist.Parent = dropdowns.background
					table.insert(Objects.AccentColor, dropdowns.backgroundlist)
					decorate(dropdowns.backgroundlist, 9, true)
					dropdowns.list.Parent = dropdowns.backgroundlist
					dropdowns.listlayout.Parent = dropdowns.list
					dropdowns.listpadding.Parent = dropdowns.list

				else

					local dropdowns = {}
					ddret = dropdowns

					local tableA = {}

					local listopend = false

					local SearchLock = true

					local selectedvalue

					if options and not playerlist then
						tableA = {}
						tableA = options
					elseif options and playerlist then
						tableA = {}
						for i,v in pairs(options) do
							table.insert(tableA, v)
						end
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end
						end
					elseif not options and playerlist then
						tableA = {}
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end
						end
					end

					dropdowns.background = library.create("ImageLabel", {
						Name = name.."DropDown",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					dropdowns.background.ClipsDescendants = true
					dropdowns.background.Image = ""
					dropdowns.background.BackgroundTransparency = 1

					-- header
					dropdowns.header = library.create("ImageLabel", {
						Name = "Header",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 1, 0, 1),
						Size = UDim2.new(1, -2, 0, 36),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					table.insert(Objects.AccentColor, dropdowns.header)
					decorate(dropdowns.header, 9, true)

					dropdowns.background2 = library.create("ImageButton", {
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						ImageTransparency = 1,
						AutoButtonColor = false,
					})

					dropdowns.textbox = library.create("TextLabel", {
						Active = false,
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 0),
						Selectable = false,
						Size = UDim2.new(0.5, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						TextColor3 = Themes.LabelColor,
						TextSize = 13,
						Text = name,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.LabelColor, dropdowns.textbox)

					dropdowns.value = library.create("TextLabel", {
						Name = "Value",
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -40, 0, 0),
						Size = UDim2.new(0.4, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = "",
						TextColor3 = Themes.SubColor,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Right,
					})
					table.insert(Objects.SubColor, dropdowns.value)

					dropdowns.arrow = library.create("ImageButton", {
						Name = "Arrow",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(1, -44, 0, 0),
						Size = UDim2.new(0, 44, 1, 0),
						AutoButtonColor = false,
						ImageTransparency = 1,
						Image = "http://www.roblox.com/asset/?id=5054982349",
					})

					dropdowns.chevron = library.create("ImageLabel", {
            Name = "Chevron",
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1.000,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.new(0, 28, 0, 28),
            Rotation = 90,
            ImageColor3 = Themes.TextColor,
            Image = "http://www.roblox.com/asset/?id=5054982349",
          })
          table.insert(Objects.TextColor, dropdowns.chevron)

					dropdowns.backgroundlist = library.create("ImageLabel", {
						Name = "Backgroundlist",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 1, 0, 43),
						Size = UDim2.new(1, -2, 0, 0),
						ZIndex = 2,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})

					dropdowns.list = library.create("ScrollingFrame", {
						BackgroundColor3 = Color3.fromRGB(29, 29, 35),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 6, 0, 6),
						Size = UDim2.new(1, -12, 1, -12),
						ZIndex = 2,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						ScrollBarThickness = 3,
						ScrollBarImageColor3 = Color3.fromRGB(150, 158, 176),
						ScrollBarImageTransparency = 1,
						VerticalScrollBarInset = Enum.ScrollBarInset.Always,
					})

					dropdowns.listlayout = library.create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					})

					dropdowns.listpadding = library.create("UIPadding", {
						PaddingBottom = UDim.new(0, 1),
						PaddingLeft = UDim.new(0, 1),
						PaddingRight = UDim.new(0, 4),
						PaddingTop = UDim.new(0, 1),
					})

					-- scrollbar
					local barTween
					local barTick = 0
					dropdowns.list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						barTick = barTick + 1
						local mine = barTick
						if barTween then barTween:Cancel() end
						dropdowns.list.ScrollBarImageTransparency = 0
						delay(0.7, function()
							if mine == barTick then
								barTween = ts:Create(dropdowns.list, TweenInfo.new(0.25, quad, OUT), {ScrollBarImageTransparency = 1})
								barTween:Play()
							end
						end)
					end)

					local function HideShowList()
						local listH = math.min(math.max(#tableA * 36 - 4, 0) + (#tableA > 0 and 2 or 0), 160)
						dropdowns.backgroundlist.Size = UDim2.new(1, -2, 0, listH + 12)
						ts:Create(dropdowns.chevron, TweenInfo.new(0.1, quad, OUT), {Rotation = listopend and 0 or 90}):Play()
						ts:Create(dropdowns.background, TweenInfo.new(0.1, quad, OUT), {Size = UDim2.new(1, 0, 0, listopend and (57 + listH) or 38)}):Play()
					end

					local function recolor()
						for _, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								local t = b:FindFirstChildOfClass("TextLabel")
								if t then
									t.TextColor3 = Themes.LabelColor
									local on = (selectedvalue ~= nil and t.Text == selectedvalue) or b:GetAttribute("hov") == true
									b.BackgroundColor3 = on and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor
								end
								local st = b:FindFirstChildOfClass("UIStroke")
								if st then st.Color = Themes.BorderColor end
							end
						end
					end
					table.insert(Refreshers, recolor)

					local function RefreshList()

						for a, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b:Destroy()
							end
						end

						for i, v in pairs(tableA) do
							local button = library.create("ImageButton", {
								Name = string.lower(v),
								BackgroundColor3 = Themes.DarkContrastColor,
								BackgroundTransparency = 0,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 0, 32),
								ZIndex = 2,
								AutoButtonColor = false,
								Image = "",
							})

							local bcorner = Instance.new("UICorner")
							bcorner.CornerRadius = UDim.new(0, 8)
							bcorner.Parent = button
							local bstroke = Instance.new("UIStroke")
							bstroke.Thickness = 1
							bstroke.Color = Themes.BorderColor
							bstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							bstroke.Parent = button

							local buttontext = library.create("TextLabel", {
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderSizePixel = 0,
								Position = UDim2.new(0, 10, 0, 0),
								Size = UDim2.new(1, -10, 1, 0),
								ZIndex = 2,
								Font = Enum.Font.GothamBold,
								Text = v,
								TextColor3 = Themes.LabelColor,
								TextSize = 13,
								TextXAlignment = Enum.TextXAlignment.Left,
							})

							button.MouseEnter:Connect(function()
								button:SetAttribute("hov", true)
								ts:Create(button, TweenInfo.new(0.1, quad, OUT), {BackgroundColor3 = brighten(Themes.AccentColor, 1.18)}):Play()
							end)
							button.MouseLeave:Connect(function()
								button:SetAttribute("hov", false)
								local sel = selectedvalue ~= nil and buttontext.Text == selectedvalue
								ts:Create(button, TweenInfo.new(0.1, quad, OUT), {BackgroundColor3 = sel and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor}):Play()
							end)

							button.Parent = dropdowns.list
							buttontext.Parent = button

							button.MouseButton1Click:Connect(function()
								if listopend then

									listopend = not listopend
									dropdowns.value.Text = v
									selectedvalue = v
									recolor()

									HideShowList()

									if callback then
										callback(v)
									end
								end
							end)
						end
						recolor()
					end

					RefreshList()

					dropdowns.arrow.MouseButton1Click:Connect(function()
						listopend = not listopend
						if beforeopen then
							local newtable = beforeopen()
							tableA = newtable
							RefreshList()
						end
						if options and playerlist then
							tableA = {}
							for i,v in pairs(options) do
								table.insert(tableA, v)
							end
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end
							end
						elseif not options and playerlist then
							tableA = {}
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end
							end
						end
						HideShowList()
						RefreshList()
					end)

					dropdowns.background2.MouseButton1Click:Connect(function()
						listopend = not listopend
						if beforeopen then
							local newtable = beforeopen()
							tableA = newtable
							RefreshList()
						end
						if options and playerlist then
							tableA = {}
							for i,v in pairs(options) do
								table.insert(tableA, v)
							end
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end
							end
						elseif not options and playerlist then
							tableA = {}
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end
							end
						end
						HideShowList()
						RefreshList()
					end)

					function dropdowns:Set(v, silent)
						selectedvalue = v
						dropdowns.value.Text = tostring(v)
						recolor()
						if callback and not silent then
							callback(v)
						end
					end

					register(dropdowns.background, name, sections.section)
					dropdowns.background.Parent = sections.section
					dropdowns.header.Parent = dropdowns.background
					dropdowns.background2.Size = UDim2.new(1, 0, 1, 0)
					dropdowns.background2.Parent = dropdowns.header
					dropdowns.arrow.Parent = dropdowns.background2
					dropdowns.chevron.Parent = dropdowns.background2
					dropdowns.value.Parent = dropdowns.background2
					dropdowns.textbox.Parent = dropdowns.background2
					dropdowns.backgroundlist.Parent = dropdowns.background
					table.insert(Objects.AccentColor, dropdowns.backgroundlist)
					decorate(dropdowns.backgroundlist, 9, true)
					dropdowns.list.Parent = dropdowns.backgroundlist
					dropdowns.listlayout.Parent = dropdowns.list
					dropdowns.listpadding.Parent = dropdowns.list

				end

				return ddret

			end

			function sections.colorpicker(name, callback, default, opacitydefault)

				local colorpickers = {}

				local pickeropen = false

				colorpickers.background = library.create("ImageLabel", {
					Name = name.."ColorPicker",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, colorpickers.background)
				decorate(colorpickers.background, 9, true)
				register(colorpickers.background, name, sections.section)

				colorpickers.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -90, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, colorpickers.text)

				-- swatch
				colorpickers.button = library.create("ImageButton", {
					Name = "Button",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -15, 0.5, 0),
					Size = UDim2.new(0, 44, 0, 20),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Color3.fromRGB(255,255,255),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.05,
				})
				do
					colorpickers.button.Image = ""
		local function swSync()
			colorpickers.button.BackgroundColor3 = colorpickers.button.ImageColor3
			colorpickers.button.BackgroundTransparency = colorpickers.button.ImageTransparency
		end
		swSync()
		colorpickers.button:GetPropertyChangedSignal("ImageColor3"):Connect(swSync)
		colorpickers.button:GetPropertyChangedSignal("ImageTransparency"):Connect(swSync)
		local swCorner = Instance.new("UICorner")
					swCorner.CornerRadius = UDim.new(0, 5)
					swCorner.Parent = colorpickers.button
					local swStroke = Instance.new("UIStroke")
					swStroke.Thickness = 2
					swStroke.Color = Themes.DarkContrastColor
					swStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					swStroke.Parent = colorpickers.button
					table.insert(Objects.TrackStroke, swStroke)
				end

				colorpickers.framebackground = library.create("Frame", {
					Name = "colorframe",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Position = UDim2.new(1, 8, 0, 0),
					Size = UDim2.new(0, 0, 0, 265),
				})
				colorpickers.framebackground.ClipsDescendants = true

				colorpickers.frame = library.create("ImageLabel", {
					Name = "MainFrame",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(0, 220, 0, 265),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.BackgroundColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.060,
				})
				table.insert(Objects.BackgroundColor, colorpickers.frame)

				colorpickers.huepicker = library.create("ImageButton", {
					Name = "HuePicker",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 183, 0, 20),
					Size = UDim2.new(0, 17, 0, 150),
					ZIndex = 2,
					AutoButtonColor = false,
					Image = "http://www.roblox.com/asset/?id=5118428654",
				})

				colorpickers.huerounder = library.create("ImageLabel", {
					Name = "HueRounder",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 2,
					Image = "rbxassetid://4695575676",
					ImageColor3 = Color3.fromRGB(40, 40, 40),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(128, 128, 128, 128),
					SliceScale = 0.080,
				})
				table.insert(Objects.BackgroundColor, colorpickers.huerounder)

				colorpickers.huering = library.create("ImageLabel", {
					Name = "HueRing",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.147, 0, 0, -6),
					Size = UDim2.new(0, 12, 0, 12),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					ZIndex = 5,
					Image = "http://www.roblox.com/asset/?id=5674514673",
				})

				colorpickers.darknesspicker = library.create("ImageButton", {
					Name = "DarknessPicker",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderColor3 = Color3.fromRGB(221, 221, 221),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 20, 0, 20),
					Size = UDim2.new(0, 150, 0, 150),
					AutoButtonColor = false,
					Image = "rbxassetid://5113592272",
					ImageColor3 = Color3.fromRGB(255, 0, 0),
				})

				colorpickers.darknesslight = library.create("ImageLabel", {
					Name = "Light",
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					Image = "rbxassetid://5113600420",
				})

				colorpickers.darknessrounder = library.create("ImageLabel", {
					Name = "DarknessRounder",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 2,
					Image = "rbxassetid://4695575676",
					ImageColor3 = Color3.fromRGB(40, 40, 40),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(128, 128, 128, 128),
					SliceScale = 0.050,
				})
				table.insert(Objects.BackgroundColor, colorpickers.darknessrounder)

				colorpickers.darknessring = library.create("ImageLabel", {
					Name = "DarknessRing",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, -6, 0, -6),
					Size = UDim2.new(0, 12, 0, 12),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					ZIndex = 5,
					Image = "http://www.roblox.com/asset/?id=5674514673",
				})

				colorpickers.alphapicker = library.create("ImageButton", {
					Name = "Alpha",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 20, 0, 180),
					Size = UDim2.new(0, 180, 0, 17),
					AutoButtonColor = false,
				})

				colorpickers.alpharounder = library.create("ImageLabel", {
					Name = "AlphaRounder",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 2,
					Image = "rbxassetid://4695575676",
					ImageColor3 = Color3.fromRGB(40, 40, 40),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(128, 128, 128, 128),
					SliceScale = 0.080,
				})
				table.insert(Objects.BackgroundColor, colorpickers.alpharounder)

				colorpickers.alpharing = library.create("ImageLabel", {
					Name = "AlphaRing",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(1, -6, 0.125, 0),
					Size = UDim2.new(0, 12, 0, 12),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					ZIndex = 5,
					Image = "http://www.roblox.com/asset/?id=5674514673",
				})

				colorpickers.alphagradient = library.create("UIGradient", {
					Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 0, 0))}
				})

				colorpickers.R = library.create("Frame", {
					Name = "R",
					BackgroundColor3 = Color3.fromRGB(72, 72, 85),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 20, 0, 244),
					Size = UDim2.new(0, 30, 0, 2),
				})

				colorpickers.RLabel = library.create("TextLabel", {
					Name = "RLabel",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0, -34),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "R:",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.RBox = library.create("TextBox", {
					Name = "RBox",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, -15),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "255",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.G = library.create("Frame", {
					Name = "G",
					BackgroundColor3 = Color3.fromRGB(72, 72, 85),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 95, 0, 244),
					Size = UDim2.new(0, 30, 0, 2),
				})

				colorpickers.GLabel = library.create("TextLabel", {
					Name = "GLabel",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0, -34),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "G:",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.GBox = library.create("TextBox", {
					Name = "GBox",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, -15),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "255",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.B = library.create("Frame", {
					Name = "B",
					BackgroundColor3 = Color3.fromRGB(72, 72, 85),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 171, 0, 244),
					Size = UDim2.new(0, 30, 0, 2),
				})

				colorpickers.BLabel = library.create("TextLabel", {
					Name = "BLabel",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0, -34),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "B:",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.BBox = library.create("TextBox", {
					Name = "BBox",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, -15),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "255",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.background.Parent = sections.section
				colorpickers.text.Parent = colorpickers.background
				colorpickers.button.Parent = colorpickers.background
				colorpickers.framebackground.Parent = main.mainframe
				colorpickers.frame.Parent = colorpickers.framebackground
				colorpickers.huepicker.Parent = colorpickers.frame
				colorpickers.huerounder.Parent = colorpickers.huepicker
				colorpickers.huering.Parent = colorpickers.huepicker
				colorpickers.darknesspicker.Parent = colorpickers.frame
				colorpickers.darknessrounder.Parent = colorpickers.darknesspicker
				colorpickers.darknessring.Parent = colorpickers.darknesspicker
				colorpickers.darknesslight.Parent = colorpickers.darknesspicker
				colorpickers.alphapicker.Parent = colorpickers.frame
				colorpickers.alpharounder.Parent = colorpickers.alphapicker
				colorpickers.alpharing.Parent = colorpickers.alphapicker
				colorpickers.alphagradient.Parent = colorpickers.alphapicker
				colorpickers.R.Parent = colorpickers.frame
				colorpickers.RLabel.Parent = colorpickers.R
				colorpickers.RBox.Parent = colorpickers.R
				colorpickers.G.Parent = colorpickers.frame
				colorpickers.GLabel.Parent = colorpickers.G
				colorpickers.GBox.Parent = colorpickers.G
				colorpickers.B.Parent = colorpickers.frame
				colorpickers.BLabel.Parent = colorpickers.B
				colorpickers.BBox.Parent = colorpickers.B

				colorpickers.button.MouseButton1Click:Connect(function()
					pickeropen = not pickeropen

					for i,v in pairs(main.mainframe:GetChildren()) do
						if v.Name == "colorframe" then
							ts:Create(v, TweenInfo.new(0.3, quad, OUT), {Size = UDim2.new(0, 0, 0, 265)}):Play()
						end
					end

					if pickeropen then
						ts:Create(colorpickers.framebackground, TweenInfo.new(0.3, quad, OUT), {Size = UDim2.new(0, 220, 0, 265)}):Play()
					end
				end)

				local h,s,v = 0,0,1
				local color = Color3.fromRGB(255,255,255)
				local r,g,b = 255,255,255
				local opacity = 1

				local hueconnection
				local darknessconnection
				local alphaconnection

				local function Update()

					colorpickers.RBox.Text = math.floor(r)
					colorpickers.GBox.Text = math.floor(g)
					colorpickers.BBox.Text = math.floor(b)

					ts:Create(colorpickers.huering, TweenInfo.new(0.12, quad, OUT), {Position = UDim2.new(0.147, 0, h, -6)}):Play()
					ts:Create(colorpickers.darknessring, TweenInfo.new(0.12, quad, OUT), {Position = UDim2.new(s, -6, 1 - v, -6)}):Play()
					ts:Create(colorpickers.alpharing, TweenInfo.new(0.12, quad, OUT), {Position = UDim2.new(opacity, -6, 0.125, 0)}):Play()

					colorpickers.darknesspicker.ImageColor3 = Color3.fromHSV(h,1,1)

					colorpickers.button.ImageColor3 = Color3.fromRGB(r,g,b)
					colorpickers.button.ImageTransparency = 1 - opacity

					local colorvalue = Color3.fromHSV(h,s,v)
					local opacityvalue = 1 - opacity

					if callback then
						callback(colorvalue, opacityvalue)
					end
				end

				colorpickers.huepicker.MouseButton1Down:Connect(function()
					hueconnection = rs.Heartbeat:Connect(function()
						h = 1 - math.clamp(1 - ((pointerY() - colorpickers.huepicker.AbsolutePosition.Y) / colorpickers.huepicker.AbsoluteSize.Y), 0, 1)
						color = Color3.fromHSV(h,s,v)

						r,g,b = math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255)

						Update()
					end)
				end)

				colorpickers.darknesspicker.MouseButton1Down:Connect(function()
					darknessconnection = rs.Heartbeat:Connect(function()
						s = math.clamp((pointerX() - colorpickers.darknesspicker.AbsolutePosition.X) / colorpickers.darknesspicker.AbsoluteSize.X, 0, 1)
						v = 1 - math.clamp((pointerY() - colorpickers.darknesspicker.AbsolutePosition.Y) / colorpickers.darknesspicker.AbsoluteSize.Y, 0, 1)
						color = Color3.fromHSV(h,s,v)

						r,g,b = math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255)

						Update()
					end)
				end)

				colorpickers.alphapicker.MouseButton1Down:Connect(function()
					alphaconnection = rs.Heartbeat:Connect(function()
						opacity = math.clamp(pointerX() - colorpickers.alphapicker.AbsolutePosition.X, 0, colorpickers.alphapicker.AbsoluteSize.X) / colorpickers.alphapicker.AbsoluteSize.X

						Update()
					end)
				end)

				colorpickers.RBox:GetPropertyChangedSignal("Text"):Connect(function()
					if not hueconnection and not darknessconnection then
						local Text = colorpickers.RBox.Text

						if not tonumber(Text) then
							colorpickers.RBox.Text = colorpickers.RBox.Text:gsub("%D", "")
						elseif tonumber(Text) > 255 then
							colorpickers.RBox.Text = "255"
						elseif tonumber(Text) and tonumber(Text) <= 255 then
							r = Text
							local color = Color3.fromRGB(r,g,b)
							h,s,v = Color3.toHSV(color)
							Update()
						end
					end
				end)

				colorpickers.GBox:GetPropertyChangedSignal("Text"):Connect(function()
					if not hueconnection and not darknessconnection then
						local Text = colorpickers.GBox.Text

						if not tonumber(Text) then
							colorpickers.GBox.Text = colorpickers.GBox.Text:gsub("%D", "")
						elseif tonumber(Text) > 255 then
							colorpickers.GBox.Text = "255"
						elseif tonumber(Text) and tonumber(Text) <= 255 then
							g = Text
							local color = Color3.fromRGB(r,g,b)
							h,s,v = Color3.toHSV(color)
							Update()
						end
					end
				end)

				colorpickers.BBox:GetPropertyChangedSignal("Text"):Connect(function()
					if not hueconnection and not darknessconnection then
						local Text = colorpickers.BBox.Text

						if not tonumber(Text) then
							colorpickers.BBox.Text = colorpickers.BBox.Text:gsub("%D", "")
						elseif tonumber(Text) > 255 then
							colorpickers.BBox.Text = "255"
						elseif tonumber(Text) and tonumber(Text) <= 255 then
							b = Text
							local color = Color3.fromRGB(r,g,b)
							h,s,v = Color3.toHSV(color)
							Update()
						end
					end
				end)

				if default then
					r,g,b = default.r * 255, default.g * 255, default.b * 255
					h,s,v = Color3.toHSV(default)
					Update()
				end

				if opacitydefault then
					opacity = opacitydefault
					Update()
				end

				function colorpickers:SetColor(Color)
					r,g,b = Color.r * 255, Color.g * 255, Color.b * 255
					h,s,v = Color3.toHSV(Color)
					Update()
				end

				uis.InputEnded:Connect(function(Mouse)
					if isPress(Mouse) then
						if hueconnection then
							hueconnection:Disconnect()
							hueconnection = nil
						end
						if darknessconnection then
							darknessconnection:Disconnect()
							darknessconnection = nil
						end
						if alphaconnection then
							alphaconnection:Disconnect()
							alphaconnection = nil
						end
					end
				end)

				return colorpickers

			end


			sections.section.Parent = category.categoryscrolling
			sections.text.Parent = sections.section
			sections.sectionlayout.Parent = sections.section
			sections.sectionpadding.Parent = sections.section
			local function fitSection()
				sections.section.Size = UDim2.new(1, 0, 0, sections.sectionlayout.AbsoluteContentSize.Y + 17)
			end
			sections.sectionlayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitSection)
			fitSection()

			return sections

		end


		if firstcategory then
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15, quad, OUT), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15, quad, OUT), {TextTransparency = 1}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15, quad, OUT), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			category.categoryscrolling.Visible = true
			main.categoryhandlerscrolling.Visible = false
			categoryopendname = name.."Container"
		end

		category.categorybuttonback.Parent = main.categoryhandlerscrolling
		category.categorybutton.Parent = category.categorybuttonback
		category.text.Parent = category.categorybutton
		category.chevron.Parent = category.categorybutton
		category.categorycontainer.Parent = main.categories
		category.categoryscrolling.Parent = category.categorycontainer
		category.categoryscrollinglayout.Parent = category.categoryscrolling
		category.categoryscrollingpadding.Parent = category.categoryscrolling
		local function fitCanvas()
			category.categoryscrolling.CanvasSize = UDim2.new(0, 0, 0, category.categoryscrollinglayout.AbsoluteContentSize.Y + 18)
		end
		category.categoryscrollinglayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitCanvas)
		fitCanvas()

		firstcategory = false

		return category

	end


	main.screengui.Parent = game:GetService("CoreGui")
	main.mainframe.Parent = main.screengui
	main.notifyframe.Parent = main.screengui
	main.notifylayout.Parent = main.notifyframe
	main.backshadow.Parent = main.mainframe
	main.navbar.Parent = main.mainframe
	main.logo.Parent = main.navbar
	main.categorybutton.Parent = main.navbar
	main.categorybuttonframe.Parent = main.categorybutton
	main.closebuttonmark.Parent = main.categorybutton
	main.searchbutton.Parent = main.navbar
	main.searchicon.Parent = main.searchbutton
	main.searchbox.Parent = main.navbar
	main.searchscrollingback.Parent = main.mainframe
	main.searchscrolling.Parent = main.searchscrollingback
	main.searchscrollinglayout.Parent = main.searchscrolling
	main.closebuttonmarksearch.Parent = main.searchbutton
	main.categorybuttonimagefirst.Parent = main.categorybuttonframe
	main.categorybuttonimagesecond.Parent = main.categorybuttonframe
	main.categorybuttonimagethird.Parent = main.categorybuttonframe
	main.categoryhandler.Parent = main.mainframe
	main.categoryhandlerscrolling.Parent = main.categoryhandler
	main.categoryhandlerlayout.Parent = main.categoryhandlerscrolling
	main.categoryhandlerpadding.Parent = main.categoryhandler
	main.categoryhandlerinnerpadding.Parent = main.categoryhandlerscrolling
	main.categories.Parent = main.mainframe

	burgerX(true, true) -- hamburger

	return main

end

local function setThemeColorBase(Theme, Color, TransparencyValue)
	Themes[Theme] = Color
	TransparencyValue = TransparencyValue or 0

	if Theme == "ToggleColor" or Theme == "KnobColor" then
		for i,v in pairs(Objects[Theme]) do
			v.ImageColor3 = Color
		end
	end
	if Theme == "ToggleColor" or Theme == "KnobColor" or Theme == "DarkContrastColor" then
		for i,t in pairs(ToggleObjects) do
			t.refreshColors()
		end
	end

	if Theme == "TextColor" then
		for i,v in pairs(Objects.TextColor) do
			if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then
				textcolorsave = Color
				if v.Parent.Parent.Parent ~= nil and v.Parent.Parent.Parent.Name == "CategoryHandlerScrolling" then
					v.TextColor3 = Color
					v.TextTransparency = TransparencyValue
					categorytopacity = TransparencyValue
				else
					v.TextColor3 = Color
					v.TextTransparency = TransparencyValue
				end
			elseif v:IsA("ImageLabel") or v:IsA("ImageButton") then
				v.ImageColor3 = Color
				if not v.Name == "CircleTrasparency" then
					v.ImageTransparency = TransparencyValue
				end
			end
		end
	elseif Theme == "BackgroundColor" then
		for i,v in pairs(Objects.BackgroundColor) do
			if v:IsA("Frame") or v:IsA("TextButton") or v:IsA("ScrollingFrame") then
				v.BackgroundColor3 = Color
				v.Transparency = TransparencyValue
			elseif v:IsA("ImageLabel") then
				v.ImageColor3 = Color
				v.ImageTransparency = TransparencyValue
			end
		end
	elseif Theme == "GrayContrastColor" then
		for i,v in pairs(Objects.GrayContrastColor) do
			if v:IsA("ImageLabel") then
				if v.Name ~= "Backgroundlist" then
					v.ImageColor3 = Color
					v.ImageTransparency = TransparencyValue
				else
					v.ImageColor3 = Color3.fromRGB(math.floor(Color.r * 255) - 3, math.floor(Color.g * 255) - 3, math.floor(Color.b * 255) - 3)
					v.ImageTransparency = TransparencyValue
				end
			end
		end
	elseif Theme == "DarkContrastColor" then
		for i,v in pairs(Objects.DarkContrastColor) do
			if v:IsA("ImageLabel") or v:IsA("ImageButton") then
				v.ImageColor3 = Color
				v.ImageTransparency = TransparencyValue
			end
		end
	elseif Theme == "AccentColor" then
		for i,v in pairs(Objects.AccentColor) do
			if v:IsA("ImageLabel") or v:IsA("ImageButton") then
				if v.Parent.Parent ~= nil and v.Parent.Parent.Name == "CategoryHandlerScrolling" then
					v.ImageColor3 = Color
					v.ImageTransparency = TransparencyValue
					categoryopacity = TransparencyValue
				else
					v.ImageColor3 = Color
					v.ImageTransparency = TransparencyValue
				end
			end
		end
	end
end

-- themes
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
library.rgb = rgb

local function runRefreshers()
	for _, f in pairs(Refreshers) do
		pcall(f)
	end
end

function library:SetThemeColor(Theme, Color, TransparencyValue)
	if Theme == "BorderColor" then
		Themes[Theme] = Color
		for _, v in pairs(Objects.BorderColor) do
			if v:IsA("UIStroke") then
				v.Color = Color
			else
				v.BackgroundColor3 = Color
			end
		end
	elseif Theme == "SubColor" or Theme == "LabelColor" then
		Themes[Theme] = Color
		for _, v in pairs(Objects[Theme]) do
			v.TextColor3 = Color
		end
	elseif Theme == "SelectionColor" or Theme == "SelectionBorder" then
		local SS = library.SelectionStyle or {}
		library.SelectionStyle = SS
		SS[Theme == "SelectionColor" and "Color" or "Border"] = Color
		if library.ApplySelectionStyle then library.ApplySelectionStyle() end
	else
		setThemeColorBase(Theme, Color, TransparencyValue)
	end
	if Theme == "DarkContrastColor" then
		for _, s in pairs(Objects.TrackStroke) do
			s.Color = Color
		end
	end
	runRefreshers()
end

library.Themes = {
	Nord = {
		BackgroundColor = rgb(46,52,64), GrayContrastColor = rgb(36,41,51), AccentColor = rgb(51,57,71),
		DarkContrastColor = rgb(36,41,51), TextColor = rgb(255,255,255), ToggleColor = rgb(136,192,208), KnobColor = rgb(236,239,244),
		BorderColor = rgb(61,68,85), SubColor = rgb(255,255,255), LabelColor = rgb(255,255,255),
		SelectionColor = rgb(94,129,172), SelectionBorder = rgb(136,192,208),
	},
	Azure = {
		BackgroundColor = rgb(20,25,45), GrayContrastColor = rgb(28,35,60), AccentColor = rgb(40,50,85),
		DarkContrastColor = rgb(27,33,60), TextColor = rgb(255,255,255), ToggleColor = rgb(65,135,255), KnobColor = rgb(255,255,255),
		BorderColor = rgb(35,45,75), SubColor = rgb(255,255,255), LabelColor = rgb(255,255,255),
		SelectionColor = rgb(33,84,185), SelectionBorder = rgb(111,142,207),
	},
	Mocha = {
		BackgroundColor = rgb(46,28,11), GrayContrastColor = rgb(33,19,7), AccentColor = rgb(79,46,27),
		DarkContrastColor = rgb(33,19,7), TextColor = rgb(241,237,230), ToggleColor = rgb(180,150,121), KnobColor = rgb(241,237,230),
		BorderColor = rgb(105,70,46), SubColor = rgb(241,237,230), LabelColor = rgb(241,237,230),
		SelectionColor = rgb(130,100,70), SelectionBorder = rgb(180,150,121),
	},
	Bone = {
		BackgroundColor = rgb(241,237,230), GrayContrastColor = rgb(212,192,168), AccentColor = rgb(248,245,240),
		DarkContrastColor = rgb(212,192,168), TextColor = rgb(77,45,27), ToggleColor = rgb(179,104,54), KnobColor = rgb(248,245,240),
		BorderColor = rgb(205,185,159), SubColor = rgb(77,45,27), LabelColor = rgb(77,45,27),
		SelectionColor = rgb(179,104,54), SelectionBorder = rgb(205,150,110),
	},
	Umber = {
		BackgroundColor = rgb(37,26,23), GrayContrastColor = rgb(24,16,17), AccentColor = rgb(54,35,28),
		DarkContrastColor = rgb(24,16,17), TextColor = rgb(240,230,220), ToggleColor = rgb(169,123,92), KnobColor = rgb(240,230,220),
		BorderColor = rgb(87,61,46), SubColor = rgb(240,230,220), LabelColor = rgb(240,230,220),
		SelectionColor = rgb(120,84,60), SelectionBorder = rgb(169,123,92),
		Art = {Preset = "Streaks", C1 = rgb(150,112,88), C2 = rgb(176,134,104), C3 = rgb(176,134,104)},
		Transparency = {GrayContrastColor = 0.58, AccentColor = 0.18, DarkContrastColor = 0.25},
	},
	Orchid = {
		BackgroundColor = rgb(190,100,145), GrayContrastColor = rgb(196,108,156), AccentColor = rgb(168,58,118),
		DarkContrastColor = rgb(142,26,82), TextColor = rgb(255,240,248), ToggleColor = rgb(255,160,214), KnobColor = rgb(255,255,255),
		BorderColor = rgb(236,150,200), SubColor = rgb(255,226,242), LabelColor = rgb(255,240,248),
		SelectionColor = rgb(200,90,160), SelectionBorder = rgb(255,160,214),
		Art = {Preset = "Silk", C1 = rgb(166,30,90), C2 = rgb(188,105,145), C3 = rgb(217,185,208), Strength = 100, Angle = 60},
		Transparency = {GrayContrastColor = 0.58, AccentColor = 0.35, DarkContrastColor = 0.30},
	},
	-- blank
	Custom = {
		BackgroundColor = rgb(30,30,30), GrayContrastColor = rgb(42,42,42), AccentColor = rgb(56,56,56),
		DarkContrastColor = rgb(72,72,72), TextColor = rgb(255,255,255), ToggleColor = rgb(255,255,255), KnobColor = rgb(255,255,255),
		BorderColor = rgb(90,90,90), SubColor = rgb(255,255,255), LabelColor = rgb(255,255,255),
		SelectionColor = rgb(33,84,185), SelectionBorder = rgb(111,142,207),
		Transparency = {GrayContrastColor = 0, AccentColor = 0, DarkContrastColor = 0},
	},
}
library.ThemeNames = {"Nord", "Azure", "Mocha", "Bone", "Umber", "Orchid", "Custom"}

-- backdrop presets
library.BackdropNames = {"None", "Streaks", "Gradient", "Silk", "Satin", "Flow", "Layers", "Blush", "Pastel"}
library.BackdropPresets = {
	Streaks = {C1 = rgb(150,130,230), C2 = rgb(190,140,240), C3 = rgb(120,170,240), Strength = 100, Angle = 35},
	Gradient = {C1 = rgb(255,150,196), C2 = rgb(255,244,236), C3 = rgb(252,196,208), Strength = 100, Angle = 35},
	Silk = {C1 = rgb(166,30,90), C2 = rgb(188,105,145), C3 = rgb(217,185,208), Strength = 100, Angle = 60},
	Satin = {C1 = rgb(190,80,115), C2 = rgb(214,120,155), C3 = rgb(224,152,180), Strength = 100, Angle = 60},
	Flow = {C1 = rgb(255,170,110), C2 = rgb(205,125,215), C3 = rgb(140,160,215), Strength = 100, Angle = 35},
	Layers = {C1 = rgb(255,172,108), C2 = rgb(205,128,215), C3 = rgb(140,158,222), Strength = 100, Angle = 35},
	Blush = {C1 = rgb(253,173,215), C2 = rgb(254,235,243), C3 = rgb(250,110,160), Strength = 100, Angle = 130},
	Pastel = {C1 = rgb(241,188,206), C2 = rgb(215,170,210), C3 = rgb(145,185,215), Strength = 100, Angle = 35},
}

-- current
library.Current = {Name = "Nord", Colors = {}, Transparency = {}}
library.Backdrop = {Preset = "None", C1 = rgb(150,130,230), C2 = rgb(190,140,240), C3 = rgb(120,170,240), Strength = 100, Angle = 35}

-- SetBackdrop
function library:SetBackdrop(cfg)
	local bd = library.Backdrop
	if cfg then
		for k, v in pairs(cfg) do bd[k] = v end
	end
	local o = library.ArtObjects
	if not o then return end
	local preset = bd.Preset
	o.root.Visible = preset ~= nil and preset ~= "None" and o.presets[preset] ~= nil
	local st = math.clamp((tonumber(bd.Strength) or 100) / 100, 0, 1.6)
	local cols = {bd.C1, bd.C2, bd.C3}
	local function sc(t)
		return math.clamp(1 - (1 - t) * st, 0, 1)
	end
	for name, list in pairs(o.presets) do
		local on = (name == preset)
		for _, e in ipairs(list) do
			e.f.Visible = on
			if on then
				local c = cols[e.ci or 1] or bd.C1
				if e.kind == "bg" then
					e.f.BackgroundColor3 = e.color or c
					e.f.BackgroundTransparency = sc(e.t)
				elseif e.kind == "flow" then
					local white = Color3.fromRGB(255, 255, 255)
					local ca = e.ci == 0 and white or cols[e.ci] or bd.C1
					local cb = e.ci2 == 0 and white or cols[e.ci2] or bd.C2
					e.g.Color = ColorSequence.new(ca, cb)
					local base = sc(e.t)
					e.g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, base),
						NumberSequenceKeypoint.new(1, 1 - (1 - base) * (e.fade or 0.45)),
					})
				elseif e.kind == "img" then
					local white = Color3.fromRGB(255, 255, 255)
					local ca = e.ci == 0 and white or cols[e.ci] or bd.C1
					local cb = e.ci2 == 0 and white or cols[e.ci2] or bd.C2
					if e.lighten then
						ca = ca:Lerp(white, e.lighten)
						cb = cb:Lerp(white, e.lighten)
					end
					e.g.Color = ColorSequence.new(ca, cb)
					e.f.ImageTransparency = sc(e.t)
				elseif e.kind == "streak" then
					e.f.BackgroundColor3 = c
					e.g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, sc(e.t)),
						NumberSequenceKeypoint.new(1, 1),
					})
				elseif e.kind == "band" then
					e.f.BackgroundColor3 = c
					e.g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, sc(e.t)),
						NumberSequenceKeypoint.new(1, sc(math.min(e.t + 0.35, 1))),
					})
				elseif e.kind == "stroke" then
					e.st.Color = c
					e.st.Transparency = sc(e.t)
				elseif e.kind == "grad2" then
					e.g.Color = ColorSequence.new(bd.C1, bd.C2)
					e.g.Rotation = tonumber(bd.Angle) or 130
					e.g.Transparency = NumberSequence.new(sc(e.t))
				elseif e.kind == "grad" then
					e.g.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, bd.C1),
						ColorSequenceKeypoint.new(0.5, bd.C2),
						ColorSequenceKeypoint.new(1, bd.C3),
					})
					e.g.Rotation = tonumber(bd.Angle) or 35
					e.g.Transparency = NumberSequence.new(sc(e.t))
				end
			end
		end
	end
end

-- SetColor
function library:ApplyColor(key, color)
	library.Current.Colors[key] = color
	library:SetThemeColor(key, color, library.Current.Transparency[key] or 0)
end

-- transparency
function library:ApplyTransparency(key, value)
	library.Current.Transparency[key] = value
	library:SetThemeColor(key, Themes[key], value)
end

-- add theme
-- library:AddTheme(name, theme, apply)
function library:AddTheme(name, theme, apply)
	if type(name) ~= "string" or type(theme) ~= "table" then
		warn("Azure: AddTheme needs a name and a theme table")
		return
	end
	if not library.Themes[name] then
		table.insert(library.ThemeNames, name)
	end
	library.Themes[name] = theme
	if apply then
		library:SetTheme(name)
	end
end

function library:SetTheme(name)
	local theme = library.Themes[name]
	if not theme then return end
	local cur = library.Current
	cur.Name = name
	cur.Colors = {}
	cur.Transparency = {}
	local tr = theme.Transparency
	for key, color in pairs(theme) do
		if key ~= "Art" and key ~= "Transparency" then
			cur.Colors[key] = color
			cur.Transparency[key] = (tr and tr[key]) or 0
			-- skip bad keys
			local ok, err = pcall(library.SetThemeColor, library, key, color, cur.Transparency[key])
			if not ok then
				warn("Azure: could not apply theme key " .. tostring(key) .. ": " .. tostring(err))
			end
		end
	end
	if theme.Art then
		local art = {Preset = "None", C1 = rgb(150,130,230), C2 = rgb(190,140,240), C3 = rgb(120,170,240), Strength = 100, Angle = 35}
		for k, v in pairs(theme.Art) do art[k] = v end
		library:SetBackdrop(art)
	else
		library:SetBackdrop({Preset = "None"})
	end
	if library.SyncEditor then library.SyncEditor() end
end

-- theme editor
function library.ThemeEditor(ui, cat)
	local loading = true
	local pickers = {}
	local sliders = {}

	local colors = {
		{"Window", "BackgroundColor"},
		{"Sections", "GrayContrastColor"},
		{"Rows & Buttons", "AccentColor"},
		{"Top Bar & Tracks", "DarkContrastColor"},
		{"Text", "TextColor"},
		{"Toggle On / Slider Fill", "ToggleColor"},
		{"Knob", "KnobColor"},
		{"Border", "BorderColor"},
	}
	local trans = {
		{"Sections See-Through %", "GrayContrastColor"},
		{"Rows See-Through %", "AccentColor"},
		{"Top Bar See-Through %", "DarkContrastColor"},
	}

	local sec = cat.section("Customization")
	local presetSec = sec
	sec.label("- Presets -")
	local themeDD = presetSec.dropdown("Theme", function(v)
		if loading then return end
		library:SetTheme(v)
	end, library.ThemeNames)
	presetSec.button("Reset To Preset", function()
		library:SetTheme(library.Current.Name)
	end)

	local colorSec = sec
	sec.label("- Colors -")
	for _, c in ipairs(colors) do
		local key = c[2]
		pickers[key] = colorSec.colorpicker(c[1], function(col)
			if loading then return end
			library:ApplyColor(key, col)
			if key == "TextColor" then
				library:ApplyColor("LabelColor", col)
				library:ApplyColor("SubColor", col)
			end
		end, Themes[key] or Color3.fromRGB(255, 255, 255))
	end

	local transSec = sec
	sec.label("- See-Through -")
	for _, t in ipairs(trans) do
		local key = t[2]
		sliders[key] = transSec.slider(t[1], function(v)
			if loading then return end
			library:ApplyTransparency(key, (tonumber(v) or 0) / 100)
		end, 0, 90, 0)
	end

	local bdSec = sec
	sec.label("- Wallpaper -")
	local styleDD
	local artPickers = {}
	local strengthSlider
	local angleSlider
	styleDD = bdSec.dropdown("Style", function(v)
		if loading then return end
		if v == "None" then
			library:SetBackdrop({Preset = "None"})
		else
			local d = library.BackdropPresets[v]
			-- art colors
			local c1 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.35)
			local c2 = Themes.ToggleColor:Lerp(Themes.KnobColor, 0.5)
			local c3 = Themes.KnobColor
			if v == "Blush" then
				-- blush colors
				c1 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.35)
				c2 = Themes.BackgroundColor:Lerp(Themes.KnobColor, 0.55)
				c3 = Themes.ToggleColor
			end
			if v == "Pastel" then
				-- pastel colors
				c1 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.12)
				c2 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.35)
				c3 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.65)
			end
			if v == "Silk" or v == "Satin" then
				-- silk colors
				c1 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.15)
				c2 = Themes.BackgroundColor:Lerp(Themes.ToggleColor, 0.40)
				c3 = Themes.BackgroundColor:Lerp(Themes.KnobColor, 0.30)
			end
			if d.Fixed then
				-- palette
				c1, c2, c3 = d.C1, d.C2, d.C3
			end
			library:SetBackdrop({Preset = v, C1 = c1, C2 = c2, C3 = c3, Strength = d.Strength, Angle = d.Angle})
			-- transparency
			if (library.Current.Transparency.GrayContrastColor or 0) < 0.3 then
				library:ApplyTransparency("GrayContrastColor", 0.58)
				library:ApplyTransparency("AccentColor", 0.18)
				library:ApplyTransparency("DarkContrastColor", 0.25)
			end
		end
		if library.SyncEditor then library.SyncEditor() end
	end, library.BackdropNames)
	for i = 1, 3 do
		local key = "C" .. i
		artPickers[key] = bdSec.colorpicker("Wallpaper Color " .. i, function(col)
			if loading then return end
			library:SetBackdrop({[key] = col})
		end, library.Backdrop[key])
	end
	bdSec.label("Gradient style blends colour 1 > 2 > 3")
	strengthSlider = bdSec.slider("Wallpaper Strength %", function(v)
		if loading then return end
		library:SetBackdrop({Strength = tonumber(v) or 100})
	end, 0, 150, 100)
	angleSlider = bdSec.slider("Gradient Angle", function(v)
		if loading then return end
		library:SetBackdrop({Angle = tonumber(v) or 35})
	end, 0, 360, 35)

	-- selection
	local SS = library.SelectionStyle or {}
	library.SelectionStyle = SS
	if SS.Color == nil then SS.Color = Color3.fromRGB(33, 84, 185) end
	if SS.Border == nil then SS.Border = Color3.fromRGB(111, 142, 207) end
	if SS.Outline == nil then SS.Outline = 0.05 end
	if SS.Fill == nil then SS.Fill = 0.88 end
	if SS.LassoFill == nil then SS.LassoFill = 0.85 end
	if SS.LassoCorner == nil then SS.LassoCorner = 9 end
	if SS.LassoBorder == nil then SS.LassoBorder = 1 end
	local function pushSel()
		if library.ApplySelectionStyle then library.ApplySelectionStyle() end
	end
	local selSec = sec
	sec.label("- Selection -")
	pickers.SelectionColor = selSec.colorpicker("Selection Fill Color", function(col)
		if loading then return end
		library:ApplyColor("SelectionColor", col)
	end, SS.Color)
	pickers.SelectionBorder = selSec.colorpicker("Selection Border Color", function(col)
		if loading then return end
		library:ApplyColor("SelectionBorder", col)
	end, SS.Border)

	local shareSec = sec
	sec.label("- Share -")
	local function c3(c)
		return string.format("Color3.fromRGB(%d,%d,%d)", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end
	shareSec.button("Export Theme", function()
		local cur = library.Current
		local bd = library.Backdrop
		local out = {"library:AddTheme(\"MyTheme\", {"}
		local keys = {"BackgroundColor", "GrayContrastColor", "AccentColor", "DarkContrastColor", "TextColor", "ToggleColor", "KnobColor", "BorderColor", "SubColor", "LabelColor", "SelectionColor", "SelectionBorder"}
		for _, k in ipairs(keys) do
			local col = cur.Colors[k] or Themes[k]
			if col then
				table.insert(out, "\t" .. k .. " = " .. c3(col) .. ",")
			end
		end
		table.insert(out, string.format("\tTransparency = {GrayContrastColor = %.2f, AccentColor = %.2f, DarkContrastColor = %.2f},",
			cur.Transparency.GrayContrastColor or 0, cur.Transparency.AccentColor or 0, cur.Transparency.DarkContrastColor or 0))
		if bd.Preset ~= "None" then
			table.insert(out, string.format("\tArt = {Preset = \"%s\", C1 = %s, C2 = %s, C3 = %s, Strength = %d, Angle = %d},",
				bd.Preset, c3(bd.C1), c3(bd.C2), c3(bd.C3), tonumber(bd.Strength) or 100, tonumber(bd.Angle) or 35))
		end
		table.insert(out, "})")
		local text = table.concat(out, "\n")
		local ok = false
		if setclipboard then
			ok = pcall(setclipboard, text)
		end
		print(text)
		if ok then
			ui.notify("notify", "Copied", 4)
		else
			ui.notify("notify", "Printed to F9", 4)
		end
	end)
	shareSec.label("Paste an exported theme into your script to keep it")

	-- refresh
	function library.SyncEditor()
		loading = true
		local cur = library.Current
		local bd = library.Backdrop
		for key, p in pairs(pickers) do
			local col = cur.Colors[key] or Themes[key]
			if col then p:SetColor(col) end
		end
		for key, sl in pairs(sliders) do
			sl:Set(math.floor((cur.Transparency[key] or 0) * 100 + 0.5), true)
		end
		themeDD:Set(cur.Name or "Nord", true)
		styleDD:Set(bd.Preset or "None", true)
		for key, p in pairs(artPickers) do
			if bd[key] then p:SetColor(bd[key]) end
		end
		strengthSlider:Set(tonumber(bd.Strength) or 100, true)
		angleSlider:Set(tonumber(bd.Angle) or 35, true)
		loading = false
	end
	library.SyncEditor()
end

-- clean up a previous run
pcall(function()
	local prev = getgenv().Azure
	if prev and prev.Unload then prev.Unload() end
end)

-- size
local ui = library.initiate({default = UDim2.new(0, 572, 0, 353), resize = true, min = UDim2.new(0, 380, 0, 260), max = UDim2.new(0, 800, 0, 520)})

local lp = game:GetService("Players").LocalPlayer
local function hum()
	return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
end

-- services
local services = {
	Players = game:GetService("Players"),
	RunService = game:GetService("RunService"),
	UserInputService = game:GetService("UserInputService"),
	TweenService = game:GetService("TweenService"),
	GuiService = game:GetService("GuiService"),
	ContextActionService = game:GetService("ContextActionService"),
	ReplicatedStorage = game:GetService("ReplicatedStorage"),
	StarterGui = game:GetService("StarterGui"),
	HttpService = game:GetService("HttpService"),
	Stats = game:GetService("Stats"),
	Lighting = game:GetService("Lighting"),
}

-- remotes
local function findRemote(...)
	local r = services.ReplicatedStorage
	for _, name in ipairs({...}) do
		r = r and r:WaitForChild(name, 5)
	end
	return r
end

local remotes = {
	PlayerChatted = findRemote("NPCDialog", "PlayerChatted"),
	PromptChat = findRemote("NPCDialog", "PromptChat"),
	SetChattingValue = findRemote("NPCDialog", "SetChattingValue"),
	ClientInteracted = findRemote("Interaction", "ClientInteracted"),
	ClientIsDragging = findRemote("Interaction", "ClientIsDragging"),
	DestroyStructure = findRemote("Interaction", "DestroyStructure"),
}

-- settings
local defaults = {walkSpeed = 16, jumpPower = 50}
local config = {walkSpeed = 16, jumpPower = 50}
local state = {ready = false, touched = {}, infJump = false, flying = false, flySpeed = 100, btTools = {}, btEdited = {}, day = false, night = false, fogOff = false, worldReady = false}

-- connections
local connections = {}

-- shared tables
local functions = {}
local lotModule
local treeModule

-- functions
do
	local RunService = services.RunService
	local UIS = services.UserInputService
	local StarterGui = services.StarterGui
	local Players = services.Players

	local function root()
		local c = lp.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end

	local function rndName(n)
		local t = {}
		for i = 1, n do t[i] = string.char(math.random(97, 122)) end
		return table.concat(t)
	end

	functions.root = root

	functions.notify = function(title, text)
		ui.notify("notify", text, 3, nil, {Title = ui.pickTitle(title)})
	end

-- freecam
	functions.freecam, functions.destroyFreecam = (function()
		local camera = workspace.CurrentCamera

		local camSettings = {
			moveSpeed = 100,
			shiftSpeed = 20,
			spaceSpeed = 2,
			smoothPos = 8,
			smoothRot = 6,
			mouseSensitivity = 0.0035,
			touchSensitivity = 0.016,
			fovMin = 1,
			fovMax = 120,
			fovSmooth = 10,
		}

		local freeCamActive = false
		local initialized = false
		local bindName = nil
		local fovGuardConn = nil
		local fovDefaultCaptured = nil

		local camPosition = Vector3.new()
		local camYaw, camPitch = 0, 0
		local zoomLevel = 0
		local displayFOV
		local savedFOV
		local smoothedPosition, smoothedRotation
		local savedTouchMovementMode = nil

		local hiddenCoreGui = {
			Enum.CoreGuiType.Backpack,
			Enum.CoreGuiType.EmotesMenu,
			Enum.CoreGuiType.Health,
		}
		local savedCoreGuiState = {}
		local hiddenThirdPartyGuis = {}
		local touchGuiWatcherConn = nil

		local screenGui, zoomBg, zoomKnob, zoomText, zoomStroke
		local zoomTouchId = nil

		local joystickTouchId = nil
		local joystickOrigin = Vector2.new()
		local joystickVector = Vector2.new()
		local joystickRadius = 60
		local joystickZoneFraction = 0.5
		local joystickDeadzone = 0.10

		local cameraTouchId = nil
		local cameraTouchLastPos = Vector2.new(0, 0)

		local function getHiddenHui()
			if gethui then
				local ok, hui = pcall(gethui)
				if ok and hui then
					local folder = Instance.new("Folder")
					folder.Name = rndName(16)
					folder.Parent = hui
					return folder
				end
			end
			local ok, cg = pcall(function() return game:GetService("CoreGui") end)
			if ok and cg then return cg end
			return lp:WaitForChild("PlayerGui")
		end

		local function clampPitch(p)
			return math.clamp(p, -math.rad(89), math.rad(89))
		end

		local function onFOVChanged()
			if math.abs(camera.FieldOfView - displayFOV) > 0.01 then
				camera.FieldOfView = displayFOV
			end
		end

		-- colors follow the active theme
		local function applyZoomTheme()
			if not zoomBg then return end
			zoomBg.BackgroundColor3 = Themes.BackgroundColor
			zoomBg.BackgroundTransparency = 0.15
			zoomStroke.Color = Themes.BorderColor or Themes.AccentColor
			zoomKnob.BackgroundColor3 = Themes.ToggleColor or Themes.TextColor
			zoomKnob.BackgroundTransparency = 0
			zoomText.TextColor3 = Themes.ToggleColor and Themes.TextColor or Themes.BackgroundColor
		end

		local function createUI()
			screenGui = Instance.new("ScreenGui")
			screenGui.Name = rndName(20)
			screenGui.ResetOnSpawn = false
			screenGui.IgnoreGuiInset = true
			screenGui.Enabled = true
			screenGui.DisplayOrder = 2147483647
			screenGui.Parent = getHiddenHui()

			zoomBg = Instance.new("Frame")
			zoomBg.Size = UDim2.fromOffset(32, 150)
			zoomBg.Position = UDim2.new(1, -32, 1, -240)
			zoomBg.BorderSizePixel = 0
			zoomBg.Visible = false
			Instance.new("UICorner", zoomBg).CornerRadius = UDim.new(0, 14)
			zoomStroke = Instance.new("UIStroke", zoomBg)
			zoomStroke.Thickness = 1
			zoomBg.Parent = screenGui

			zoomKnob = Instance.new("Frame")
			zoomKnob.Size = UDim2.fromOffset(27, 27)
			zoomKnob.AnchorPoint = Vector2.new(0.5, 0.5)
			zoomKnob.Position = UDim2.new(0.5, 0, 1, -13.5)
			zoomKnob.BorderSizePixel = 0
			Instance.new("UICorner", zoomKnob).CornerRadius = UDim.new(0, 19)
			zoomKnob.Parent = zoomBg

			zoomText = Instance.new("TextLabel")
			zoomText.Size = UDim2.fromScale(1, 1)
			zoomText.BackgroundTransparency = 1
			zoomText.Font = Enum.Font.GothamBold
			zoomText.TextSize = 11
			zoomText.Parent = zoomKnob

			applyZoomTheme()
			table.insert(Refreshers, applyZoomTheme)
		end

		-- move the knob
		local function setKnob(y)
			local h = zoomBg.AbsoluteSize.Y
			local r = zoomKnob.AbsoluteSize.Y / 2
			local clamped = math.clamp(y, r, h - r)
			zoomKnob.Position = UDim2.new(0.5, 0, 0, clamped)
			return clamped, h, r
		end

		local function updateZoomVisual(yPos)
			if not zoomBg then return end
			local clamped, h, r = setKnob(yPos)
			zoomLevel = 1 - ((clamped - r) / (h - r * 2))
		end

		local function syncZoomKnob()
			if not zoomBg then return end
			local h = zoomBg.AbsoluteSize.Y
			local r = zoomKnob.AbsoluteSize.Y / 2
			setKnob(r + (1 - zoomLevel) * (h - r * 2))
		end

		local function isInJoystickZone(pos)
			return pos.X < camera.ViewportSize.X * joystickZoneFraction
		end

		local function computeJoystickVector(pos)
			local delta = pos - joystickOrigin
			local len = delta.Magnitude
			local dead = joystickRadius * joystickDeadzone
			if len < dead then return Vector2.new(0, 0) end
			local mag = math.min(1, (len - dead) / (joystickRadius - dead))
			mag = mag * mag
			return delta.Unit * mag
		end

		local function onTouchBegan(input, gameProcessed)
			if not freeCamActive or gameProcessed then return end
			local pos = input.Position

			if zoomBg then
				local absPos = zoomBg.AbsolutePosition
				local absSize = zoomBg.AbsoluteSize
				if zoomTouchId == nil
					and pos.X >= absPos.X - 20
					and pos.X <= absPos.X + absSize.X + 20
					and pos.Y >= absPos.Y - 20
					and pos.Y <= absPos.Y + absSize.Y + 20
				then
					zoomTouchId = input
					updateZoomVisual(pos.Y - absPos.Y)
					return
				end
			end

			if joystickTouchId == nil and isInJoystickZone(pos) then
				joystickTouchId = input
				joystickOrigin = pos
				joystickVector = Vector2.new(0, 0)
				return
			end

			if cameraTouchId == nil and not isInJoystickZone(pos) then
				cameraTouchId = input
				cameraTouchLastPos = pos
			end
		end

		local function onTouchMoved(input)
			if not freeCamActive then return end

			if zoomBg and input == zoomTouchId then
				updateZoomVisual(input.Position.Y - zoomBg.AbsolutePosition.Y)
				return
			end

			if input == joystickTouchId then
				joystickVector = computeJoystickVector(input.Position)
				return
			end

			if input == cameraTouchId then
				local delta = input.Position - cameraTouchLastPos
				cameraTouchLastPos = input.Position
				camYaw = camYaw - delta.X * camSettings.touchSensitivity
				camPitch = clampPitch(camPitch - delta.Y * camSettings.touchSensitivity)
			end
		end

		local function onTouchEnded(input)
			if input == zoomTouchId then zoomTouchId = nil end
			if input == joystickTouchId then
				joystickTouchId = nil
				joystickVector = Vector2.new(0, 0)
			end
			if input == cameraTouchId then cameraTouchId = nil end
		end

		local function onInputChanged(input)
			if not freeCamActive then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement
				and UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
			then
				camYaw = camYaw - input.Delta.X * camSettings.mouseSensitivity
				camPitch = clampPitch(camPitch - input.Delta.Y * camSettings.mouseSensitivity)
			elseif input.UserInputType == Enum.UserInputType.MouseWheel then
				zoomLevel = math.clamp(zoomLevel + input.Position.Z * 0.05, 0, 1)
				syncZoomKnob()
			end
		end

		local function init()
			if initialized then return end
			initialized = true
			bindName = rndName(24)
			createUI()
			connections.freecamBegan = UIS.InputBegan:Connect(onTouchBegan)
			connections.freecamEnded = UIS.InputEnded:Connect(onTouchEnded)
			connections.freecamInput = UIS.InputChanged:Connect(onInputChanged)
			connections.freecamMoved = UIS.InputChanged:Connect(onTouchMoved)
		end

		local function renderStep(dt)
			local character = lp.Character
			local head = character and character:FindFirstChild("Head")
			if head and head.Material ~= Enum.Material.Air then
				head.Anchored = true
			end

			local playerGui = lp:FindFirstChild("PlayerGui")
			if playerGui then
				local touchGui = playerGui:FindFirstChild("TouchGui")
				if touchGui and touchGui.Enabled then touchGui.Enabled = false end
			end

			local moveVector = Vector3.new(0, 0, 0)
			if UIS:IsKeyDown(Enum.KeyCode.W) then moveVector += Vector3.new(0, 0, -1) end
			if UIS:IsKeyDown(Enum.KeyCode.S) then moveVector += Vector3.new(0, 0, 1) end
			if UIS:IsKeyDown(Enum.KeyCode.A) then moveVector += Vector3.new(-1, 0, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.D) then moveVector += Vector3.new(1, 0, 0) end
			if moveVector.Magnitude > 1 then moveVector = moveVector.Unit end

			if joystickTouchId then
				moveVector = Vector3.new(joystickVector.X, 0, joystickVector.Y)
			end

			local upDown = 0
			if UIS:IsKeyDown(Enum.KeyCode.E) then upDown += 1 end
			if UIS:IsKeyDown(Enum.KeyCode.Q) then upDown -= 1 end

			local speed = camSettings.moveSpeed
			if UIS:IsKeyDown(Enum.KeyCode.Space) then speed *= camSettings.spaceSpeed end
			if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift) then
				speed = camSettings.shiftSpeed
			end

			local rotation = CFrame.fromEulerAnglesYXZ(camPitch, camYaw, 0)
			local worldMove = rotation:VectorToWorldSpace(moveVector)
			camPosition = camPosition + worldMove * speed * dt + Vector3.new(0, upDown * (speed / 2) * dt, 0)

			smoothedRotation = smoothedRotation:Lerp(
				CFrame.fromEulerAnglesYXZ(camPitch, camYaw, 0),
				1 - math.exp(-camSettings.smoothRot * dt)
			)
			smoothedPosition = smoothedPosition:Lerp(camPosition, 1 - math.exp(-camSettings.smoothPos * dt))

			local targetFOV = camSettings.fovMax - zoomLevel * (camSettings.fovMax - camSettings.fovMin)
			displayFOV = displayFOV + (targetFOV - displayFOV) * (1 - math.exp(-camSettings.fovSmooth * dt))
			camera.FieldOfView = displayFOV
			if zoomText then zoomText.Text = tostring(math.round(displayFOV)) end

			camera.CFrame = CFrame.new(smoothedPosition) * smoothedRotation
		end

		local function enableFreeCam()
			init()
			if freeCamActive then return end
			freeCamActive = true

			if not fovDefaultCaptured then fovDefaultCaptured = camera.FieldOfView end

			savedFOV = camera.FieldOfView
			displayFOV = savedFOV

			local span = camSettings.fovMax - camSettings.fovMin
			zoomLevel = math.clamp((camSettings.fovMax - savedFOV) / span, 0, 1)

			local character = lp.Character
			local head = character and character:FindFirstChild("Head")
			if head and head.Material ~= Enum.Material.Air then head.Anchored = true end

			savedTouchMovementMode = lp.DevTouchMovementMode
			pcall(function() lp.DevTouchMovementMode = Enum.DevTouchMovementMode.DynamicThumbstick end)

			for _, guiType in ipairs(hiddenCoreGui) do
				local ok, state = pcall(function() return StarterGui:GetCoreGuiEnabled(guiType) end)
				if ok then savedCoreGuiState[guiType] = state end
				pcall(function() StarterGui:SetCoreGuiEnabled(guiType, false) end)
			end

			hiddenThirdPartyGuis = {}
			local playerGui = lp:FindFirstChild("PlayerGui")
			if playerGui then
				for _, gui in ipairs(playerGui:GetChildren()) do
					if gui:IsA("ScreenGui")
						and gui ~= screenGui
						and gui.Enabled
						and not string.find(string.lower(gui.Name), "chat")
					then
						gui.Enabled = false
						table.insert(hiddenThirdPartyGuis, gui)
					end
				end
				touchGuiWatcherConn = playerGui.ChildAdded:Connect(function(gui)
					if gui:IsA("ScreenGui") and gui.Name == "TouchGui" then gui.Enabled = false end
				end)
			end

			camPosition = camera.CFrame.Position
			local pitch, yaw = camera.CFrame:ToEulerAnglesYXZ()
			camPitch, camYaw = pitch, yaw
			smoothedPosition = camPosition
			smoothedRotation = CFrame.fromEulerAnglesYXZ(camPitch, camYaw, 0)

			camera.CameraType = Enum.CameraType.Scriptable
			camera.FieldOfView = displayFOV
			camera.CFrame = CFrame.new(smoothedPosition) * smoothedRotation

			if zoomBg then
				zoomText.Text = tostring(math.round(fovDefaultCaptured))
				zoomBg.Visible = true
				syncZoomKnob()
			end

			if not UIS.TouchEnabled then
				UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
				UIS.MouseIconEnabled = false
			end

			RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value, renderStep)
			fovGuardConn = camera:GetPropertyChangedSignal("FieldOfView"):Connect(onFOVChanged)
		end

		local function disableFreeCam()
			if not freeCamActive then return end
			freeCamActive = false

			local character = lp.Character
			local head = character and character:FindFirstChild("Head")
			if head then head.Anchored = false end

			if fovGuardConn then fovGuardConn:Disconnect() fovGuardConn = nil end
			RunService:UnbindFromRenderStep(bindName)

			if zoomBg then zoomBg.Visible = false end
			camera.FieldOfView = savedFOV

			camera.CameraSubject = lp.Character
			camera.CameraType = Enum.CameraType.Custom

			zoomLevel = 0
			joystickTouchId = nil
			joystickVector = Vector2.new(0, 0)
			cameraTouchId = nil

			if savedTouchMovementMode then
				pcall(function() lp.DevTouchMovementMode = savedTouchMovementMode end)
				savedTouchMovementMode = nil
			end

			for _, guiType in ipairs(hiddenCoreGui) do
				local state = savedCoreGuiState[guiType]
				if state ~= nil then
					pcall(function() StarterGui:SetCoreGuiEnabled(guiType, state) end)
				end
			end
			savedCoreGuiState = {}

			for _, gui in ipairs(hiddenThirdPartyGuis) do
				if gui and gui.Parent then gui.Enabled = true end
			end
			hiddenThirdPartyGuis = {}

			if touchGuiWatcherConn then touchGuiWatcherConn:Disconnect() touchGuiWatcherConn = nil end

			local playerGuiNow = lp:FindFirstChild("PlayerGui")
			local touchGuiNow = playerGuiNow and playerGuiNow:FindFirstChild("TouchGui")
			if touchGuiNow then touchGuiNow.Enabled = true end

			if not UIS.TouchEnabled then
				UIS.MouseBehavior = Enum.MouseBehavior.Default
				UIS.MouseIconEnabled = true
			end
		end

		local function destroyFreeCam()
			disableFreeCam()
			for _, name in ipairs({"freecamBegan", "freecamEnded", "freecamInput", "freecamMoved"}) do
				if connections[name] then connections[name]:Disconnect() connections[name] = nil end
			end
			if screenGui then screenGui:Destroy() screenGui = nil end
			zoomBg = nil
			initialized = false
		end

		return function(on)
			if on then enableFreeCam() else disableFreeCam() end
		end, destroyFreeCam
	end)()

	-- stats
	local props = {walkSpeed = "WalkSpeed", jumpPower = "JumpPower"}

	functions.applyStats = function()
		local h = hum()
		if not h then return end
		for key, prop in pairs(props) do
			if state.touched[key] then h[prop] = config[key] end
		end
	end

	functions.setStat = function(key, v)
		if not state.ready then return end
		config[key] = v
		state.touched[key] = true
		functions.applyStats()
	end

	functions.onCharacter = function(c)
		local h = c:WaitForChild("Humanoid", 10)
		if not h then return end
		h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if state.touched.walkSpeed and h.WalkSpeed ~= config.walkSpeed then
				h.WalkSpeed = config.walkSpeed
			end
		end)
		functions.applyStats()
	end

	-- flight
	functions.stopFly = function()
		state.flying = false
		if connections.fly then connections.fly:Disconnect() connections.fly = nil end
		if state.flyBG then state.flyBG:Destroy() state.flyBG = nil end
		if state.flyBV then state.flyBV:Destroy() state.flyBV = nil end
		local h = hum()
		if h then h.PlatformStand = false end
	end

	functions.startFly = function()
		local r, h = root(), hum()
		if not (r and h) then return end
		state.flying = true
		local gyro = Instance.new("BodyGyro")
		gyro.P = 9e4
		gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		gyro.CFrame = r.CFrame
		gyro.Parent = r
		local vel = Instance.new("BodyVelocity")
		vel.Velocity = Vector3.new(0, 0, 0)
		vel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		vel.Parent = r
		state.flyBG, state.flyBV = gyro, vel
		h.PlatformStand = true
		connections.fly = RunService.RenderStepped:Connect(function()
			local c, hh = workspace.CurrentCamera, hum()
			if not (vel.Parent and hh) then functions.stopFly() return end
			hh.PlatformStand = true
			local look, right = c.CFrame.LookVector, c.CFrame.RightVector
			local f, s = 0, 0
			if UIS:IsKeyDown(Enum.KeyCode.W) then f += 1 end
			if UIS:IsKeyDown(Enum.KeyCode.S) then f -= 1 end
			if UIS:IsKeyDown(Enum.KeyCode.D) then s += 1 end
			if UIS:IsKeyDown(Enum.KeyCode.A) then s -= 1 end
			-- thumbstick input on touch
			if f == 0 and s == 0 and hh.MoveDirection.Magnitude > 0 then
				local lf = Vector3.new(look.X, 0, look.Z)
				local rt = Vector3.new(right.X, 0, right.Z)
				if lf.Magnitude > 0 then f = hh.MoveDirection:Dot(lf.Unit) end
				if rt.Magnitude > 0 then s = hh.MoveDirection:Dot(rt.Unit) end
			end
			vel.Velocity = (look * f + right * s) * state.flySpeed
			gyro.CFrame = c.CFrame
		end)
	end

	functions.toggleFly = function()
		if state.flying then functions.stopFly() else functions.startFly() end
	end

	-- noclip
	functions.setNoclip = function(on)
		if connections.noclip then connections.noclip:Disconnect() connections.noclip = nil end
		if not on then return end
		connections.noclip = RunService.Stepped:Connect(function()
			local c = lp.Character
			if not c then return end
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
			end
		end)
	end

	-- infinite jump
	functions.setInfJump = function(on)
		state.infJump = on
	end

	-- head light
	functions.setLight = function(on)
		local c = lp.Character
		local head = c and c:FindFirstChild("Head")
		if not head then return end
		local old = head:FindFirstChild("PointLight")
		if old then old:Destroy() end
		if on then
			local pl = Instance.new("PointLight")
			pl.Range = 100
			pl.Brightness = 1
			pl.Shadows = false
			pl.Parent = head
		end
	end

	-- hard dragger
	functions.setHardDragger = function(on)
		if connections.hardDragger then connections.hardDragger:Disconnect() connections.hardDragger = nil end
		if not on then return end
		connections.hardDragger = workspace.ChildAdded:Connect(function(child)
			if child.Name ~= "Dragger" then return end
			local gyro = child:WaitForChild("BodyGyro", 5)
			local pos = child:WaitForChild("BodyPosition", 5)
			if not (gyro and pos) then return end
			while child.Parent do
				pos.P = 120000
				pos.D = 1000
				pos.MaxForce = Vector3.new(1, 1, 1) * 1000000
				gyro.MaxTorque = Vector3.new(1, 1, 1) * 200
				gyro.P = 1200
				gyro.D = 140
				RunService.Stepped:Wait()
			end
			pos.P = 10000
			pos.D = 800
			pos.MaxForce = Vector3.new(17000, 17000, 17000)
			gyro.MaxTorque = Vector3.new(200, 200, 200)
			gyro.P = 1200
			gyro.D = 140
		end)
	end

	-- btools
	functions.setBTools = function(on)
		for _, t in ipairs(state.btTools) do t:Destroy() end
		state.btTools = {}
		if not on then return end
		local mouse = lp:GetMouse()
		local function newTool(name)
			local t = Instance.new("Tool")
			t.Name = name
			t.CanBeDropped = false
			t.RequiresHandle = false
			t.Parent = lp.Backpack
			state.btTools[#state.btTools + 1] = t
			return t
		end
		local del, undo = newTool("Delete"), newTool("Undo")

		del.Activated:Connect(function()
			local part = mouse.Target
			if not part then return end
			state.btEdited[#state.btEdited + 1] = {part = part, parent = part.Parent, cf = part.CFrame}
			task.spawn(function()
				local away = CFrame.new(1e9, 1e9, 1e9)
				repeat
					part.Anchored = true
					part.CFrame = away
					task.wait()
				until part.CFrame ~= away or not part.Parent
			end)
		end)

		undo.Activated:Connect(function()
			local e = table.remove(state.btEdited)
			if e and e.part then
				e.part.Parent = e.parent
				e.part.CFrame = e.cf
			end
		end)
	end

	-- character
	functions.safeDeath = function()
		local r = root()
		if r then r.CFrame = CFrame.new(-24, -248, -1773) end
	end

	functions.skyLaunch = function()
		local h = hum()
		if not h then return end
		local old = h.HipHeight
		h.HipHeight = 200
		task.wait(0.1)
		h.HipHeight = old
	end

	-- teleports
	functions.teleport = function(cf)
		local r = root()
		if r and cf then r.CFrame = cf end
	end

	functions.teleportToPlayer = function(name)
		local target = Players:FindFirstChild(name)
		local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
		if not tr then functions.notify("Waypoints", "Player not found") return end
		functions.teleport(CFrame.new(tr.Position))
	end

	functions.teleportToBase = function(name)
		local props = workspace:FindFirstChild("Properties")
		if props then
			for _, prop in ipairs(props:GetChildren()) do
				local owner = prop:FindFirstChild("Owner")
				local sq = prop:FindFirstChild("OriginSquare")
				if owner and sq and tostring(owner.Value) == name then
					functions.teleport(sq.CFrame + Vector3.new(0, 2, 0))
					return
				end
			end
		end
		functions.notify("Waypoints", "No base found for " .. name)
	end

	-- world
	local Lighting = services.Lighting
	local dayAmbient = Color3.fromRGB(25, 25, 25)
	local savedClock, savedLight

	local function enforceTime()
		if state.day then
			if Lighting.ClockTime ~= 12 then Lighting.ClockTime = 12 end
		elseif state.night then
			if Lighting.ClockTime ~= 0 then Lighting.ClockTime = 0 end
		end
	end
	functions.enforceTime = enforceTime

	local function restoreLight()
		if not savedLight then return end
		Lighting.Brightness = savedLight.Brightness
		Lighting.Ambient = savedLight.Ambient
		Lighting.OutdoorAmbient = savedLight.OutdoorAmbient
		savedLight = nil
	end

	functions.refreshTime = function()
		if state.day or state.night then
			if savedClock == nil then savedClock = Lighting.ClockTime end
			if state.day then
				if not savedLight then
					savedLight = {
						Brightness = Lighting.Brightness,
						Ambient = Lighting.Ambient,
						OutdoorAmbient = Lighting.OutdoorAmbient,
					}
				end
				Lighting.Brightness = 0.8
				Lighting.Ambient = dayAmbient
				Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
			else
				restoreLight()
			end
			enforceTime()
		else
			restoreLight()
			if savedClock ~= nil then
				Lighting.ClockTime = savedClock
				savedClock = nil
			end
		end
	end

	functions.setDay = function(on)
		state.day = on
		if on then state.night = false end
		functions.refreshTime()
	end

	functions.setNight = function(on)
		state.night = on
		if on then state.day = false end
		functions.refreshTime()
	end

	functions.setFog = function(on)
		state.fogOff = on
		if on then
			state.fogSaved = state.fogSaved or {Lighting.FogStart, Lighting.FogEnd}
			Lighting.FogStart = math.huge
			Lighting.FogEnd = math.huge
		elseif state.fogSaved then
			Lighting.FogStart, Lighting.FogEnd = state.fogSaved[1], state.fogSaved[2]
			state.fogSaved = nil
		end
	end

	functions.setShadows = function(on)
		Lighting.GlobalShadows = on
	end

	functions.setSpook = function(on)
		local v = Lighting:FindFirstChild("Spook")
		if v then v.Value = on end
	end

	functions.setBoulders = function(on)
		local region = workspace:FindFirstChild("Region_Snow")
		local spawner = region and region:FindFirstChild("PartSpawner")
		if not spawner then return end
		for _, v in ipairs(spawner:GetChildren()) do
			if v.Name == "Boulder" then
				v.Transparency = on and 1 or 0
				v.CanCollide = not on
			end
		end
	end

	-- effects
	local function effect(class, name)
		local e = Lighting:FindFirstChild(name)
		if not e then
			e = Instance.new(class)
			e.Name = name
			e.Parent = Lighting
		end
		return e
	end

	functions.setEnhanced = function(on)
		if on then
			state.enhSaved = {
				Brightness = Lighting.Brightness,
				OutdoorAmbient = Lighting.OutdoorAmbient,
				ExposureCompensation = Lighting.ExposureCompensation,
			}

			Lighting.Brightness = 3
			Lighting.ExposureCompensation = 0.5

			local bloom = Lighting:FindFirstChild("EnhancedBloom") or Instance.new("BloomEffect", Lighting)
			bloom.Name = "EnhancedBloom"; bloom.Intensity = 1; bloom.Size = 24; bloom.Threshold = 2; bloom.Enabled = true

			local cc = Lighting:FindFirstChild("EnhancedCC") or Instance.new("ColorCorrectionEffect", Lighting)
			cc.Name = "EnhancedCC"; cc.Contrast = 0.1; cc.Saturation = 0.15
			cc.TintColor = Color3.fromRGB(255, 253, 245); cc.Enabled = true

			local rays = Lighting:FindFirstChild("EnhancedRays") or Instance.new("SunRaysEffect", Lighting)
			rays.Name = "EnhancedRays"; rays.Intensity = 0.1; rays.Spread = 1; rays.Enabled = true
		elseif state.enhSaved then
			Lighting.Brightness = state.enhSaved.Brightness or 2
			Lighting.ExposureCompensation = state.enhSaved.ExposureCompensation or 0
			state.enhSaved = nil
			for _, n in ipairs({"EnhancedBloom", "EnhancedCC", "EnhancedRays"}) do
				local e = Lighting:FindFirstChild(n)
				if e then e.Enabled = false end
			end
		end
	end

	-- the game rewrites lighting every 0.2s, so this is held
	functions.holdWorld = function()
		if state.fogOff and Lighting.FogEnd < 1e6 then
			Lighting.FogEnd = math.huge
		end
	end

	functions.setBrightness = function(v)
		if state.worldReady then Lighting.Brightness = v end
	end

	functions.setColorStrength = function(v)
		if not state.worldReady then return end
		local e = effect("ColorCorrectionEffect", "AzureColor")
		e.Saturation = v
		e.Enabled = v ~= 0
	end

	-- water
	local function waterParts()
		local w = workspace:FindFirstChild("Water")
		return w and w:GetChildren() or {}
	end

	functions.setWalkWater = function(on)
		for _, v in ipairs(waterParts()) do
			if v.Name == "Water" then v.CanCollide = on end
		end
	end

	functions.setHideWater = function(on)
		for _, v in ipairs(waterParts()) do
			if v.Name == "Water" then v.Transparency = on and 1 or 0 end
		end
	end

	functions.waterGodMode = function()
		local gui = lp:FindFirstChild("PlayerGui")
		local scripts = gui and gui:FindFirstChild("Scripts")
		local float = scripts and scripts:FindFirstChild("CharacterFloat")
		if float then
			float:Destroy()
			functions.notify("World", "Water godmode on")
		else
			functions.notify("World", "Already on")
		end
	end

	functions.betterWater = function()
		if state.betterWater then return end
		state.betterWater = true
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("Part") and v.Name == "SeaSand" then
				v.Size = Vector3.new(2048, 60, 2048)
			end
		end
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("Part") and v.Name == "Water" then
				v.Size = Vector3.new(20480, 6, 20080)
				workspace.Terrain:FillBlock(v.CFrame, v.Size, Enum.Material.Water)
				v:Destroy()
			end
		end
		functions.notify("World", "Better water applied")
	end

	-- unload
	functions.unload = function()
		functions.setDay(false)
		functions.setNight(false)
		functions.setFog(false)
		functions.setEnhanced(false)
		state.worldReady = false
		local colorFx = services.Lighting:FindFirstChild("AzureColor")
		if colorFx then colorFx.Enabled = false end
		functions.setWalkWater(false)
		functions.setHideWater(false)
		functions.stopFly()
		functions.setNoclip(false)
		functions.setHardDragger(false)
		functions.setBTools(false)
		functions.setLight(false)
		pcall(functions.freecam, false)
		pcall(functions.destroyFreecam)
		local h = hum()
		if h then
			for key, prop in pairs(props) do
				if state.touched[key] then h[prop] = defaults[key] end
			end
		end
		state.touched = {}
		state.infJump = false
		for name, conn in pairs(connections) do
			if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end
			connections[name] = nil
		end
		if treeModule and treeModule.Unload then pcall(treeModule.Unload) end
		if state.modTree and state.modTree.Unload then pcall(state.modTree.Unload) end
		if state.treeAxes and _G.LT2Axes == state.treeAxes then _G.LT2Axes = nil end
		if lotModule and lotModule.Unload then pcall(lotModule.Unload) end
		pcall(function() ui.screengui:Destroy() end)
	end
end

-- connections
connections.jump = services.UserInputService.JumpRequest:Connect(function()
	if not state.infJump then return end
	local h = hum()
	if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

connections.dayHold = services.RunService.Heartbeat:Connect(function()
	if not state.day then return end
	local L = services.Lighting
	if L.Ambient ~= Color3.fromRGB(25, 25, 25) then L.Ambient = Color3.fromRGB(25, 25, 25) end
	if L.OutdoorAmbient ~= Color3.new(1, 1, 1) then L.OutdoorAmbient = Color3.new(1, 1, 1) end
end)
connections.worldHold = services.RunService.Heartbeat:Connect(functions.holdWorld)
connections.clockTime = services.Lighting:GetPropertyChangedSignal("ClockTime"):Connect(functions.enforceTime)

connections.charAdded = lp.CharacterAdded:Connect(functions.onCharacter)
if lp.Character then task.spawn(functions.onCharacter, lp.Character) end

-- saved settings
-- person
local main = ui.category("Player")
do
	local acc = main.section("Movement")
	acc.slider("WalkSpeed", function(v) functions.setStat("walkSpeed", v) end, 16, 500, config.walkSpeed, true)
	acc.slider("JumpPower", function(v) functions.setStat("jumpPower", v) end, 50, 500, config.jumpPower, true)
	acc.slider("Fly Speed", function(v) state.flySpeed = v end, 10, 500, state.flySpeed, true)
	acc.keybind("Fly Key", functions.toggleFly, Enum.KeyCode.Q)

	local humn = main.section("Character")
	humn.toggle("Infinite Jump", functions.setInfJump, false)
	humn.toggle("NoClip", functions.setNoclip, false)
	humn.toggle("Freecam", functions.freecam, false)
	humn.button("Safe Death", functions.safeDeath)
	humn.button("Sky Launch", functions.skyLaunch)
	humn.toggle("Light", functions.setLight, false)

	local tools = main.section("Tools")
	tools.toggle("Hard Dragger", functions.setHardDragger, false)
	tools.toggle("BTools", functions.setBTools, false)

	local cams = main.section("Camera")
	cams.slider("Zoom Distance", function(v)
		if not state.ready then return end
		lp.CameraMaxZoomDistance = v
	end, 128, 2000, 128, true)
	cams.slider("FOV", function(v)
		if not state.ready then return end
		workspace.CurrentCamera.FieldOfView = v
	end, 70, 120, 70, true)

	state.ready = true
	functions.applyStats()
end

-- world
local world = ui.category("World")
do
	local env = world.section("Environment")
	local dayT, nightT
	dayT = env.toggle("Always Day", function(v)
		functions.setDay(v)
		if v then
			if nightT then nightT:ChangeState(false) end
		end
	end, false)
	nightT = env.toggle("Always Night", function(v)
		functions.setNight(v)
		if v then
			if dayT then dayT:ChangeState(false) end
		end
	end, false)
	env.toggle("Remove Fog", functions.setFog, false)
	env.toggle("Shadows", functions.setShadows, services.Lighting.GlobalShadows)
	env.toggle("Spook", functions.setSpook, false)
	env.toggle("Remove Snow Boulders", functions.setBoulders, false)
	env.toggle("Enhanced Visuals", functions.setEnhanced, false)
	env.slider("Brightness", functions.setBrightness, 0, 6, math.clamp(math.floor(services.Lighting.Brightness * 10 + 0.5) / 10, 0, 6), true)
	env.slider("Color Strength", functions.setColorStrength, 0, 5, 0, true)

	local water = world.section("Water")
	water.button("Water GodMode", functions.waterGodMode)
	water.button("Better Water", functions.betterWater)
	water.toggle("Walk On Water", functions.setWalkWater, false)
	water.toggle("Remove Water", functions.setHideWater, false)

	state.worldReady = true
end

-- items
do
    local source = [==[
local LooseObjectTeleport = {}
local services, remotes = ...

local UIS = services.UserInputService
local RunService = services.RunService
local TweenService = services.TweenService
local GuiService = services.GuiService
local ContextActionService = services.ContextActionService
local Players = services.Players
local ReplicatedStorage = services.ReplicatedStorage

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = Player:GetMouse()

local ClientIsDragging = remotes.ClientIsDragging

local function NewSignal()
    local sig = { _listeners = {} }
    function sig:Connect(fn)
        local id = {}
        self._listeners[id] = fn
        return { Disconnect = function() self._listeners[id] = nil end }
    end
    function sig:Wait()
        local co = coroutine.running()
        local conn
        conn = self:Connect(function(...)
            conn:Disconnect()
            task.spawn(co, ...)
        end)
        return coroutine.yield()
    end
    function sig:_Fire(...)
        for _, fn in pairs(self._listeners) do
            task.spawn(fn, ...)
        end
    end
    return sig
end

local Settings = {
    -- teleport
    OwnershipTimeout = 1,
    FallbackWait = 0.5,
    PreFireWait = 0.05,
    PostObjectDelay = 0.1,
    ProximityRadius = 10,

    -- selection
    SelectionColor = Color3.fromRGB(33, 84, 185),
    SelectionBorder = Color3.fromRGB(111, 142, 207),
    OutlineThickness = 0.05, -- original outline thickness
    FillTransparency = 0.88, -- subtle fill
    WireFill = 0.55, --Fill on selected wires (outline follows the wire)
    LassoFill = 0.85,
    LassoCorner = 9, -- same roundness as the UI rows
    LassoBorder = 1,

    -- sorting
    StackX = 5,
    StackY = 1,
    StackZ = 2,
    StackPadding = 0.1,
    PyramidMode = false,

    -- behaviour
    KeepSelected = false,
    ReturnToOrigin = true,
    MatchPlankSize = true,
    TruckTp = false,

    -- delete
    DeleteDelay = 0.72, --Seconds between delete requests (server rate limit). Edit here to change it.
}

local State = {
    SelectedObjects = {},
    SelectionBoxes = {},
    HoverBoxes = setmetatable({}, {__mode = "k"}),
    Connections = {},
    IsBusy = false,
    BatchCancelled = false,

    ClickSelectMode = false,
    GroupSelectMode = false,
    LassoMode = false,
    LassoDragging = false,
    LassoStartPos = nil,
    LassoGui = nil,
    LassoFrame = nil,
    TpBtn = nil,

    DeleteMode = false,
    DeleteCategory = "Everything",
    LastSkipNotify = 0,
    DeleteBusy = false,
    DeleteCancel = false,
    DeleteArmedAt = 0,

    StackMode = false,
    StackPreviewParts = {},
    StackPreviewBoxes = {},
    StackPreviewConn = nil,
    StackStartBtn = nil,
    StackRotation = CFrame.new(),
    ItemRotation = CFrame.new(),

    Library = nil,
    BatchCompleted = NewSignal(),
}

local TapPos, TapTarget = nil, nil

-- cursor
local CrossRef
local function GetAimPos()
    if not (CrossRef and CrossRef.Parent) then
        local gui = Player:FindFirstChild("PlayerGui") and Player.PlayerGui:FindFirstChild("TargetGui")
        CrossRef = gui and gui:FindFirstChild("Cross") or nil
    end
    local gui = CrossRef and CrossRef:FindFirstAncestorOfClass("ScreenGui")
    if CrossRef and gui and gui.Enabled then
        -- inset
        local point = CrossRef.AbsolutePosition + CrossRef.AbsoluteSize * CrossRef.AnchorPoint
        return point + GuiService:GetGuiInset()
    end
    if UIS.MouseEnabled and not UIS.TouchEnabled then
        return UIS:GetMouseLocation()
    end
    return TapPos or (Camera.ViewportSize / 2)
end

local function TapRay()
    local pos = State.StackMode and GetAimPos() or TapPos or (Camera.ViewportSize / 2)
    return Camera:ViewportPointToRay(pos.X, pos.Y)
end

-- exclude
local function BuildRayExclude()
    local exclude = {}
    if Player.Character then table.insert(exclude, Player.Character) end
    for _, preview in ipairs(State.StackPreviewParts) do
        table.insert(exclude, preview)
    end
    return exclude
end

local function TapRaycast()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = BuildRayExclude()
    local ray = TapRay()
    return workspace:Raycast(ray.Origin, ray.Direction * 500, params), ray
end

local function GetItemName(model)
    if not model then return nil end
    local iv = model:FindFirstChild("ItemName")
    return (iv and iv.Value ~= "") and iv.Value or model.Name
end

local function GetOwnerIdentity(model)
    if not model then return nil end
    local ownerValue = model:FindFirstChild("Owner")
    if ownerValue then
        local val = ownerValue.Value
        if typeof(val) == "Instance" and val:IsA("Player") then return val.Name end
        return tostring(val)
    end
    return nil
end

local function GetModelSignature(model)
    local mainPart = model:FindFirstChild("Main") or model:FindFirstChildWhichIsA("BasePart")
    local mainClass = mainPart and mainPart.ClassName or "nil"
    local childKeys = {}
    for _, child in ipairs(model:GetChildren()) do
        if child.Name == "Type" then continue end
        table.insert(childKeys, child.ClassName .. ":" .. child.Name)
    end
    table.sort(childKeys)
    return mainClass .. "|" .. table.concat(childKeys, ",")
end

local function GetTreeClass(model)
    local tc = model:FindFirstChild("TreeClass")
    return tc and tostring(tc.Value) or nil
end

-- delete mode
local deleteCategories = {
    "Everything", "Structures", "Blueprints", "Wires", "Placed Wires", "Boxed Wires", "Furniture",
    "Items", "Gifts", "Vehicles", "Loose Items",
}

-- wire kind
local function GetWireKind(model)
    if not model then return nil end
    local t = model:FindFirstChild("Type")
    if not (t and t.Value == "Wire") then return nil end
    return model:FindFirstChild("PurchasedBoxItemName") and "boxed" or "placed"
end

local function IsGiftModel(model)
    local name = model.Name:lower()
    local typeVal = model:FindFirstChild("Type")
    local t = typeVal and tostring(typeVal.Value):lower() or ""
    return name:find("gift") ~= nil or name:find("present") ~= nil
        or t:find("gift") ~= nil or t:find("present") ~= nil
end

-- model
local function DeleteTopModel(inst)
    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return nil end
    while inst and inst.Parent and inst.Parent ~= playerModels do
        inst = inst.Parent
    end
    if inst and inst.Parent == playerModels and inst:IsA("Model") then
        return inst
    end
    return nil
end

local function DeleteCategoryMatches(model)
    local typeVal = model:FindFirstChild("Type")
    local t = typeVal and typeVal.Value
    local cat = State.DeleteCategory

    if cat == "Everything" then
        return true
    elseif cat == "Structures" then
        return t == "Structure"
    elseif cat == "Blueprints" then
        return t == "Blueprint"
    elseif cat == "Wires" then
        return t == "Wire"
    elseif cat == "Placed Wires" then
        return GetWireKind(model) == "placed"
    elseif cat == "Boxed Wires" then
        return GetWireKind(model) == "boxed"
    elseif cat == "Furniture" then
        return t == "Furniture"
    elseif cat == "Items" then
        return t == "Tool"
    elseif cat == "Gifts" then
        return IsGiftModel(model)
    elseif cat == "Vehicles" then
        return t == "Vehicle" or t == "Vehicle Spot"
    elseif cat == "Loose Items" then
        return t == "Loose Item"
    end
    return true
end

-- own items
local function getDeleteData(target)
    if not target or not target:IsA("BasePart") then return nil end
    if Player.Character and target:IsDescendantOf(Player.Character) then return nil end
    local model = DeleteTopModel(target)
    if not model then return nil end
    if GetOwnerIdentity(model) ~= Player.Name then return nil end
    if not DeleteCategoryMatches(model) then
        return nil
    end
    local main = model:FindFirstChild("Main") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not main then return nil end
    return main, model.Name, model
end

local function getObjectData(target)
    if State.DeleteMode then return getDeleteData(target) end
    if not target or not target:IsA("BasePart") or target.Anchored then return nil end
    if target:IsDescendantOf(Player.Character) then return nil end

    local current = target.Parent
    while current and current ~= workspace do
        if current:IsA("Model") then
            local typeVal = current:FindFirstChild("Type")
            if typeVal and (typeVal.Value == "Vehicle" or typeVal.Value == "Structure")
            and not current:FindFirstChild("PurchasedBoxItemName") then
                return nil
            end
        end
        current = current.Parent
    end

    local model = target:FindFirstAncestorOfClass("Model")
    local main = (model and model:FindFirstChild("Main")) or target
    if main:IsA("BasePart") and not main.Anchored then
        return main, (model and model.Name or target.Name), model
    end
    return nil
end

local function FindTapTarget()
    local center = TapPos or (Camera.ViewportSize / 2)
    local offsets = {
        Vector2.new(0, 0),
        Vector2.new(6, 0), Vector2.new(-6, 0), Vector2.new(0, 6), Vector2.new(0, -6),
    }
    local exclude = {}
    if Player.Character then table.insert(exclude, Player.Character) end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = exclude
    for _, off in ipairs(offsets) do
        local p = center + off
        local ray = Camera:ViewportPointToRay(p.X, p.Y)
        local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
        if result and getObjectData(result.Instance) then
            return result.Instance
        end
    end
    return nil
end

local function NewSelectionBox(adornee, thickness, fillTransparency)
    local box = Instance.new("SelectionBox")
    box.Color3 = Settings.SelectionBorder
    box.SurfaceColor3 = Settings.SelectionColor
    box.LineThickness = thickness
    box.SurfaceTransparency = fillTransparency
    box.Adornee = adornee
    box.Parent = game:GetService("CoreGui")
    return box
end

-- wire selection
local wireHighlightCap = 28 -- roblox renders about 31 Highlights at once
local wireBoxCap = 3000 -- most part boxes kept on screen for wires
local activeWireHighlights = 0
local activeWireBoxes = 0

local function IsWireModel(inst)
    if not inst or not inst:IsA("Model") then return false end
    local t = inst:FindFirstChild("Type")
    return t ~= nil and t.Value == "Wire"
end

-- wire outline
local function NewWireSelection(model)
    local sel = { IsWire = true, Boxes = {}, Alive = true }

    local parts = {}
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(parts, d) end
    end

    if (activeWireBoxes + #parts) <= wireBoxCap then
        for _, part in ipairs(parts) do
            table.insert(sel.Boxes, NewSelectionBox(part, Settings.OutlineThickness, 1))
        end
        activeWireBoxes += #sel.Boxes
    elseif activeWireHighlights < wireHighlightCap then
        local hl = Instance.new("Highlight")
        hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillTransparency = 1
        hl.OutlineColor = Settings.SelectionBorder
        hl.OutlineTransparency = 0
        hl.Parent = game:GetService("CoreGui")
        sel.Highlight = hl
        activeWireHighlights += 1
    end

    function sel:Restyle()
        if self.Highlight then
            self.Highlight.OutlineColor = Settings.SelectionBorder
        end
        for _, b in ipairs(self.Boxes) do
            b.Color3 = Settings.SelectionBorder
            b.SurfaceColor3 = Settings.SelectionColor
            b.LineThickness = Settings.OutlineThickness
            b.SurfaceTransparency = 1
        end
    end

    function sel:Destroy()
        if not self.Alive then return end
        self.Alive = false
        if self.Highlight then
            self.Highlight:Destroy()
            self.Highlight = nil
            activeWireHighlights = math.max(0, activeWireHighlights - 1)
        end
        for _, b in ipairs(self.Boxes) do b:Destroy() end
        activeWireBoxes = math.max(0, activeWireBoxes - #self.Boxes)
        self.Boxes = {}
    end

    return sel
end

local function UpdateVisuals()
    local wanted = {}
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then wanted[obj] = true end
    end

    for obj, box in pairs(State.SelectionBoxes) do
        if not wanted[obj] then
            box:Destroy()
            State.SelectionBoxes[obj] = nil
        end
    end

    for obj in pairs(wanted) do
        if not State.SelectionBoxes[obj] then
            -- same selection in every mode
            local top = DeleteTopModel(obj)
            if IsWireModel(top) then
                State.SelectionBoxes[obj] = NewWireSelection(top)
            else
                State.SelectionBoxes[obj] = NewSelectionBox(obj, Settings.OutlineThickness, Settings.FillTransparency)
            end
        end
    end

end

local function GetDynamicDelay()
    local samples = {}
    local last = workspace.DistributedGameTime
    for _ = 1, 5 do
        RunService.Heartbeat:Wait()
        local now = workspace.DistributedGameTime
        if now ~= last then
            table.insert(samples, now - last)
            last = now
        end
    end
    local avg = if #samples > 0
        then (function() local s = 0 for _, v in ipairs(samples) do s += v end return s / #samples end)()
        else 1/20

    return math.clamp(avg * 20, 0.5, 1)
end

local function PlayerAlignedCFrame(position, root)
    local look = root.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    if flatLook.Magnitude < 0.001 then
        flatLook = Vector3.new(0, 0, -1)
    end
    flatLook = flatLook.Unit
    local yaw = math.atan2(-flatLook.X, -flatLook.Z)
    return CFrame.new(position) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(90), 0, 0)
end

local function FindLastInteraction(model)
    local ownerFolder = model:FindFirstChild("Owner")
    if ownerFolder then
        local li = ownerFolder:FindFirstChild("LastInteraction")
        if li then return li end
    end
    return model:FindFirstChild("LastInteraction")
end

local function TeleportSingle(target, goalCF, root)
    if not target or not target.Parent then return end

    local model = target:FindFirstAncestorOfClass("Model") or target.Parent
    local lastInteracted = FindLastInteraction(model)

    local flat = (root.Position - target.Position) * Vector3.new(1, 0, 1)
    if flat.Magnitude > Settings.ProximityRadius then
        root.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
    end

    local ownerFolder = model:FindFirstChild("Owner")
    local ownerString = ownerFolder and ownerFolder:FindFirstChild("OwnerString")
    if ownerString and ownerString.Value ~= Player.Name then
        local maxAttempts = 5
        local baseDelay = GetDynamicDelay()

        for attempt = 1, maxAttempts do
            local deadline = tick() + (baseDelay * attempt)
            while tick() < deadline do
                pcall(ClientIsDragging.FireServer, ClientIsDragging, model)
                task.wait()
            end

            if target and target.Parent then
                target.CFrame = goalCF
            end
            task.wait(0.2)

            local dist = (target.Position - goalCF.Position).Magnitude
            if dist < 2 then break end
        end

        task.wait(Settings.PostObjectDelay)
        return
    end

    task.wait(Settings.PreFireWait)

    if lastInteracted then
        local co = coroutine.running()
        local fired = false

        local conn = lastInteracted:GetPropertyChangedSignal("Value"):Connect(function()
            if not fired then
                fired = true
                task.spawn(co)
            end
        end)

        local fireLoop = task.spawn(function()
            local deadline = tick() + Settings.OwnershipTimeout

            local ok, err = pcall(function()
                while not fired and tick() < deadline do
                    ClientIsDragging:FireServer(model)
                    task.wait()
                end
            end)

            if not fired then
                fired = true
                task.spawn(co)
                if not ok then
                    warn(("[LOT] FireServer errored on '%s': %s")
                        :format(model.Name, tostring(err)))
                else
                    warn(("[LOT] LastInteraction on '%s' never changed within %.1fs - proceeding anyway.")
                        :format(model.Name, Settings.OwnershipTimeout))
                end
            end
        end)

        coroutine.yield()
        conn:Disconnect()
        pcall(task.cancel, fireLoop)
    else
        warn(("[LOT] No Owner.LastInteraction found on '%s' - using fallback wait."):format(model.Name))
        local deadline = tick() + Settings.FallbackWait
        while tick() < deadline do
            local ok, err = pcall(ClientIsDragging.FireServer, ClientIsDragging, model)
            if not ok then
                warn(("[LOT] Fallback FireServer errored on '%s': %s"):format(model.Name, tostring(err)))
                break
            end
            task.wait()
        end
    end

    if target and target.Parent then
        target.CFrame = goalCF
    end

    task.wait(Settings.PostObjectDelay)
end

local function NotifyItems(text)
    if State.Library then State.Library:Notify("Items", text) end
end

local function OwnedByMe(part)
    if type(isnetworkowner) == "function" then
        local ok, res = pcall(isnetworkowner, part)
        if ok then return res end
    end
    return part.ReceiveAge == 0
end

-- truck
local function FindTruck()
    local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then return nil, "Sit in the truck first." end

    local playerModels = workspace:FindFirstChild("PlayerModels")
    local model = seat
    while model and model.Parent ~= playerModels do model = model.Parent end
    if not (model and model:IsA("Model")) then
        return nil, "Not a vehicle."
    end

    local info = model:FindFirstChild("BedInfo")
    local cf = info and info:FindFirstChild("CFrame")
    local size = info and info:FindFirstChild("Size")
    if not (cf and size and model.PrimaryPart) then
        return nil, "No cargo bed."
    end
    return { model = model, bedCF = cf.Value, bedSize = size.Value }
end

local truckConfig = {
    GroupRadius = 6, -- group radius
    ArriveRadius = 3, -- arrive radius
    FixDistance = 1.5, -- fix distance
    FixTilt = 0.97, -- fix tilt
    StraySlack = 4, -- stray slack
    Settle = 0.2, -- settle
    FixSettle = 0.5, -- fix settle
    MaxVisits = 3, -- max visits
}

local function Flat(v) return Vector3.new(v.X, 0, v.Z) end

local function ZeroVelocity(part)
    part.AssemblyLinearVelocity = Vector3.zero
    part.AssemblyAngularVelocity = Vector3.zero
end

-- hold
local function StartTruckSession(model, homeCF)
    local main = model.PrimaryPart
    local pivotOffset = main.CFrame:ToObjectSpace(model:GetPivot())
    local session = { hold = homeCF }

    local holdConn = RunService.Heartbeat:Connect(function()
        if model.Parent then
            model:PivotTo(session.hold * pivotOffset)
            ZeroVelocity(main)
        end
    end)

    local noclipParts = {}
    for _, root in ipairs({ model, Player.Character }) do
        for _, v in ipairs(root:GetDescendants()) do
            if v:IsA("BasePart") and v.CanCollide then
                v.CanCollide = false
                table.insert(noclipParts, v)
            end
        end
    end
    local noclipConn = RunService.Stepped:Connect(function()
        for _, v in ipairs(noclipParts) do
            if v.Parent and v.CanCollide then v.CanCollide = false end
        end
    end)

    local savedOcclusion
    pcall(function()
        savedOcclusion = Player.DevCameraOcclusionMode
        Player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    end)

    function session:Stop()
        self.hold = homeCF
        task.wait(Settings.PostObjectDelay) -- wait
        holdConn:Disconnect()
        noclipConn:Disconnect()
        for _, v in ipairs(noclipParts) do
            if v.Parent then v.CanCollide = true end
        end
        pcall(function()
            if savedOcclusion then Player.DevCameraOcclusionMode = savedOcclusion end
        end)
    end

    return session
end

-- run batch
local function RunTruckBatch(jobs, onHover)
    local truck, err = FindTruck()
    if not truck then
        NotifyItems(err)
        State.BatchCompleted:_Fire(false, 0)
        return false
    end

    local model, bedCF, bedSize = truck.model, truck.bedCF, truck.bedSize
    local homeCF = model.PrimaryPart.CFrame
    local _, yaw = homeCF:ToOrientation()
    local upright = CFrame.Angles(0, yaw, 0) -- upright
    local flipped = CFrame.Angles(0, yaw, math.pi) -- flipped
    local bandHalf = math.max(bedSize.Y / 2 - 0.5, 1.5)

    State.IsBusy = true
    State.BatchCancelled = false
    local session = StartTruckSession(model, homeCF)

    local hoverOnly = onHover ~= nil -- hover only
    local held, recent, failed = {}, {}, 0 -- held
    local lastPos = homeCF.Position

    -- goal
    local stackCenter = Vector3.zero
    for _, job in ipairs(jobs) do stackCenter += job.goalCF.Position end
    stackCenter /= math.max(#jobs, 1)
    local stackRadius = truckConfig.StraySlack
    for _, job in ipairs(jobs) do
        stackRadius = math.max(stackRadius,
            Flat(job.goalCF.Position - stackCenter).Magnitude + truckConfig.StraySlack)
    end

    local function StillSeated()
        local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        return model.Parent and hum and hum.SeatPart
    end

    local function Send(job)
        if hoverOnly then
            onHover(job) -- hover
        else
            job.target.CFrame = job.goalCF
            ZeroVelocity(job.target)
            table.insert(recent, job)
        end
        job.done = true
        held[job] = nil
    end

    -- claim
    local function TryClaim(job, sendNow)
        local p = job.target
        local reached = if p.Anchored then hoverOnly else OwnedByMe(p) -- anchored
        if reached then
            if sendNow then Send(job) else held[job] = true end
            return true
        end
        held[job] = nil
        return false
    end

    local function SendHeld(list)
        for _, job in ipairs(list) do
            if held[job] and job.target.Parent then Send(job) end
        end
    end

    -- confirm
    local function ConfirmArrival()
        if #recent == 0 then return end
        for _ = 1, 3 do
            task.wait(truckConfig.Settle)
            local allThere = true
            for _, job in ipairs(recent) do
                local p = job.target
                if p.Parent and (p.Position - job.goalCF.Position).Magnitude > truckConfig.ArriveRadius then
                    allThere = false
                    p.CFrame = job.goalCF
                    ZeroVelocity(p)
                end
            end
            if allThere then break end
        end
        table.clear(recent)
    end

    -- plan
    local function PlanVisit(pending)
        -- closest
        local anchor, best = pending[1].target, math.huge
        for _, job in ipairs(pending) do
            local d = (job.target.Position - lastPos).Magnitude
            if d < best then anchor, best = job.target, d end
        end

        -- group
        local toBed = upright * bedCF.Rotation
        local ordered = table.clone(pending)
        table.sort(ordered, function(a, b)
            return (a.target.Position - anchor.Position).Magnitude < (b.target.Position - anchor.Position).Magnitude
        end)

        local cluster = {}
        local loX, hiX, loZ, hiZ = math.huge, -math.huge, math.huge, -math.huge
        local minBottom, maxTop = math.huge, -math.huge
        for _, job in ipairs(ordered) do
            local p = job.target
            local rel = toBed:VectorToObjectSpace(p.Position)
            local nLoX, nHiX = math.min(loX, rel.X), math.max(hiX, rel.X)
            local nLoZ, nHiZ = math.min(loZ, rel.Z), math.max(hiZ, rel.Z)
            local fits = (nHiX - nLoX) <= bedSize.X - 1
                and (nHiZ - nLoZ) <= bedSize.Z - 1
                and math.abs(p.Position.Y - anchor.Position.Y) <= bandHalf
            if #cluster == 0 or fits then
                table.insert(cluster, job)
                loX, hiX, loZ, hiZ = nLoX, nHiX, nLoZ, nHiZ
                minBottom = math.min(minBottom, p.Position.Y - p.Size.Y / 2)
                maxTop = math.max(maxTop, p.Position.Y + p.Size.Y / 2)
            end
        end

        -- center
        local mid = toBed:VectorToWorldSpace(Vector3.new((loX + hiX) / 2, 0, (loZ + hiZ) / 2))
        local center = Vector3.new(mid.X, 0, mid.Z)

        -- first visit
        local attempt = 0
        for _, job in ipairs(cluster) do attempt = math.max(attempt, job.tries or 0) end

        local rot, bedY
        if attempt == 0 and (maxTop - minBottom) <= bedSize.Y - 0.4 then
            rot, bedY = flipped, minBottom + 0.2 + bedSize.Y / 2 -- bottom
        elseif attempt <= 1 then
            rot, bedY = flipped, (minBottom + maxTop) / 2 -- center
        else
            rot, bedY = upright, minBottom - 0.2 + bedSize.Y / 2 -- upright
        end

        local bedPos = Vector3.new(center.X, bedY, center.Z)
        return cluster, CFrame.new(bedPos - rot:VectorToWorldSpace(bedCF.Position)) * rot, bedPos
    end

    -- collect
    local function Collect(list, sendNow, countFailures, quick)
        -- pacing
        local settle = Settings.PreFireWait
        local maxDwell = quick and Settings.OwnershipTimeout / 2 or Settings.OwnershipTimeout

        for _ = 1, #list * 3 + 10 do
            if State.BatchCancelled then return end
            if not StillSeated() then
                NotifyItems("Left the seat.")
                State.BatchCancelled = true
                return
            end

            local pending = {}
            for _, job in ipairs(list) do
                if job.target.Parent and not job.skipped and not job.done
                    and not (quick and job.quickMiss) and not TryClaim(job, sendNow or hoverOnly) then
                    table.insert(pending, job)
                end
            end
            if #pending == 0 then
                if sendNow then ConfirmArrival() end
                return
            end

            local cluster, scoopCF, bedPos = PlanVisit(pending)
            session.hold = scoopCF
            lastPos = bedPos

            -- arrive
            task.wait(settle)
            local deadline = tick() + maxDwell
            repeat
                local all = true
                for _, job in ipairs(cluster) do
                    if not held[job] and not job.done and job.target.Parent
                        and not TryClaim(job, sendNow) then
                        all = false
                    end
                end
                if all then break end
                RunService.Heartbeat:Wait()
            until tick() > deadline or State.BatchCancelled

            for _, job in ipairs(cluster) do
                if not held[job] and not job.done and job.target.Parent then
                    if quick then
                        job.quickMiss = true
                    else
                        job.tries = (job.tries or 0) + 1
                        if job.tries >= truckConfig.MaxVisits then
                            job.skipped = true
                            if countFailures then failed += 1 end
                        end
                    end
                end
            end

            if hoverOnly then SendHeld(cluster) end -- delete chunk
            if sendNow then ConfirmArrival() end
        end
    end

    local function Requeue(list, full)
        for _, job in ipairs(list) do
            job.done, job.quickMiss = false, nil
            if full then job.tries, job.skipped = 0, nil end
            held[job] = nil
        end
    end

    -- place
    local function OwnThenPlace(list, countFailures)
        Collect(list, false, countFailures)
        if State.BatchCancelled then return false end
        SendHeld(list)
        ConfirmArrival()
        return true
    end

    local function NotGrouped()
        local list = {}
        for _, job in ipairs(jobs) do
            local p = job.target
            if p.Parent and not job.skipped
                and (p.Position - job.goalCF.Position).Magnitude > truckConfig.GroupRadius then
                table.insert(list, job)
            end
        end
        return list
    end

    local function Misplaced()
        local list = {}
        for _, job in ipairs(jobs) do
            local p = job.target
            if job.done and p.Parent then
                local off = (p.Position - job.goalCF.Position).Magnitude > truckConfig.FixDistance
                local tilt = p.CFrame.UpVector:Dot(job.goalCF.UpVector) < truckConfig.FixTilt
                if off or tilt then table.insert(list, job) end
            end
        end
        return list
    end

    local function Strays()
        local list = {}
        for _, job in ipairs(jobs) do
            local p = job.target
            if p.Parent and Flat(p.Position - stackCenter).Magnitude > stackRadius then
                table.insert(list, job)
            end
        end
        return list
    end

    local ok, runErr = pcall(function()
        if hoverOnly then
            Collect(jobs, false, true) -- collect
            return
        end

        -- gather
        for pass = 1, 6 do
            if State.BatchCancelled then return end
            local todo = NotGrouped()
            if #todo == 0 then break end
            Requeue(todo)
            Collect(todo, true, pass >= 3, pass < 3)
        end
        if State.BatchCancelled then return end

        Requeue(jobs) -- requeue
        for _, job in ipairs(jobs) do job.tries = 0 end

        -- own and drop
        if not OwnThenPlace(jobs, true) then return end

        -- fix
        for _ = 1, 3 do
            task.wait(truckConfig.FixSettle)
            local bad = Misplaced()
            if #bad == 0 then break end
            Requeue(bad, true)
            if not OwnThenPlace(bad, false) then return end
        end

        -- strays
        for _ = 1, 2 do
            local strays = Strays()
            if #strays == 0 or State.BatchCancelled then break end
            Requeue(strays, true)
            if not OwnThenPlace(strays, false) then return end
        end

        local outside = #Strays()
        if outside > 0 then
            NotifyItems(("%d outside the stack."):format(outside))
        end
    end)
    if not ok then warn("[LOT] Truck Tp error: " .. tostring(runErr)) end

    session:Stop()
    State.IsBusy = false
    if failed > 0 then
        NotifyItems(("%d not grabbed."):format(failed))
    end

    local success = ok and not State.BatchCancelled
    State.BatchCompleted:_Fire(success, #jobs)
    return success
end

local function RunBatch(jobs, returnToOrigin)
    if returnToOrigin == nil then
        returnToOrigin = Settings.ReturnToOrigin
    end

    if #jobs == 0 then
        State.BatchCompleted:_Fire(true, 0)
        return true
    end

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not root then
        State.BatchCompleted:_Fire(false, 0)
        return false
    end

    if Settings.TruckTp then
        return RunTruckBatch(jobs)
    end

    State.IsBusy = true
    State.BatchCancelled = false

    local savedCFrame = root.CFrame

    for _, job in ipairs(jobs) do
        if State.BatchCancelled then break end
        if job.target and job.target.Parent then
            local ok, err = pcall(TeleportSingle, job.target, job.goalCF, root)
            if not ok then
                warn(("[LOT] TeleportSingle failed, skipping object: %s"):format(tostring(err)))
            end
        end
    end

    if returnToOrigin and root and root.Parent then
        root.CFrame = savedCFrame
    end

    State.IsBusy = false

    local success = not State.BatchCancelled
    State.BatchCompleted:_Fire(success, #jobs)
    return success
end

local function InitLassoGui()
    if State.LassoGui then State.LassoGui:Destroy() end
    local sg = Instance.new("ScreenGui")
    sg.Name = "LassoDragGui"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = game:GetService("CoreGui")

    local frame = Instance.new("Frame")
    frame.BackgroundColor3 = Settings.SelectionColor
    frame.BackgroundTransparency = Settings.LassoFill
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.ZIndex = 10
    frame.Parent = sg

    -- rounded corners like the UI rows
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, Settings.LassoCorner)
    corner.Parent = frame

    -- thin border like the UI rows
    local stroke = Instance.new("UIStroke")
    stroke.Color = Settings.SelectionBorder
    stroke.Thickness = Settings.LassoBorder
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = frame

    State.LassoGui = sg
    State.LassoFrame = frame
end

local function UpdateLassoFrame(currentPos)
    if not State.LassoFrame or not State.LassoStartPos then return end
    local minX = math.min(State.LassoStartPos.X, currentPos.X)
    local minY = math.min(State.LassoStartPos.Y, currentPos.Y)
    local maxX = math.max(State.LassoStartPos.X, currentPos.X)
    local maxY = math.max(State.LassoStartPos.Y, currentPos.Y)
    State.LassoFrame.Position = UDim2.fromOffset(minX, minY)
    State.LassoFrame.Size = UDim2.fromOffset(maxX - minX, maxY - minY)
    State.LassoFrame.Visible = true
end

local function SelectObjectsInLassoRect(startPos, endPos)
    local minX = math.min(startPos.X, endPos.X)
    local minY = math.min(startPos.Y, endPos.Y)
    local maxX = math.max(startPos.X, endPos.X)
    local maxY = math.max(startPos.Y, endPos.Y)
    if (maxX - minX) < 6 or (maxY - minY) < 6 then return end

    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return end

    local inset = GuiService:GetGuiInset()
    local selectedSet, seen, added = {}, {}, {}
    for _, o in ipairs(State.SelectedObjects) do selectedSet[o] = true end

    for _, obj in ipairs(playerModels:GetDescendants()) do
        if obj:IsA("BasePart") then
            local main = getObjectData(obj)
            if main and not seen[main] then
                seen[main] = true
                local screenPos, onScreen = Camera:WorldToScreenPoint(main.Position)
                local sx, sy = screenPos.X + inset.X, screenPos.Y + inset.Y
                if onScreen and screenPos.Z > 0 and sx >= minX and sx <= maxX and sy >= minY and sy <= maxY then
                    if selectedSet[main] then
                        selectedSet[main] = nil
                    else
                        selectedSet[main] = true
                        table.insert(added, main)
                    end
                end
            end
        end
    end

    local result = {}
    for _, o in ipairs(State.SelectedObjects) do
        if selectedSet[o] then table.insert(result, o) end
    end
    for _, o in ipairs(added) do table.insert(result, o) end
    State.SelectedObjects = result

    UpdateVisuals()
end

-- drag select preview
local lassoPreviewTransparency = 0.45

local function ClearLassoPreview()
    if State.LassoPreview then
        for _, adorn in pairs(State.LassoPreview) do adorn:Destroy() end
    end
    State.LassoPreview = {}
    State.LassoCandidates = nil
end

local function BuildLassoCandidates()
    local list, seen = {}, {}
    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return list end
    for _, obj in ipairs(playerModels:GetDescendants()) do
        if obj:IsA("BasePart") then
            local main = getObjectData(obj)
            if main and not seen[main] then
                seen[main] = true
                table.insert(list, main)
            end
        end
    end
    return list
end

local function UpdateLassoPreview(startPos, curPos)
    State.LassoPreview = State.LassoPreview or {}
    local preview = State.LassoPreview

    local minX = math.min(startPos.X, curPos.X)
    local minY = math.min(startPos.Y, curPos.Y)
    local maxX = math.max(startPos.X, curPos.X)
    local maxY = math.max(startPos.Y, curPos.Y)
    local bigEnough = (maxX - minX) >= 6 and (maxY - minY) >= 6

    if bigEnough and not State.LassoCandidates then
        State.LassoCandidates = BuildLassoCandidates()
    end

    local inRect = {}
    if bigEnough then
        local inset = GuiService:GetGuiInset()
        for _, main in ipairs(State.LassoCandidates) do
            if main.Parent then
                local screenPos, onScreen = Camera:WorldToScreenPoint(main.Position)
                local sx, sy = screenPos.X + inset.X, screenPos.Y + inset.Y
                if onScreen and screenPos.Z > 0 and sx >= minX and sx <= maxX and sy >= minY and sy <= maxY then
                    inRect[main] = true
                end
            end
        end
    end

    for main, adorn in pairs(preview) do
        if not inRect[main] then
            adorn:Destroy()
            preview[main] = nil
        end
    end
    for main in pairs(inRect) do
        if not preview[main] then
            local a = Instance.new("BoxHandleAdornment")
            a.Name = "LassoPreview"
            a.Adornee = main
            a.Size = main.Size
            a.ZIndex = 0
            a.Transparency = lassoPreviewTransparency
            a.Color3 = Settings.SelectionBorder
            a.Parent = game:GetService("CoreGui")
            preview[main] = a
        end
    end
end

-- drag select
local lassoAction = "ItemsLassoSelect"

local function LassoPointerPos(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(input.Position.X, input.Position.Y) + GuiService:GetGuiInset()
    end
    return UIS:GetMouseLocation()
end

local function UnbindLasso()
    ContextActionService:UnbindAction(lassoAction)
    if State.LassoUpdateConn then
        State.LassoUpdateConn:Disconnect()
        State.LassoUpdateConn = nil
    end
    State.LassoDragging = false
    State.LassoInput = nil
    if State.LassoFrame then State.LassoFrame.Visible = false end
    ClearLassoPreview()
end

local function BindLasso()
    UnbindLasso()
    if not State.LassoFrame then InitLassoGui() end

    -- follow
    State.LassoUpdateConn = RunService.RenderStepped:Connect(function()
        if State.LassoDragging and State.LassoInput then
            State.LassoLastPos = LassoPointerPos(State.LassoInput)
            UpdateLassoFrame(State.LassoLastPos)
            UpdateLassoPreview(State.LassoStartPos, State.LassoLastPos)
        end
    end)

    -- priority
    ContextActionService:BindActionAtPriority(lassoAction, function(_, inputState, input)
        local sink = Enum.ContextActionResult.Sink

        if inputState == Enum.UserInputState.Begin then
            if State.LassoDragging then return sink end
            State.LassoDragging = true
            State.LassoInput = input
            State.LassoStartPos = LassoPointerPos(input)
            State.LassoLastPos = State.LassoStartPos
            return sink
        end

        local mine = State.LassoDragging and State.LassoInput
            and input.UserInputType == State.LassoInput.UserInputType
            and (input.UserInputType ~= Enum.UserInputType.Touch or input == State.LassoInput)
        if not mine then return sink end

        if inputState == Enum.UserInputState.End then
            local endPos = LassoPointerPos(input)
            State.LassoDragging = false
            State.LassoInput = nil
            if State.LassoFrame then State.LassoFrame.Visible = false end
            ClearLassoPreview()
            SelectObjectsInLassoRect(State.LassoStartPos, endPos)
        elseif inputState == Enum.UserInputState.Cancel then
            State.LassoDragging = false
            State.LassoInput = nil
            if State.LassoFrame then State.LassoFrame.Visible = false end
            ClearLassoPreview()
        end
        return sink
    end, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1)
end

local function GetMainPartSizeY(model)
    local main = model:FindFirstChild("Main") or model:FindFirstChildWhichIsA("BasePart")
    if not main then return nil end
    return math.round(main.Size.Y * 100) / 100
end

local function AllSelectedSameType()
    if #State.SelectedObjects == 0 then return false, "Nothing selected." end
    local refName, refSig, refTreeClass, refSizeY
    for _, obj in ipairs(State.SelectedObjects) do
        if not (obj and obj.Parent) then continue end
        local model = obj:FindFirstAncestorOfClass("Model")
        local name = model and GetItemName(model) or obj.Name
        local sig = model and GetModelSignature(model) or (obj.ClassName .. ":" .. obj.Name)
        local treeClass = model and GetTreeClass(model) or nil
        local sizeY = model and GetMainPartSizeY(model) or nil

        if not refName then
            refName = name; refSig = sig
            refTreeClass = treeClass; refSizeY = sizeY
        else
            if name ~= refName or sig ~= refSig then
                return false, "Mixed items."
            end
            if treeClass ~= refTreeClass then
                return false, "Mixed wood."
            end
            if sizeY ~= nil and refSizeY ~= nil then
                if Settings.MatchPlankSize and math.abs(sizeY - refSizeY) > 1 then
                    return false, "Mixed sizes."
                end
            end
        end
    end
    return true, "OK"
end

local function GetStackPositions(origin, itemSize, countX, countY, countZ, totalItems, stackRotation)
    stackRotation = stackRotation or CFrame.new()
    local stepX = itemSize.X + Settings.StackPadding
    local stepY = itemSize.Y
    local stepZ = itemSize.Z + Settings.StackPadding

    local raw = {}
    for y = 0, countY - 1 do
        for z = 0, countZ - 1 do
            for x = 0, countX - 1 do
                table.insert(raw, Vector3.new(x * stepX, y * stepY, z * stepZ))
                if #raw >= totalItems then break end
            end
            if #raw >= totalItems then break end
        end
        if #raw >= totalItems then break end
    end

    local sumX, sumZ = 0, 0
    for _, p in ipairs(raw) do sumX += p.X; sumZ += p.Z end
    local cx = sumX / #raw
    local cz = sumZ / #raw

    local positions = {}
    for _, p in ipairs(raw) do
        local centered = Vector3.new(p.X - cx, p.Y, p.Z - cz)
        table.insert(positions, origin + stackRotation:VectorToWorldSpace(centered))
    end
    return positions
end

local function GetPyramidCapacity(countX, countZ)
    local total, layer = 0, 0
    while true do
        local lx = countX - layer
        local lz = countZ - layer
        if lx <= 0 or lz <= 0 then break end
        total += lx * lz
        layer += 1
    end
    return math.max(total, 1)
end

local function GetPyramidPositions(origin, itemSize, countX, countZ, totalItems, stackRotation)
    stackRotation = stackRotation or CFrame.new()
    local stepX = itemSize.X + Settings.StackPadding
    local stepY = itemSize.Y
    local stepZ = itemSize.Z + Settings.StackPadding

    local raw = {}
    local layer = 0

    while #raw < totalItems do
        local lx = countX - layer
        local lz = countZ - layer
        if lx <= 0 or lz <= 0 then break end

        local offsetX = layer * stepX * 0.5
        local offsetZ = layer * stepZ * 0.5

        for z = 0, lz - 1 do
            for x = 0, lx - 1 do
                table.insert(raw, Vector3.new(
                    x * stepX + offsetX,
                    layer * stepY,
                    z * stepZ + offsetZ
                ))
                if #raw >= totalItems then break end
            end
            if #raw >= totalItems then break end
        end
        layer += 1
    end

    local sumX, sumZ = 0, 0
    for _, p in ipairs(raw) do sumX += p.X; sumZ += p.Z end
    local cx = sumX / #raw
    local cz = sumZ / #raw

    local positions = {}
    for _, p in ipairs(raw) do
        local centered = Vector3.new(p.X - cx, p.Y, p.Z - cz)
        table.insert(positions, origin + stackRotation:VectorToWorldSpace(centered))
    end
    return positions
end

-- capacity
local function GetStackCount()
    local capacity = Settings.PyramidMode
        and GetPyramidCapacity(Settings.StackX, Settings.StackZ)
        or (Settings.StackX * Settings.StackY * Settings.StackZ)
    return math.min(capacity, #State.SelectedObjects)
end

-- first item
local function GetReferenceItem()
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then
            local model = obj:FindFirstAncestorOfClass("Model") or obj.Parent
            local _, bbSize = model:GetBoundingBox()
            return model, obj.Size, bbSize
        end
    end
end

-- positions
local function GetLayoutPositions(origin, itemSize, count, stackRotation)
    if Settings.PyramidMode then
        return GetPyramidPositions(origin, itemSize, Settings.StackX, Settings.StackZ, count, stackRotation)
    end
    return GetStackPositions(origin, itemSize, Settings.StackX, Settings.StackY, Settings.StackZ, count, stackRotation)
end

local function ClearStackPreview()
    if State.StackPreviewConn then State.StackPreviewConn:Disconnect() State.StackPreviewConn = nil end
    for _, box in ipairs(State.StackPreviewBoxes) do if box and box.Parent then box:Destroy() end end
    State.StackPreviewBoxes = {}
    for _, p in ipairs(State.StackPreviewParts) do if p and p.Parent then p:Destroy() end end
    State.StackPreviewParts = {}
end

local function SetTpBtnLabel(label)
    if State.TpBtn and State.TpBtn.SetText then
        State.TpBtn:SetText(label)
    end
end

local function SetStackBtnLabel(label)
    if State.StackStartBtn and State.StackStartBtn.SetText then
        State.StackStartBtn:SetText(label)
    end
end

local function StopStackMode(silent)
    State.StackMode = false
    State.StackRotation = CFrame.new()
    State.ItemRotation = CFrame.new()
    ClearStackPreview()
    if not silent then
        SetStackBtnLabel("Start")
    end
end

local function RotatedBoundingSize(size, rotation)
    local c1 = rotation.RightVector
    local c2 = rotation.UpVector
    local c3 = -rotation.LookVector
    return Vector3.new(
        math.abs(c1.X)*size.X + math.abs(c2.X)*size.Y + math.abs(c3.X)*size.Z,
        math.abs(c1.Y)*size.X + math.abs(c2.Y)*size.Y + math.abs(c3.Y)*size.Z,
        math.abs(c1.Z)*size.X + math.abs(c2.Z)*size.Y + math.abs(c3.Z)*size.Z
    )
end

local function StartStackMode()
    if State.StackMode then StopStackMode() return end
    if State.DeleteMode then
        NotifyItems("Turn off Delete Mode.")
        return
    end

    local ok, why = AllSelectedSameType()
    if not ok then
        if State.Library then State.Library:Notify("Items", why) end
        return
    end

    local refModel, refSize, refBBSize = GetReferenceItem()
    if not refModel then return end

    ClearStackPreview()

    local function AddPreview()
        local clone = refModel:Clone()
        for _, desc in ipairs(clone:GetDescendants()) do
            if desc:IsA("BasePart") then
                desc.Transparency = 0.55
                desc.Anchored = true
                desc.CanCollide = false
                desc.CanTouch = false
                desc.CastShadow = false
            end
        end
        clone.PrimaryPart = clone:FindFirstChild("Main") or clone:FindFirstChildWhichIsA("BasePart")
        clone.Parent = workspace
        table.insert(State.StackPreviewParts, clone)
        table.insert(State.StackPreviewBoxes, NewSelectionBox(clone, Settings.OutlineThickness, Settings.FillTransparency))
    end

    local function RemovePreview()
        local clone = table.remove(State.StackPreviewParts)
        local box = table.remove(State.StackPreviewBoxes)
        if box then box:Destroy() end
        if clone then clone:Destroy() end
    end

    -- preview
    local function SyncPreviewCount()
        local want = GetStackCount()
        while #State.StackPreviewParts < want do AddPreview() end
        while #State.StackPreviewParts > want do RemovePreview() end
    end

    State.StackMode = true
    SetStackBtnLabel("Stop")

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    State.StackPreviewConn = RunService.RenderStepped:Connect(function()
        if not State.StackMode then return end

        SyncPreviewCount()
        rayParams.FilterDescendantsInstances = BuildRayExclude()
        local unitRay = TapRay()
        local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, rayParams)

        local itemSize = RotatedBoundingSize(refSize, State.ItemRotation)
        local origin = result
            and (result.Position + Vector3.new(0, RotatedBoundingSize(refBBSize, State.ItemRotation).Y * 0.5, 0))
            or (unitRay.Origin + unitRay.Direction * 40)

        local positions = GetLayoutPositions(origin, itemSize, #State.StackPreviewParts, State.StackRotation)
        for i, preview in ipairs(State.StackPreviewParts) do
            if positions[i] then
                preview:PivotTo(CFrame.new(positions[i]) * State.StackRotation * State.ItemRotation)
            end
        end
    end)
end

local function PerformStackExecute(hitPos)
    if not State.StackMode then return end
    if not AllSelectedSameType() then StopStackMode() return end

    local refModel, refSize, refBBSize = GetReferenceItem()
    if not refModel then StopStackMode() return end

    local stackCount = GetStackCount()
    local stackRot = State.StackRotation
    local itemRot = State.ItemRotation

    local origin = hitPos + Vector3.new(0, RotatedBoundingSize(refBBSize, itemRot).Y * 0.5, 0)
    local goals = GetLayoutPositions(origin, RotatedBoundingSize(refSize, itemRot), stackCount, stackRot)

    StopStackMode(true)

    local jobs = {}
    for i = 1, stackCount do
        local obj = State.SelectedObjects[i]
        if obj and obj.Parent then
            table.insert(jobs, {
                target = obj,
                goalCF = CFrame.new(goals[i] or origin) * stackRot * itemRot,
            })
        end
    end

    task.spawn(function()
        SetStackBtnLabel("Stop")
        RunBatch(jobs)
        SetStackBtnLabel("Start")
        if not Settings.KeepSelected then State.SelectedObjects = {} end
        UpdateVisuals()
    end)
end

local function PerformSingleSelect()
    local main = getObjectData(TapTarget)
    if main then
        local idx = table.find(State.SelectedObjects, main)
        if not idx then
            table.insert(State.SelectedObjects, main)
        else
            table.remove(State.SelectedObjects, idx)
        end
        UpdateVisuals()
    end
end

-- group select key
local function GetGroupKey(model)
    if not model then return nil end
    for _, childName in ipairs({ "PurchasedBoxItemName", "BoxItemName", "ItemName", "TreeClass" }) do
        local v = model:FindFirstChild(childName)
        if v and v.Value ~= nil and tostring(v.Value) ~= "" then
            return childName .. ":" .. tostring(v.Value)
        end
    end
    return nil
end

local function PerformGroupSelect()
    local _, _, targetModel = getObjectData(TapTarget)
    if not targetModel then return end
    targetModel = DeleteTopModel(targetModel) or targetModel

    local targetKey = GetGroupKey(targetModel)
    if not targetKey then return end
    local targetOwnerIden = GetOwnerIdentity(targetModel)

    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return end

    local selectedSet = {}
    for _, o in ipairs(State.SelectedObjects) do selectedSet[o] = true end

    local seen, added = {}, {}
    for _, obj in ipairs(playerModels:GetChildren()) do
        if obj:IsA("Model")
            and GetOwnerIdentity(obj) == targetOwnerIden
            and GetGroupKey(obj) == targetKey
        then
            local rawPart = obj:FindFirstChild("Main") or obj:FindFirstChildWhichIsA("BasePart")
            if rawPart then
                local main = getObjectData(rawPart)
                if main and not seen[main] then
                    seen[main] = true
                    if selectedSet[main] then
                        selectedSet[main] = nil
                    else
                        selectedSet[main] = true
                        table.insert(added, main)
                    end
                end
            end
        end
    end

    local result = {}
    for _, o in ipairs(State.SelectedObjects) do
        if selectedSet[o] then table.insert(result, o) end
    end
    for _, o in ipairs(added) do table.insert(result, o) end
    State.SelectedObjects = result

    UpdateVisuals()
end

local function PerformClear()
    if State.StackMode then StopStackMode() end
    State.SelectedObjects = {}
    State.BatchCancelled = true
    UpdateVisuals()
end

local DeleteBtn

local function ResetDeleteArm()
    State.DeleteArmedAt = 0
    if DeleteBtn then DeleteBtn:SetText("Delete") end
end

-- destroy
local function PerformDelete()
    if State.DeleteBusy then
        State.DeleteCancel = true
        return
    end
    if not State.DeleteMode then
        NotifyItems("Turn on Delete Mode.")
        return
    end

    local models, seen = {}, {}
    for _, part in ipairs(State.SelectedObjects) do
        local model = part and DeleteTopModel(part)
        if model and not seen[model] then
            seen[model] = true
            table.insert(models, model)
        end
    end
    if #models == 0 then
        NotifyItems("Nothing selected.")
        return
    end

    -- confirm
    if State.DeleteArmedAt == 0 or tick() - State.DeleteArmedAt > 5 then
        State.DeleteArmedAt = tick()
        if DeleteBtn then DeleteBtn:SetText("Confirm " .. #models) end
        NotifyItems(("Press again to delete %d."):format(#models))
        local armed = State.DeleteArmedAt
        task.delay(5.1, function()
            if State.DeleteArmedAt == armed and not State.DeleteBusy then
                ResetDeleteArm()
            end
        end)
        return
    end
    ResetDeleteArm()

    State.DeleteBusy = true
    State.DeleteCancel = false
    if DeleteBtn then DeleteBtn:SetText("Stop") end

    task.spawn(function()
        local remote = remotes.DestroyStructure
        local pending = models

        local function Gone(m) return not m:IsDescendantOf(workspace) end

        -- progress (must be defined before anything that calls UpdateProgress)
        local progress = State.Library and State.Library.Progress and State.Library:Progress("Items", ("Deleting %d"):format(#pending))
        local function UpdateProgress()
            if not progress then return end
            local gone = 0
            for _, m in ipairs(models) do
                if Gone(m) then gone += 1 end
            end
            pcall(progress.SetProgress, progress, gone / math.max(#models, 1))
        end

        -- delay
        local lastFire, nextUpdate = 0, 0
        local function WaitForSlot()
            while not State.DeleteCancel and tick() - lastFire < Settings.DeleteDelay do
                -- keep the bar moving
                if tick() >= nextUpdate then
                    nextUpdate = tick() + 0.1
                    UpdateProgress()
                end
                task.wait()
            end
        end

        -- selection
        local released = {}
        local function ReleaseSelection(m)
            if released[m] then return end
            released[m] = true
            local kept, changed = {}, false
            for _, o in ipairs(State.SelectedObjects) do
                local top = o and o.Parent and DeleteTopModel(o)
                if top and not released[top] then
                    table.insert(kept, o)
                else
                    changed = true
                end
            end
            if changed then
                State.SelectedObjects = kept
                UpdateVisuals()
            end
        end

        local function Fire(m)
            WaitForSlot()
            if State.DeleteCancel or Gone(m) then return end
            lastFire = tick()
            pcall(remote.FireServer, remote, m)
        end

        -- watch every item
        local watchers = {}
        for _, m in ipairs(models) do
            table.insert(watchers, m.AncestryChanged:Connect(function()
                if Gone(m) then ReleaseSelection(m) end
            end))
        end

        -- retry
        local pass, idle = 0, 0
        while #pending > 0 and not State.DeleteCancel do
            pass += 1
            local before = #pending

            for _, m in ipairs(pending) do
                if State.DeleteCancel then break end
                if not Gone(m) then Fire(m) end
            end

            -- wait
            WaitForSlot()

            local left = {}
            for _, m in ipairs(pending) do
                if not Gone(m) then
                    table.insert(left, m)
                else
                    ReleaseSelection(m)
                end
            end
            pending = left
            UpdateProgress()

            if #pending == before then idle += 1 else idle = 0 end
            if #pending > 0 and not State.DeleteCancel and idle == 5 then
                NotifyItems(("%d stuck. Press Stop to quit."):format(#pending))
            end
        end

        -- remaining
        for _, model in ipairs(pending) do
            local t = model:FindFirstChild("Type")
            warn(("[Delete] still in world: %s | Type=%s | Owner=%s"):format(
                model.Name, t and tostring(t.Value) or "?", tostring(GetOwnerIdentity(model))))
        end

        if progress then progress:Close() end
        for _, w in ipairs(watchers) do w:Disconnect() end

        local deleted = #models - #pending
        local cancelled = State.DeleteCancel
        State.DeleteBusy = false
        State.DeleteCancel = false

        -- filter
        local keep = {}
        for _, part in ipairs(State.SelectedObjects) do
            if part and part:IsDescendantOf(workspace) then table.insert(keep, part) end
        end
        State.SelectedObjects = keep
        UpdateVisuals()

        if DeleteBtn then DeleteBtn:SetText("Delete") end
        if cancelled then
            NotifyItems(("Stopped. %d deleted."):format(deleted))
        elseif #pending > 0 then
            NotifyItems(("Deleted %d, %d failed."):format(deleted, #pending))
        else
            NotifyItems(("Deleted %d."):format(deleted))
        end
    end)
end

local function PerformExecute()
    if State.IsBusy then
        State.BatchCancelled = true
        return
    end

    if State.DeleteMode then
        NotifyItems("Turn off Delete Mode.")
        return
    end

    if #State.SelectedObjects == 0 or not Player.Character then return end
    local char = Player.Character
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local finalPos = root.Position

    local jobs = {}
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then
            table.insert(jobs, {
                target = obj,
                goalCF = PlayerAlignedCFrame(finalPos, root)
            })
        end
    end

    task.spawn(function()
        SetTpBtnLabel("Stop")
        RunBatch(jobs)

        SetTpBtnLabel("Start")
        if not Settings.KeepSelected then State.SelectedObjects = {} end
        UpdateVisuals()
    end)
end

function LooseObjectTeleport.Select(part)
    assert(typeof(part) == "Instance" and part:IsA("BasePart"), "LOT.Select: expected BasePart")
    if State.IsBusy then warn("LOT.Select: ignored - batch running.") return end
    if not table.find(State.SelectedObjects, part) then
        table.insert(State.SelectedObjects, part)
        UpdateVisuals()
    end
end

function LooseObjectTeleport.Deselect(part)
    local idx = table.find(State.SelectedObjects, part)
    if idx then table.remove(State.SelectedObjects, idx) UpdateVisuals() end
end

function LooseObjectTeleport.Clear()
    PerformClear()
end

function LooseObjectTeleport.TeleportTo(goalCF, returnToOrigin)
    assert(typeof(goalCF) == "CFrame", "LOT.TeleportTo: expected CFrame")
    if #State.SelectedObjects == 0 then return false end
    if State.IsBusy then warn("LOT.TeleportTo: ignored - batch running.") return false end
    local jobs = {}
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then table.insert(jobs, { target = obj, goalCF = goalCF }) end
    end
    local success = RunBatch(jobs, returnToOrigin)
    State.SelectedObjects = {}
    UpdateVisuals()
    return success
end

function LooseObjectTeleport.TeleportObjectTo(part, goalCF, returnToOrigin)
    assert(typeof(part) == "Instance" and part:IsA("BasePart"), "LOT.TeleportObjectTo: expected BasePart")
    assert(typeof(goalCF) == "CFrame", "LOT.TeleportObjectTo: expected CFrame")
    if State.IsBusy then warn("LOT.TeleportObjectTo: ignored - batch running.") return false end
    return RunBatch({ { target = part, goalCF = goalCF } }, returnToOrigin)
end

function LooseObjectTeleport.TeleportMany(jobs, returnToOrigin)
    assert(type(jobs) == "table", "LOT.TeleportMany: expected table of jobs")
    if State.IsBusy then warn("LOT.TeleportMany: ignored - batch running.") return false end
    return RunBatch(jobs, returnToOrigin)
end

function LooseObjectTeleport.WaitForBatch()
    if not State.IsBusy then return true, 0 end
    return State.BatchCompleted:Wait()
end

function LooseObjectTeleport.IsBusy()
    return State.IsBusy
end

function LooseObjectTeleport.GetQueueSize()
    return #State.SelectedObjects
end

LooseObjectTeleport.BatchCompleted = nil

function LooseObjectTeleport.Init(Tab, LibraryInstance)
    State.Library = LibraryInstance
    LooseObjectTeleport.BatchCompleted = State.BatchCompleted

    for _, conn in ipairs(State.Connections) do conn:Disconnect() end
    State.Connections = {}
    UnbindLasso()
    InitLassoGui()

    local ClickToggle, GroupToggle, LassoToggle

    local function DisableOtherSelectionModes(except)
        if except ~= "click" and State.ClickSelectMode then
            State.ClickSelectMode = false
            if ClickToggle then ClickToggle:SetState(false) end
        end
        if except ~= "group" and State.GroupSelectMode then
            State.GroupSelectMode = false
            if GroupToggle then GroupToggle:SetState(false) end
        end
        if except ~= "lasso" and State.LassoMode then
            State.LassoMode = false
            State.LassoDragging = false
            if State.LassoFrame then State.LassoFrame.Visible = false end
            if LassoToggle then LassoToggle:SetState(false) end
        end
    end

    -- selection tools
    Tab:CreateSection("Selection Tools")
    ClickToggle = Tab:CreateToggle("Click Selection", false, function(val)
        State.ClickSelectMode = val
        if val then DisableOtherSelectionModes("click") end
    end)
    GroupToggle = Tab:CreateToggle("Group Selection", false, function(val)
        State.GroupSelectMode = val
        if val then DisableOtherSelectionModes("group") end
    end)
    LassoToggle = Tab:CreateToggle("Lasso Selection", false, function(val)
        State.LassoMode = val
        if val then
            DisableOtherSelectionModes("lasso")
            BindLasso()
        else
            UnbindLasso()
        end
    end)

    Tab:CreateToggle("Truck Tp", false, function(val)
        Settings.TruckTp = val
        if val then NotifyItems("Sit in the truck.") end
    end):AddTooltip("Uses your truck to take ownership of everything in the bed and teleport the whole batch at once. You must be sitting in the truck.")

    local MainRow = Tab:CreateRow()
    MainRow:CreateAction("Clear Selection", "Clear", PerformClear)
    State.TpBtn = MainRow:CreateAction("Teleport Selection", "Start", function()
        task.spawn(PerformExecute)
    end)


    -- sorting
    Tab:CreateSection("Sorting")
    Tab:CreateSlider("X", 1, 40, Settings.StackX, function(val) Settings.StackX = val end)
    Tab:CreateSlider("Y", 1, 20, Settings.StackY, function(val) Settings.StackY = val end)
    Tab:CreateSlider("Z", 1, 40, Settings.StackZ, function(val) Settings.StackZ = val end)
    Tab:CreateSlider("Padding (tenths)", 0, 10, math.floor(Settings.StackPadding * 10 + 0.5), function(val)
        Settings.StackPadding = val / 10
    end)

    local StackRow = Tab:CreateRow()
    State.StackStartBtn = StackRow:CreateAction("Sort Selected Objects", "Start", function()
        if State.StackMode then
            StopStackMode()
        elseif State.IsBusy then
            State.BatchCancelled = true
        else
            StartStackMode()
        end
    end)

    Tab:CreateAction("Place Stack", "Place", function()
        if not State.StackMode or State.IsBusy then return end
        local result, ray = TapRaycast()
        local hit = result and result.Position or (ray.Origin + ray.Direction * 40)
        task.spawn(PerformStackExecute, hit)
    end)
    Tab:CreateAction("Rotate (X)", "Rotate", function()
        if State.StackMode then
            State.ItemRotation = State.ItemRotation * CFrame.Angles(0, math.rad(90), 0)
        end
    end)
    Tab:CreateAction("Rotate (Y)", "Rotate", function()
        if State.StackMode then
            State.ItemRotation = State.ItemRotation * CFrame.Angles(math.rad(90), 0, 0)
        end
    end)
    Tab:CreateToggle("Pyramid Sorter", false, function(val)
        Settings.PyramidMode = val
    end):AddTooltip("Stacks objects into a pyramid shape. Y layer is unused in pyramid mode.")

    -- delete
    Tab:CreateSection("Delete")
    Tab:CreateToggle("Delete Mode", false, function(val)
        if State.StackMode then StopStackMode(true) end
        State.SelectedObjects = {}
        UpdateVisuals()
        State.DeleteMode = val
        ResetDeleteArm()
    end):AddTooltip("While on, the selection tools pick your own items in the chosen category. Press Delete Selected twice to confirm.")

    Tab:CreateDropdown("Category", deleteCategories, State.DeleteCategory, function(val)
        State.DeleteCategory = val
        State.SelectedObjects = {}
        UpdateVisuals()
        ResetDeleteArm()
    end)

    local DeleteRow = Tab:CreateRow()
    DeleteBtn = DeleteRow:CreateAction("Delete Selected", "Delete", function()
        task.spawn(PerformDelete)
    end)

    -- settings
    Tab:CreateSection("Settings")
    Tab:CreateToggle("Keep Selection After TP", false, function(val)
        Settings.KeepSelected = val
    end)
    Tab:CreateToggle("Return To Origin After TP", true, function(val)
        Settings.ReturnToOrigin = val
    end)
    Tab:CreateToggle("Match Plank Y Size (Group Select)", true, function(val)
        Settings.MatchPlankSize = val
    end):AddTooltip("When on, group selection only picks planks within 1 stud of the target's Y size. When off, Y size is ignored.")
    Tab:CreateSlider("Ownership Timeout (s)", 1, 6, Settings.OwnershipTimeout, function(val)
        Settings.OwnershipTimeout = val
    end):AddTooltip("Max amount of seconds to attempt obtaining ownership of the object.")


    -- tap
    local tapStart, tapTime, tapKind, tapInput
    local lastAct = 0

    table.insert(State.Connections, UIS.InputBegan:Connect(function(input, processed)
        if processed then return end
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
        tapKind = kind
        tapInput = input
        tapStart = Vector2.new(input.Position.X, input.Position.Y)
        tapTime = tick()
    end))

    table.insert(State.Connections, UIS.InputEnded:Connect(function(input)
        if input.UserInputType ~= tapKind then return end
        if tapKind == Enum.UserInputType.Touch and input ~= tapInput then return end
        tapKind = nil
        if State.IsBusy then return end
        if not (State.StackMode or State.GroupSelectMode or State.ClickSelectMode) then return end
        local pos = Vector2.new(input.Position.X, input.Position.Y)
        if (pos - tapStart).Magnitude > 25 or tick() - tapTime > 0.6 then return end
        if tick() - lastAct < 0.2 then return end
        lastAct = tick()
        TapPos = pos + GuiService:GetGuiInset()
        if State.StackMode then return end
        TapTarget = FindTapTarget()
        if State.GroupSelectMode then
            task.spawn(PerformGroupSelect)
        elseif State.ClickSelectMode then
            PerformSingleSelect()
        end
    end))

    UpdateVisuals()
end

-- boxes made here follow the selection style
function LooseObjectTeleport.NewHoverBox()
    local box = NewSelectionBox(nil, Settings.OutlineThickness, Settings.FillTransparency)
    State.HoverBoxes[box] = true
    return box
end

function LooseObjectTeleport.GetSelectionStyle()
    return {
        Color = Settings.SelectionColor,
        Border = Settings.SelectionBorder,
        Outline = Settings.OutlineThickness,
        Fill = Settings.FillTransparency,
    }
end

-- selection style
function LooseObjectTeleport.SetSelectionStyle(st)
    if type(st) ~= "table" then return end
    Settings.SelectionColor = st.Color or Settings.SelectionColor
    Settings.SelectionBorder = st.Border or Settings.SelectionBorder
    Settings.OutlineThickness = st.Outline or Settings.OutlineThickness
    Settings.FillTransparency = st.Fill or Settings.FillTransparency
    Settings.LassoFill = st.LassoFill or Settings.LassoFill
    Settings.LassoCorner = st.LassoCorner or Settings.LassoCorner
    Settings.LassoBorder = st.LassoBorder or Settings.LassoBorder

    local function restyle(box)
        if type(box) == "table" then
            if box.Restyle then box:Restyle() end
        elseif box and box.Parent then
            box.Color3 = Settings.SelectionBorder
            box.SurfaceColor3 = Settings.SelectionColor
            box.LineThickness = Settings.OutlineThickness
            box.SurfaceTransparency = Settings.FillTransparency
        end
    end
    for _, box in pairs(State.SelectionBoxes) do restyle(box) end
    for _, box in ipairs(State.StackPreviewBoxes) do restyle(box) end
    for box in pairs(State.HoverBoxes) do
        if box.Parent then restyle(box) end
    end

    -- rebuild the drag box unless it is being dragged right now
    if not State.LassoDragging then
        InitLassoGui()
    end
end

function LooseObjectTeleport.Unload()
    StopStackMode(true)
    UnbindLasso()
    for _, conn in ipairs(State.Connections) do conn:Disconnect() end
    for _, v in pairs(State.SelectionBoxes) do v:Destroy() end
    for box in pairs(State.HoverBoxes) do box:Destroy() end
    if State.LassoGui then State.LassoGui:Destroy() end
end

return LooseObjectTeleport
]==]

    local tab = ui.category("Items")
    local cur
    local null = setmetatable({}, {__index = function() return function(self) return self end end})

    local function sec()
        if not cur then cur = tab.section("Items") end
        return cur
    end

    local api = {}

    function api:CreateSection(name)
        cur = tab.section(tostring(name))
        return null
    end

    function api:CreateRow()
        return self
    end

    function api:CreateToggle(title, default, cb)
        local state = default == true
        local t = sec().toggle(title, function(v)
            state = v and true or false
            if cb then cb(state) end
        end, default == true or nil)
        local obj = {}
        function obj:SetState(v)
            v = v and true or false
            if state == v then return end -- guard
            t:ChangeState(v)
        end
        function obj:GetState() return state end
        function obj:AddTooltip() return self end
        return obj
    end

    function api:CreateAction(title, btnText, cb)
        local obj = {}
        -- label
        local function label(t)
            if t == "Stop" then return "Abort " .. title end
            local n = type(t) == "string" and t:match("^Confirm%s+(.+)$")
            if n then return "Confirm " .. title .. " (" .. n .. ")" end
            return title
        end
        local b = sec().button(label(btnText), function()
            if cb then cb() end
        end, true)
        if b and b.text then
            b.text.TextSize = 13
            b.text.TextTruncate = Enum.TextTruncate.AtEnd
        end
        function obj:SetText(t)
            if b and b.text then b.text.Text = label(t) end
        end
        function obj:SetFullText(t)
            if b and b.text then b.text.Text = t end
        end
        function obj:AddTooltip() return self end
        return obj
    end

    function api:CreateDropdown(title, options, default, cb)
        local list = {}
        for _, o in ipairs(options) do table.insert(list, o) end
        local d = sec().dropdown(title, function(v)
            if cb then cb(v) end
        end, list)
        if d and default then
            pcall(function() d:Set(default, true) end)
        end
        local obj = {}
        function obj:AddTooltip() return self end
        return obj
    end

    function api:CreateSlider(title, min, max, default, cb)
        default = math.clamp(tonumber(default) or min, min, max)
        sec().slider(title, function(v)
            if cb then cb(tonumber(v)) end
        end, min, max, default, true)
        local obj = {}
        function obj:AddTooltip() return self end
        return obj
    end

    for _, name in ipairs({"CreateToggle", "CreateAction", "CreateSlider", "CreateDropdown"}) do
        local fn = api[name]
        api[name] = function(self, ...)
            local ok, res = pcall(fn, self, ...)
            if ok then return res end
            warn("[items] " .. name .. " failed: " .. tostring(res))
            return null
        end
    end

    local lib = {}
    function lib:Notify(title, text)
        ui.notify("notify", tostring(text), 3, nil, {Title = ui.pickTitle(title)})
    end
    function lib:Progress(title, text)
        return ui.notify("notify", tostring(text), 0, nil, {Progress = true, Title = ui.pickTitle(title)})
    end

    task.spawn(function()
        local ok, module = pcall(function() return loadstring(source)(services, remotes) end)
        if ok and module then
            lotModule = module
            library.ApplySelectionStyle = function()
                pcall(module.SetSelectionStyle, library.SelectionStyle)
            end
            library.ApplySelectionStyle()
            local ok2, err = pcall(module.Init, api, lib)
            if not ok2 then warn("[items] init failed: " .. tostring(err)) end
        else
            warn("[items] load failed: " .. tostring(module))
        end
    end)
end

-- shop
local ShopSource = [===[local ShopModule = {}
local services, remotes = ...

local function Notify(title, text, duration)
    if ShopModule.NotifyHandler then
        ShopModule.NotifyHandler(title, text, duration)
    end
end

local function NewProgress(label, total)
    total = math.max(total or 0, 1)
    local startedAt = tick()
    local handle
    if ShopModule.ProgressHandler then
        local ok, h = pcall(ShopModule.ProgressHandler, label, ("Purchased 0/%d, %d left"):format(total, total))
        if ok then handle = h end
    end
    local P = {}
    function P.Update(n)
        if not handle then return end
        n = math.clamp(n, 0, total)
        pcall(handle.SetText, handle, ("Purchased %d/%d, %d left"):format(n, total, total - n))
        pcall(handle.SetProgress, handle, math.min(n / total, 0.999))
    end
    function P.Finish(completed, n)
        if not handle then return end
        if completed then
            pcall(handle.Finish, handle, ("%s Completed in %.1f seconds"):format(label, tick() - startedAt), 3, true)
        else
            pcall(handle.Finish, handle, ("%s Stopped: %d/%d"):format(label, math.clamp(n or 0, 0, total), total), 3, false)
        end
    end
    return P
end

local Players = services.Players
local ReplicatedStorage = services.ReplicatedStorage
local StarterGui = services.StarterGui
local Player = Players.LocalPlayer

local lotModuleRef = nil

function ShopModule.SetLOT(lot)
    lotModuleRef = lot
end

local shopItemList = nil
local cachedFunds = nil

local quickPurchase = false
local quickNeedsNear = false
local isBuying = false
local cancelBuy = false

local function QuickStays()
    return quickPurchase and not quickNeedsNear
end

local allowNuclearReset = false

local NPCs = {
    Thom = workspace.Stores.WoodRUs.Thom,
    Corey = workspace.Stores.FurnitureStore.Corey,
    Jenny = workspace.Stores.CarStore.Jenny,
    Bob = workspace.Stores.ShackShop.Bob,
    Timothy = workspace.Stores.FineArt.Timothy,
    Lincoln = workspace.Stores.LogicStore.Lincoln,
}

local Remote = remotes.PlayerChatted
local PromptChat = remotes.PromptChat
local SetChattingValue = remotes.SetChattingValue
local Interact = remotes.ClientInteracted

local StoreConfigs = {
    WoodRUs = {
        NPCName = "Thom",
        PlayerBuyCF = CFrame.new(262.1, 3.2, 64.8),
    },
    FurnitureStore = {
        NPCName = "Corey",
        PlayerBuyCF = CFrame.new(481.4, 3.2, -1712.5),
    },
    CarStore = {
        NPCName = "Jenny",
        PlayerBuyCF = CFrame.new(524.9, 3.2, -1466.6),
    },
    ShackShop = {
        NPCName = "Bob",
        PlayerBuyCF = CFrame.new(256.7, 8.4, -2546.7),
    },
    FineArt = {
        NPCName = "Timothy",
        PlayerBuyCF = CFrame.new(5232.4, -166.0, 737.3),
    },
    LogicStore = {
        NPCName = "Lincoln",
        PlayerBuyCF = CFrame.new(4598.4, 7.0, -778.4),
    },
}

local CounterCache = {}

local function GetCounterPart(storeName)
    if CounterCache[storeName] ~= nil then
        return CounterCache[storeName] or nil
    end

    local config = StoreConfigs[storeName]
    if not config then CounterCache[storeName] = false; return nil end

    local npc = NPCs[config.NPCName]
    local store = npc and npc.Parent
    if not store then CounterCache[storeName] = false; return nil end

    local counter = store:FindFirstChild("Counter")
    if not counter then CounterCache[storeName] = false; return nil end

    local part
    if counter:IsA("BasePart") then
        part = counter
    elseif counter:IsA("Model") then
        part = counter.PrimaryPart
        if not part then
            for _, desc in ipairs(counter:GetDescendants()) do
                if desc:IsA("BasePart") then part = desc; break end
            end
        end
    end

    CounterCache[storeName] = part or false
    return part or nil
end

local function ComputeDropCF(storeName, mainPart)
    local counterPart = GetCounterPart(storeName)
    if not counterPart then return nil end

    local up = counterPart.CFrame.UpVector
    local surfaceTop = counterPart.Position + up * (counterPart.Size.Y / 2)
    local itemRise = mainPart and (mainPart.Size.Y / 2) or 0
    return CFrame.new(surfaceTop + up * (itemRise + 0.05))
end

-- is this item (a model in workspace.PlayerModels) owned by us?
local function IsMine(model)
    local o = model:FindFirstChild("Owner")
    if not o then return false end
    local okV, v = pcall(function() return o.Value end)
    if okV then
        if typeof(v) == "Instance" then return v == Player end
        if v ~= nil and tostring(v) == Player.Name then return true end
    end
    local s = o:FindFirstChild("OwnerString")
    return s ~= nil and s.Value == Player.Name
end

-- our items on the counter
local function FindOwnedOnCounter(storeName, wide)
    local found = {}
    local counter = GetCounterPart(storeName)
    local pm = workspace:FindFirstChild("PlayerModels")
    if not (counter and pm) then return found end
    local cf, size = counter.CFrame, counter.Size
    for _, m in ipairs(pm:GetChildren()) do
        if m:IsA("Model") then
            local main = m:FindFirstChild("Main") or m.PrimaryPart
            if main and main:IsA("BasePart") then
                local rel = cf:PointToObjectSpace(main.Position)
                -- on the counter, or knocked off it
                local onTop = math.abs(rel.X) <= size.X / 2 + 2 and math.abs(rel.Z) <= size.Z / 2 + 2
                    and rel.Y >= size.Y / 2 - 1 and rel.Y <= size.Y / 2 + 10
                local nearBox = wide and not onTop and m.Name:find("^Box Purchased by") ~= nil
                    and math.abs(rel.X) <= size.X / 2 + 12 and math.abs(rel.Z) <= size.Z / 2 + 12
                    and rel.Y >= -8 and rel.Y <= size.Y / 2 + 12
                if (onTop or nearBox) and IsMine(m) then
                    table.insert(found, main)
                end
            end
        end
    end
    return found
end

local GetFundsRemote = nil

local function FindRemoteRecursive(root, name)
    for _, child in ipairs(root:GetDescendants()) do
        if child.Name == name and child:IsA("RemoteFunction") then
            return child
        end
    end
    return nil
end

local function FetchFunds()
    if not GetFundsRemote then
        GetFundsRemote = FindRemoteRecursive(ReplicatedStorage, "GetFunds")
        if not GetFundsRemote then return nil end
    end
    local ok, result = pcall(function()
        return GetFundsRemote:InvokeServer()
    end)
    if ok and type(result) == "number" then return result end
    return nil
end

local NPCIDs = {}

local fetchSoundId = "215658476"
local mutedSounds = {}
local muteConns = {}
local muteHold = 0

local function MuteSound(s)
    if s:IsA("Sound") and tostring(s.SoundId):find(fetchSoundId, 1, true) then
        if mutedSounds[s] == nil then mutedSounds[s] = s.Volume end
        s.Volume = 0
    end
end

local function BeginFetchMute(npc)
    muteHold = muteHold + 1
    if muteHold == 1 then
        local roots = {workspace, game:GetService("SoundService"), Player:FindFirstChildOfClass("PlayerGui")}
        for _, root in ipairs(roots) do
            table.insert(muteConns, root.DescendantAdded:Connect(function(d)
                if d:IsA("Sound") then
                    MuteSound(d)
                    table.insert(muteConns, d:GetPropertyChangedSignal("SoundId"):Connect(function() MuteSound(d) end))
                end
            end))
        end
        for _, root in ipairs({roots[2], roots[3], Player.Character}) do
            for _, d in ipairs(root:GetDescendants()) do MuteSound(d) end
        end
    end
    if npc and npc.Parent then
        for _, d in ipairs(npc.Parent:GetDescendants()) do MuteSound(d) end
    end
end

local function EndFetchMute()
    task.delay(1.5, function()
        muteHold = muteHold - 1
        if muteHold > 0 then return end
        for _, c in ipairs(muteConns) do c:Disconnect() end
        muteConns = {}
        for s, vol in pairs(mutedSounds) do
            if s.Parent then s.Volume = vol end
        end
        mutedSounds = {}
    end)
end

-- fetch npc Id
local function FetchNPCID(npcName)
    local npc = NPCs[npcName]
    if not npc then return nil end

    pcall(BeginFetchMute, npc)

    if not npc:FindFirstChild("Dialog") then
        Instance.new("Dialog", npc)
    end

    local lastData
    local conn = PromptChat.OnClientEvent:Connect(function(active, chatData)
        if active and chatData and chatData.Character == npc then
            lastData = chatData
        end
    end)

    pcall(function() PromptChat:FireServer(true, npc, npc.Dialog) end)
    local t = tick()
    repeat task.wait(0.03) until lastData or tick() - t > 3
    conn:Disconnect()

    pcall(function() PromptChat:FireServer(false, npc, npc.Dialog) end)
    task.wait(0.1)
    pcall(EndFetchMute)

    if lastData and lastData.Character == npc and lastData.ID then
        NPCIDs[npcName] = lastData.ID
        return lastData.ID
    end

    return nil
end

local function EnsureNPCID(npcName)
    if NPCIDs[npcName] then return NPCIDs[npcName] end
    return FetchNPCID(npcName)
end

local function InvalidateNPCID(npcName)
    NPCIDs[npcName] = nil
end

local fetchingIDs = false

local function FetchAllNPCIDs()
    if fetchingIDs then
        repeat
            task.wait(0.1)
        until not fetchingIDs
        return
    end
    fetchingIDs = true
    pcall(function()
        for name, _ in pairs(NPCs) do
            if not NPCIDs[name] then
                FetchNPCID(name)
                task.wait(0.05)
            end
        end
    end)
    fetchingIDs = false
end

local function FindNearestCashierToItem(mainPart)
    if not mainPart then return nil, nil end
    local itemPos = mainPart.Position
    local bestNPC, bestName, bestDist = nil, nil, math.huge

    for name, npc in pairs(NPCs) do
        local head = npc:FindFirstChild("Head")
        if head then
            local dist = (head.Position - itemPos).Magnitude
            if dist < bestDist then
                bestDist = dist
                bestNPC = npc
                bestName = name
            end
        end
    end

    return bestNPC, bestName
end

local function BuildNPCArg(npcName, npc)
    if not npc then return nil end
    if not npc:FindFirstChild("Dialog") then
        Instance.new("Dialog", npc)
    end
    local id = EnsureNPCID(npcName)
    if not id then return nil end
    return {
        ID = id,
        Character = npc,
        Name = npcName,
        Dialog = npc.Dialog,
    }
end

local function GetNPCArgForItem(storeName, mainPart)
    local config = StoreConfigs[storeName]
    if config then
        local npc = NPCs[config.NPCName]
        if npc then
            local arg = BuildNPCArg(config.NPCName, npc)
            if arg then return arg, config.NPCName end
        end
    end

    if mainPart then
        local proxNPC, proxName = FindNearestCashierToItem(mainPart)
        if proxNPC and proxName then
            local arg = BuildNPCArg(proxName, proxNPC)
            if arg then return arg, proxName end
        end
    end

    return nil, nil
end

local invokeTimeout = 4
local postTimeoutSettle = 0.6
local cleanupEndchats = 3
local cleanupGap = 0.3
local cleanupCallBudget = 1.5

local lastInvokeTimedOut = false

local function SafeInvoke(npcArg, action)
    local co = coroutine.running()
    local done = false
    local timedOut = false

    local fireThread = task.spawn(function()
        pcall(function()
            Remote:InvokeServer(npcArg, action)
        end)
        if not done then
            done = true
            task.spawn(co)
        end
    end)

    task.delay(invokeTimeout, function()
        if not done then
            done = true
            timedOut = true
            pcall(task.cancel, fireThread)
            task.spawn(co)
        end
    end)

    coroutine.yield()
    lastInvokeTimedOut = timedOut

    if timedOut and action ~= "EndChat" then
        task.wait(postTimeoutSettle)
        for _ = 1, cleanupEndchats do
            local cleanupDone = false
            local cleanupThread = task.spawn(function()
                pcall(function() Remote:InvokeServer(npcArg, "EndChat") end)
                cleanupDone = true
            end)
            local cleanupDeadline = tick() + cleanupCallBudget
            while not cleanupDone and tick() < cleanupDeadline do
                task.wait(0.05)
            end
            if not cleanupDone then
                pcall(task.cancel, cleanupThread)
            end
            task.wait(cleanupGap)
        end
    end
end

local SafeInvokeTracked = SafeInvoke

local poePrice = 10009000
local poeTpCf = CFrame.new(1059.4, 17.2, 1130.3)
local poeTimeout = 60
local poeInterval = 0.2

local function PurchasePowerOfEase()
    local funds = FetchFunds()
    if funds == nil then return end
    if funds < poePrice then return end

    FetchAllNPCIDs()

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local returnCF = root.CFrame
    root.CFrame = poeTpCf
    task.wait(0.15)

    local bestDist = math.huge
    local bestNPC, bestName

    for name, npc in pairs(NPCs) do
        local store = npc.Parent
        if store and store:FindFirstChild("Counter") then
            local dist = (store.Counter.CFrame.p - root.Position).Magnitude
            if dist < bestDist then
                bestDist = dist
                bestNPC = npc
                bestName = name
            end
        end
    end

    if not bestNPC then
        root.CFrame = returnCF
        return
    end

    if not bestNPC:FindFirstChild("Dialog") then
        Instance.new("Dialog", bestNPC)
    end

    local npcArg = BuildNPCArg(bestName, bestNPC)
    if not npcArg then
        root.CFrame = returnCF
        return
    end

    local deadline = tick() + poeTimeout

    while tick() < deadline do
        SafeInvoke(npcArg, "Initiate")
        SafeInvoke(npcArg, "ConfirmPurchase")
        SafeInvoke(npcArg, "EndChat")

        local newFunds = FetchFunds()
        if newFunds and newFunds < funds then break end

        task.wait(poeInterval)
    end

    task.wait(0.1)
    local returnChar = Player.Character
    local returnRoot = returnChar and returnChar:FindFirstChild("HumanoidRootPart")
    if returnRoot then returnRoot.CFrame = returnCF end
end

local spamTimeout = 30
local retryAttempt = 8
local purchaseAttempts = 3
local cycleGap = 0.05
local failBackoffAfter = 8
local failBackoffWait = 0.6
local idRefetchAfter = 16
local innerDeadlineTime = 3

local npcFailThreshold = 3
local npcNuclearAfter = 2
local npcFailStreak = {}
local npcResetStreak = {}

local function IsSuccessParent(parent)
    if not parent then return false end
    if parent.Name == "PlayerModels" then return true end
    if parent == Player.Backpack then return true end
    if parent == Player.Character then return true end
    local current = parent
    while current do
        if current.Name == "PlayerModels" then return true end
        current = current.Parent
    end
    return false
end

-- gifts
local Gift = {
    mains = setmetatable({}, { __mode = "k" }), -- main parts of gifts on the shelf
    sent = setmetatable({}, { __mode = "k" }), -- main parts of purchased gifts
    seen = setmetatable({}, { __mode = "k" }), -- gift models that already existed / were claimed
    id = nil, begun = false, track = {}, lines = {}, t0 = 0,
}

function Gift.Log(tag, fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    if not ok then msg = tostring(fmt) end
    if #Gift.lines < 1500 then
        Gift.lines[#Gift.lines + 1] = ("[%7.3f][%s] %s"):format(tick() - Gift.t0, tag, msg)
    end
end

function Gift.Read(inst, name)
    local c = inst:FindFirstChild(name)
    if c and c:IsA("ValueBase") then
        local ok, v = pcall(function() return c.Value end)
        if ok and v ~= nil and v ~= "" then return v end
    end
    return nil
end

-- id of a purchased model
function Gift.PurchasedId(m)
    local v = Gift.Read(m, "PurchasedBoxItemName")
    if v then return tostring(v) end
    if m:FindFirstChild("BoxItemName") then return nil end
    v = Gift.Read(m, "ItemName")
    return v and tostring(v) or nil
end

function Gift.Dump(tag, model)
    local parts = 0
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then parts = parts + 1 end
    end
    Gift.Log(tag, "%q (%s) parent=%s parts=%d", model.Name, model.ClassName, tostring(model.Parent), parts)
    for _, c in ipairs(model:GetChildren()) do
        local extra = ""
        if c:IsA("ValueBase") then
            local ok, v = pcall(function() return c.Value end)
            extra = " = " .. (ok and tostring(v) or "?")
        elseif c:IsA("BasePart") then
            extra = " Anchored=" .. tostring(c.Anchored)
        end
        Gift.Log(tag, "   %s (%s)%s", c.Name, c.ClassName, extra)
    end
end

-- our copies of the gift
function Gift.All()
    local out = {}
    local pm = workspace:FindFirstChild("PlayerModels")
    if not (pm and Gift.id) then return out end
    for _, m in ipairs(pm:GetChildren()) do
        if m:IsA("Model") and Gift.PurchasedId(m) == Gift.id and IsMine(m) then
            table.insert(out, m)
        end
    end
    return out
end

Gift.fresh = {} -- gift models seen ENTERING PlayerModels during this run (strong refs)
Gift.claimed = {} -- fresh models already handed out
Gift.born = {} -- model -> tick() when it entered PlayerModels

function Gift.WatchPM()
    Gift.StopPM()
    Gift.fresh, Gift.claimed, Gift.born = {}, {}, {}
    local pm = workspace:FindFirstChild("PlayerModels")
    if not pm then return end
    Gift.pmConns = {
        pm.ChildAdded:Connect(function(m)
            if m.Name == "Model" or m.Name == Gift.id then
                table.insert(Gift.fresh, m)
                Gift.born[m] = tick()
            end
        end),
    }
end

function Gift.StopPM()
    if Gift.pmConns then
        for _, c in ipairs(Gift.pmConns) do pcall(function() c:Disconnect() end) end
        Gift.pmConns = nil
    end
end

function Gift.Find()
    -- only models added during this run
    if Gift.pmConns then
        for _, m in ipairs(Gift.fresh) do
            if not Gift.claimed[m] and m.Parent and m:FindFirstChild("Main")
                and Gift.PurchasedId(m) == Gift.id and IsMine(m) then
                return m
            end
        end
        return nil
    end
    for _, m in ipairs(Gift.All()) do
        if not Gift.seen[m] and m:FindFirstChild("Main") then return m end
    end
    return nil
end

-- snapshot gifts we already own
function Gift.Begin(item)
    Gift.begun = true
    Gift.id = item.BoxItemName
    for _, m in ipairs(Gift.All()) do Gift.seen[m] = true end
    Gift.WatchPM()
    Gift.Log("INFO", "gift buy: item=%q id=%s existing gifts marked as seen=%d", tostring(item.Name), tostring(Gift.id), #Gift.All())
end

-- wait for the new purchased gift and return its Main part
function Gift.Claim(timeout)
    local t0 = tick()
    local deadline = t0 + timeout
    local model
    repeat
        model = Gift.Find()
        if model then break end
        task.wait()
    until tick() > deadline
    if not model then
        Gift.Log("CLAIM", "no new gift model found within %.1fs", timeout)
        return nil
    end
    Gift.seen[model] = true
    Gift.claimed[model] = true
    local main = model:FindFirstChild("Main")
    Gift.Log("CLAIM", "found %q after %.3fs parent=%s", model.Name, tick() - t0, tostring(model.Parent))
    if not Gift.dumped then Gift.dumped = true Gift.Dump("CLAIM", model) end
    if main and main:IsA("BasePart") then return main end
    return nil
end

function Gift.Reset()
    Gift.begun, Gift.id, Gift.dumped = false, nil, false
    Gift.track = {}
    Gift.lines = {}
    Gift.t0 = tick()
end

local function CheckItemState(mainPart)
    if not mainPart then return "gone" end
    local parent = mainPart.Parent
    if IsSuccessParent(parent) then return "success" end
    if parent == nil and Gift.mains[mainPart] then
        -- shelf gift gone, look for the new one
        local t = tick()
        local deadline = t + 1.5
        repeat
            if Gift.Find() then
                Gift.Log("STATE", "shelf gift gone, new gift found after %.3fs", tick() - t)
                return "success"
            end
            task.wait()
        until tick() > deadline
        Gift.Log("STATE", "shelf gift gone and NO new gift within 1.5s -> gone")
        return "gone"
    end
    if parent == nil then
        task.wait(quickPurchase and 0.03 or 0.12)
        local newParent = mainPart.Parent
        if IsSuccessParent(newParent) then return "success" end
        if newParent == nil then return "gone" end
    end
    return "pending"
end

local function KeepChatting()
    task.spawn(function()
        pcall(function() SetChattingValue:InvokeServer(1) end)
    end)
end

local function FlushDialog(npcArg, count)
    count = count or 2
    for _ = 1, count do
        SafeInvoke(npcArg, "EndChat")
        task.wait(0.05)
    end
end

local function SpamPurchase(mainPart, npcArg, itemName, npcName, timeout, gap, onBought)
    local startTime = tick()
    local function Bought()
        local f = onBought
        onBought = nil
        if f then pcall(f) end
    end
    local deadline = tick() + (timeout or spamTimeout)

    while tick() < deadline and not cancelBuy do
        local state = CheckItemState(mainPart)
        if state == "success" then Bought(); return true, tick() - startTime end
        if state == "gone" then return false, tick() - startTime end

        KeepChatting()
        SafeInvoke(npcArg, "Initiate")
        if lastInvokeTimedOut then
            InvalidateNPCID(npcName)
            local newID = FetchNPCID(npcName)
            if newID then npcArg.ID = newID end
            task.wait(gap == 0 and 0.05 or 0.2)
            continue
        end

        state = CheckItemState(mainPart)
        if state == "success" then Bought(); SafeInvoke(npcArg, "EndChat"); return true, tick() - startTime end
        if state == "gone" then SafeInvoke(npcArg, "EndChat"); return false, tick() - startTime end

        local innerDeadline = tick() + innerDeadlineTime
        while tick() < innerDeadline and not cancelBuy do
            state = CheckItemState(mainPart)
            if state == "success" then
                Bought()
                SafeInvoke(npcArg, "EndChat")
                return true, tick() - startTime
            end
            if state == "gone" then
                SafeInvoke(npcArg, "EndChat")
                return false, tick() - startTime
            end

            SafeInvoke(npcArg, "ConfirmPurchase")

            if lastInvokeTimedOut then break end

            if gap ~= 0 then task.wait(gap or cycleGap) end -- gap 0 = quick purchase: fire again immediately
        end

        SafeInvoke(npcArg, "EndChat")
        task.wait(gap == 0 and 0.05 or 0.2)
    end

    SafeInvoke(npcArg, "EndChat")
    return false, tick() - startTime
end

local QuickMoveToCounter -- defined below, after QUICK

local function PositionForPurchase(mainPart, item, pressedCF, stay)
    local storeName = item.Store
    local config = StoreConfigs[storeName]
    if not config then return nil, nil end

    local dropCF = ComputeDropCF(storeName, mainPart)
    if not dropCF then return nil, nil end

    local npcArg, resolvedNPCName
    if quickPurchase then
        -- look up the npc first
        npcArg, resolvedNPCName = GetNPCArgForItem(storeName, mainPart)
        if not npcArg or not npcArg.ID then return nil, nil end
        if not QuickMoveToCounter(mainPart, dropCF) then return nil, nil end
    else
        local success = lotModuleRef.TeleportMany({ { target = mainPart, goalCF = dropCF } }, false)
        if lotModuleRef.IsBusy() then success = lotModuleRef.WaitForBatch() end
        if not success then return nil, nil end
    end

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil, nil end

    if not stay then root.CFrame = config.PlayerBuyCF end

    if not npcArg then
        npcArg, resolvedNPCName = GetNPCArgForItem(storeName, mainPart)
    end
    if not npcArg or not npcArg.ID then return nil, nil end

    return npcArg, resolvedNPCName
end

local function ReplaceOnCounter(mainPart, item)
    if not (mainPart and mainPart.Parent) then return false end
    local dropCF = ComputeDropCF(item.Store, mainPart)
    if not dropCF then return false end
    if quickPurchase then
        return QuickMoveToCounter(mainPart, dropCF, true)
    end
    local success = lotModuleRef.TeleportMany({ { target = mainPart, goalCF = dropCF } }, false)
    if lotModuleRef.IsBusy() then success = lotModuleRef.WaitForBatch() end
    return success
end

local quickConfig = {
    ConfirmHome = true, -- confirm sent items
    ConfirmTries = 3,
    HomeWatch = true, -- keep sent items home
    WatchTol = 5,
    WatchGap = 0,
    SendBurst = 0.13, -- send hold time
    AskGap = 0.03, -- ownership ask gap
    Tries = 3, -- buy rounds
    InitiateWait = 0,
    CycleGap = 0,
    StayTimeout = 3,
    OwnWait = 0.2,
    HomeHold = 0.06,
    HomeTimeout = 0.6,
    Burst = true, -- burst confirms
    BurstGap = 0.07,
    BurstWindow = 0.7,
    ReInitiate = 0.35,
    FollowBox = true, -- follow purchased box
    BoxWait = 0.4,
    WideScan = true, -- scan around counter
    CounterScan = true, -- scan counter at end
    SettleWait = 0.5, -- settle check
    LateWatch = 2.5, -- late check
    LagPingMs = 150,
    OwnWaitLag = 0.06,
}

-- lag
local StatsService = services.Stats
local pingAt, pingMsCache = 0, nil
local function GetPingMs()
    local ok, v = pcall(function()
        return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(v) == "number" then return v end
    -- fallback: time a TestPing round trip, cached
    if tick() - pingAt > 3 then
        pingAt = tick()
        task.spawn(function()
            local r = ReplicatedStorage:FindFirstChild("TestPing")
            if not r then return end
            local t = tick()
            if pcall(r.InvokeServer, r) then pingMsCache = (tick() - t) * 1000 end
        end)
    end
    return pingMsCache
end

-- max simulation radius so ownership of far items is not dropped
local function MaxSimRadius()
    if setsimulationradius then
        pcall(setsimulationradius, math.huge, math.huge)
    elseif sethiddenproperty then
        pcall(sethiddenproperty, Player, "SimulationRadius", math.huge)
    end
end
local function LagScale()
    local ping = GetPingMs()
    if not ping then return 1, false end
    if ping >= quickConfig.LagPingMs then
        return math.clamp(ping / quickConfig.LagPingMs, 1, 3), true
    end
    return 1, false
end

local boughtSet = setmetatable({}, { __mode = "k" })
local dropOf = setmetatable({}, { __mode = "k" })
local fixDistance = 10

local function TeleportPlayerTo(cf)
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then root.CFrame = cf end
end

-- next to an item, close enough to own it
local function TeleportPlayerNextTo(part)
    TeleportPlayerTo(CFrame.new(part.Position + Vector3.new(5, 3, 5)))
end

-- directly on an item (gifts: close enough to take ownership right away)
local function TeleportPlayerOn(part)
    TeleportPlayerTo(CFrame.new(part.Position + Vector3.new(0, 3, 0)))
end

-- ask the server for ownership
local dragRemote
local ownRemote
local lastAsk = setmetatable({}, { __mode = "k" })
local function AskForOwnership(mainPart, gap)
    if not dragRemote then
        local interaction = ReplicatedStorage:FindFirstChild("Interaction")
        dragRemote = interaction and interaction:FindFirstChild("ClientIsDragging")
    end
    if not mainPart then return end
    gap = gap or quickConfig.AskGap
    if gap > 0 then
        local now = tick()
        local last = lastAsk[mainPart]
        if last and now - last < gap then return end
        lastAsk[mainPart] = now
    end
    local model = mainPart:FindFirstAncestorOfClass("Model")
    if dragRemote and model then pcall(dragRemote.FireServer, dragRemote, model) end
    -- gifts need the real ownership request
    if Gift.mains[mainPart] or Gift.sent[mainPart] then
        if ownRemote == nil then
            local interaction = ReplicatedStorage:FindFirstChild("Interaction")
            ownRemote = interaction and interaction:FindFirstChild("ClientRequestOwnership") or false
        end
        if ownRemote then pcall(ownRemote.FireServer, ownRemote, mainPart) end
    end
end

-- true / false when the executor can tell us, nil when it cannot
local function IsOwner(part)
    if isnetworkowner then
        local ok, o = pcall(isnetworkowner, part)
        if ok then return o and true or false end
    end
    return nil
end

-- put the item on the counter
QuickMoveToCounter = function(mainPart, dropCF, noTeleport)
    if not (mainPart and mainPart.Parent) then return false end
    if not noTeleport then
        TeleportPlayerNextTo(mainPart) -- stand next to the item so we can take ownership of it
    end

    local _, laggy = LagScale()
    local deadline = tick() + (laggy and quickConfig.OwnWaitLag or quickConfig.OwnWait)
    repeat
        if cancelBuy or not (mainPart and mainPart.Parent) then return false end
        AskForOwnership(mainPart)
        mainPart.CFrame = dropCF
        mainPart.AssemblyLinearVelocity = Vector3.new()
        mainPart.AssemblyAngularVelocity = Vector3.new()

        if not isnetworkowner then break end
        local ok, owned = pcall(isnetworkowner, mainPart)
        if ok and owned then
            mainPart.CFrame = dropCF -- once more, now that it is really ours
            break
        end
        task.wait()
    until tick() > deadline
    return true
end

local function ReconcileDelivered(goalCF, keepPlayer, partSet)
    local jobs = {}
    for part in pairs(partSet or boughtSet) do
        if part.Parent and (part.Position - goalCF.Position).Magnitude > fixDistance then
            table.insert(jobs, { target = part, goalCF = goalCF })
        end
    end
    if #jobs == 0 then return 0 end

    if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
    lotModuleRef.TeleportMany(jobs, false)
    if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end

    if not keepPlayer then
        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame = goalCF * CFrame.new(0, 0, 3) end
    end
    return #jobs
end

local function FindLastInteractionValue(model)
    local ownerFolder = model:FindFirstChild("Owner")
    local li = ownerFolder and ownerFolder:FindFirstChild("LastInteraction")
    return li or model:FindFirstChild("LastInteraction")
end

local function SendItemHome(mainPart, goalCF)
    if not (mainPart and mainPart.Parent) then return false end

    local model = mainPart:FindFirstAncestorOfClass("Model")
    local li = model and FindLastInteractionValue(model)
    local acked = false
    local conn = li and li:GetPropertyChangedSignal("Value"):Connect(function() acked = true end)

    -- hold the item at the spot
    local startT = tick()
    local deadline = startT + quickConfig.HomeTimeout
    -- gifts: hold only as long as needed
    local minEnd = startT + (Gift.sent[mainPart] and quickConfig.HomeHold or math.max(quickConfig.SendBurst, quickConfig.HomeHold))
    local goodSince, delivered = nil, false

    while tick() < deadline do
        if cancelBuy or not mainPart.Parent then
            if conn then conn:Disconnect() end
            return false
        end

        AskForOwnership(mainPart, 0)
        -- gifts: move on the server, not just on screen
        if not (Gift.sent[mainPart] and IsOwner(mainPart) == false) then
            mainPart.CFrame = goalCF
            mainPart.AssemblyLinearVelocity = Vector3.new()
            mainPart.AssemblyAngularVelocity = Vector3.new()
        end

        local owner = IsOwner(mainPart)
        local owned
        if owner ~= nil then owned = owner else owned = acked or not li end
        local atGoal = (mainPart.Position - goalCF.Position).Magnitude <= fixDistance

        if owned and atGoal then
            goodSince = goodSince or tick()
            if tick() >= minEnd and tick() - goodSince >= quickConfig.HomeHold then
                delivered = true
                break
            end
        else
            goodSince = nil
        end

        task.wait()
    end

    if conn then conn:Disconnect() end
    if delivered then return "quick" end

    if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
    lotModuleRef.TeleportMany({ { target = mainPart, goalCF = goalCF } }, false)
    if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
    return "lot"
end

-- ===== gift: counter check + backup scan =====
local giftCounterRadius = 8 -- studs from the counter spot that count as "still on the counter"
local giftClearTimeout = 6 -- give up waiting for the counter to clear after this many seconds
local giftScanDelay = 1 -- the backup scan only touches gifts older than this (seconds)

local function GiftCounterPos(item, mainPart)
    local ok, cf = pcall(ComputeDropCF, item.Store, mainPart)
    return ok and cf and cf.Position or nil
end

-- is the last gift still on the counter
function Gift.ClearCounter(item, mainPart)
    local counterPos = GiftCounterPos(item, mainPart)
    local last = Gift.track[#Gift.track]
    if not (counterPos and last) then return true end
    local part, goal = last.main, last.goal
    if not (part and part.Parent) then return true end
    if (part.Position - counterPos).Magnitude > giftCounterRadius then return true end

    local t0 = tick()
    Gift.Log("CLEAR", "last gift still on the counter | owner=%s anchored=%s", tostring(IsOwner(part)), tostring(part.Anchored))
    while part.Parent and (part.Position - counterPos).Magnitude <= giftCounterRadius do
        if cancelBuy then return false end
        if tick() - t0 > giftClearTimeout then
            Gift.Log("CLEAR", "gave up after %.1fs, gift still on the counter", tick() - t0)
            return false
        end
        TeleportPlayerOn(part)
        AskForOwnership(part, 0)
        task.wait(0.1)
        if IsOwner(part) and not part.Anchored then
            SendItemHome(part, goal)
        end
    end
    Gift.Log("CLEAR", "counter cleared in %.2fs", tick() - t0)
    return true
end

-- backup: send leftover gifts home
function Gift.StartBackupScan(item, mainPart)
    local counterPos = GiftCounterPos(item, mainPart)
    if not counterPos then return end
    task.spawn(function()
        while Gift.pmConns and not cancelBuy do
            task.wait(giftScanDelay)
            for _, m in ipairs(Gift.fresh) do
                local part = m.Parent and m:FindFirstChild("Main")
                local born = Gift.born[m]
                if part and part:IsA("BasePart") and born and tick() - born >= giftScanDelay
                    and (part.Position - counterPos).Magnitude <= giftCounterRadius then
                    local goal
                    for _, e in ipairs(Gift.track) do if e.main == part then goal = e.goal end end
                    goal = goal or (Gift.track[#Gift.track] and Gift.track[#Gift.track].goal)
                    if goal then
                        Gift.Log("SCAN", "gift still on the counter after %.1fs, sending home", tick() - born)
                        TeleportPlayerOn(part)
                        AskForOwnership(part, 0)
                        task.wait(0.1)
                        if IsOwner(part) and not part.Anchored then SendItemHome(part, goal) end
                    end
                end
            end
        end
    end)
end

-- confirm sent item
local function ConfirmHome(part, goalCF)
    for attempt = 1, quickConfig.ConfirmTries do
        if cancelBuy or not (part and part.Parent) then return false, false end
        if (part.Position - goalCF.Position).Magnitude <= quickConfig.WatchTol then return true, attempt > 1 end
        if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
        lotModuleRef.TeleportMany({ { target = part, goalCF = goalCF } }, false)
        if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
    end
    local ok = part.Parent and (part.Position - goalCF.Position).Magnitude <= quickConfig.WatchTol
    return ok and true or false, true
end

-- background EndChat
local endPending = false
local function EndChatBg(npcArg)
    endPending = true
    task.spawn(function()
        SafeInvoke(npcArg, "EndChat")
        endPending = false
    end)
end

-- quick buy
local function QuickBuy(mainPart, npcArg, item, holdCF)
    local startTime = tick()
    local dropCF = holdCF or (item and ComputeDropCF(item.Store, mainPart))
    for _ = 1, quickConfig.Tries do
        if cancelBuy then break end
        KeepChatting()
        local state
        if quickConfig.Burst then
            -- burst
            -- gifts: one confirm at a time
            local isGiftBuy = Gift.mains[mainPart] == true
            local busy = false
            local function fire(action)
                if isGiftBuy and action == "ConfirmPurchase" then
                    if busy then return false end
                    busy = true
                    task.spawn(function()
                        pcall(Remote.InvokeServer, Remote, npcArg, action)
                        busy = false
                    end)
                    return true
                end
                task.spawn(pcall, Remote.InvokeServer, Remote, npcArg, action)
                return true
            end
            local waitEnd = tick() + 0.5
            while endPending and tick() < waitEnd do task.wait() end
            local scale = LagScale()
            fire("Initiate")
            local nextFire = tick()
            local began = tick()
            local pingMs = GetPingMs() or 0
            local reInit = quickConfig.ReInitiate > 0 and math.max(quickConfig.ReInitiate * scale, 0.2 + pingMs / 1000 * 2) or 0
            local nextInit = reInit > 0 and (began + reInit) or math.huge
            local deadline = began + quickConfig.BurstWindow * scale
            local nextKeep = 0
            local gap = math.min(0.5, math.max(quickConfig.BurstGap, (GetPingMs() or 0) / 1000 * 0.9))
            while tick() < deadline and not cancelBuy do
                -- keep item on counter
                if dropCF and mainPart.Parent and tick() >= nextKeep then
                    nextKeep = tick() + 0.08
                    local owned = true
                    if isnetworkowner then
                        local okO, o = pcall(isnetworkowner, mainPart)
                        owned = okO and o
                    end
                    if not owned then
                        AskForOwnership(mainPart)
                    elseif (mainPart.Position - dropCF.Position).Magnitude > 1 then
                        mainPart.CFrame = dropCF
                        mainPart.AssemblyLinearVelocity = Vector3.new()
                        mainPart.AssemblyAngularVelocity = Vector3.new()
                    end
                end
                state = CheckItemState(mainPart)
                if state == "success" then
                    EndChatBg(npcArg)
                    return true, tick() - startTime
                end
                if state == "gone" then
                    EndChatBg(npcArg)
                    return false, tick() - startTime
                end
                if tick() >= nextInit then
                    if fire("Initiate") then nextInit = tick() + reInit end
                end
                if tick() >= nextFire then
                    -- gifts: next confirm right after the answer
                    if fire("ConfirmPurchase") then nextFire = tick() + (isGiftBuy and 0 or gap) end
                end
                task.wait()
            end
            SafeInvoke(npcArg, "EndChat")
        else
            SafeInvoke(npcArg, "Initiate")
            if quickConfig.InitiateWait > 0 then task.wait(quickConfig.InitiateWait) end
            SafeInvoke(npcArg, "ConfirmPurchase")

            state = CheckItemState(mainPart)
            if state == "success" then
                task.spawn(SafeInvoke, npcArg, "EndChat")
                return true, tick() - startTime
            end

            SafeInvoke(npcArg, "EndChat")
        end
        if state == "gone" then return false, tick() - startTime end

        state = CheckItemState(mainPart)
        if state == "success" then return true, tick() - startTime end
        if state == "gone" then return false, tick() - startTime end
        if lastInvokeTimedOut then break end

        if dropCF and mainPart.Parent then
            QuickMoveToCounter(mainPart, dropCF, true)
        end
    end
    return false, tick() - startTime
end

-- follow purchased box
local boxQueue, boxConns = {}, {}
local boxUsed, boxMiss, boxOff = 0, 0, false

local function StopBoxWatch()
    for _, c in ipairs(boxConns) do pcall(function() c:Disconnect() end) end
    table.clear(boxConns)
end

local function StartBoxWatch()
    StopBoxWatch()
    table.clear(boxQueue)
    boxUsed, boxMiss, boxOff = 0, 0, false
    local pm = workspace:FindFirstChild("PlayerModels")
    if not pm then return end
    local names = {
        ["Box Purchased by " .. Player.Name] = true,
        ["Box Purchased by " .. Player.DisplayName] = true,
    }
    local function queueBox(m)
        task.spawn(function()
            local main = m:FindFirstChild("Main") or m:WaitForChild("Main", 1)
            if main and main:IsA("BasePart") then table.insert(boxQueue, main) end
        end)
    end
    table.insert(boxConns, pm.ChildAdded:Connect(function(m)
        if not m:IsA("Model") then return end
        if names[m.Name] then queueBox(m); return end
        if m.Name:find("^Box Purchased by") then return end
        local c
        c = m:GetPropertyChangedSignal("Name"):Connect(function()
            if names[m.Name] then c:Disconnect(); queueBox(m) end
        end)
        table.insert(boxConns, c)
        task.delay(3, function() pcall(function() c:Disconnect() end) end)
    end))
end

-- count new boxes of ours
local ownedSeen, ownedConn = 0, nil

local function StopOwnedWatch()
    if ownedConn then pcall(function() ownedConn:Disconnect() end) end
    ownedConn = nil
end

local function StartOwnedWatch(item)
    StopOwnedWatch()
    ownedSeen = 0
    local pm = workspace:FindFirstChild("PlayerModels")
    if not pm then return end
    ownedConn = pm.ChildAdded:Connect(function(m)
        if not m:IsA("Model") then return end
        task.spawn(function()
            local own = m:WaitForChild("Owner", 2)
            local pb = m:WaitForChild("PurchasedBoxItemName", 2)
            if own and pb and IsMine(m) and pb.Value == item.BoxItemName then
                ownedSeen += 1
            end
        end)
    end)
end

local function WaitForBox(timeout)
    local deadline = tick() + timeout
    while tick() < deadline do
        local b = table.remove(boxQueue, 1)
        if b and b.Parent then return b end
        task.wait()
    end
    return nil
end

-- home watch
local homeOf = setmetatable({}, { __mode = "k" })
local watchConn
local watchFixes = 0

local function StopHomeWatch()
    if watchConn then pcall(function() watchConn:Disconnect() end) end
    watchConn = nil
end

local function StartHomeWatch()
    StopHomeWatch()
    for k in pairs(homeOf) do homeOf[k] = nil end
    watchFixes = 0
    if not quickConfig.HomeWatch then return end
    watchConn = services.RunService.Heartbeat:Connect(function()
        if cancelBuy or not isBuying then StopHomeWatch() return end
        local asked = false
        for part, goalCF in pairs(homeOf) do
            if part.Parent and (part.Position - goalCF.Position).Magnitude > quickConfig.WatchTol then
                local owner = IsOwner(part)
                if not (Gift.sent[part] and owner == false) then
                    part.CFrame = goalCF
                    part.AssemblyLinearVelocity = Vector3.new()
                    part.AssemblyAngularVelocity = Vector3.new()
                    if owner ~= false then watchFixes = watchFixes + 1 end
                end
                if owner ~= true and not asked then
                    asked = true
                    AskForOwnership(part, quickConfig.WatchGap)
                end
            end
        end
    end)
end

local function DoPurchase(mainPart, item, npcArg, resolvedNPCName, pressedCF)
    local stay = QuickStays()
    local purchased
    local isGift = mainPart ~= nil and Gift.mains[mainPart] == true
    local buyStartedAt = tick()
    local seen0 = ownedSeen

    -- quick buy first
    if quickPurchase then
        purchased = QuickBuy(mainPart, npcArg, item)
    end
    if not purchased then
        purchased = SpamPurchase(
            mainPart, npcArg, item.Name, resolvedNPCName,
            stay and quickConfig.StayTimeout or retryAttempt,
            quickPurchase and quickConfig.CycleGap or nil
        )
    end

    -- shelf model gone but a new box appeared: bought
    if not purchased and not isGift and ownedSeen > seen0 then
        purchased = true
    end

    if purchased then
        if mainPart then
            boughtSet[mainPart] = true
            local okD, dcf = pcall(ComputeDropCF, item.Store, mainPart)
            if okD and dcf then dropOf[mainPart] = dcf end
        end

        -- pick send part
        local sendPart = mainPart
        if isGift then
            -- find the new gift model
            local gm = Gift.Claim(2)
            if mainPart then boughtSet[mainPart] = nil end
            sendPart = gm
            Gift.Log("BUY", "gift bought after %.3fs | claimed=%s", tick() - buyStartedAt, tostring(gm ~= nil))
            if gm then
                Gift.sent[gm] = true
                boughtSet[gm] = true
                local okG, dcg = pcall(ComputeDropCF, item.Store, gm)
                if okG and dcg then dropOf[gm] = dcg end
            end
        elseif quickPurchase and quickConfig.FollowBox and not boxOff then
            local box = WaitForBox(quickConfig.BoxWait)
            if box then
                boxUsed = boxUsed + 1
                local same = box == mainPart or (mainPart and box.Parent and mainPart:IsDescendantOf(box.Parent))
                if not same and mainPart then boughtSet[mainPart] = nil end
                sendPart = box
                boughtSet[box] = true
                local okD2, dcf2 = pcall(ComputeDropCF, item.Store, box)
                if okD2 and dcf2 then dropOf[box] = dcf2 end
            else
                boxMiss = boxMiss + 1
                if boxUsed == 0 and boxMiss >= 3 then boxOff = true end
            end
        end

        -- send home
        if sendPart and sendPart.Parent then
            local base = pressedCF
            if not base then
                local c = Player.Character
                local r = c and c:FindFirstChild("HumanoidRootPart")
                base = r and r.CFrame
            end
            if base then
                local goalCF = stay and base * CFrame.new(0, 0, -3) or base
                homeOf[sendPart] = goalCF
                local far = false
                if isGift then
                    table.insert(Gift.track, { main = sendPart, goal = goalCF })
                    local gc = Player.Character
                    local gr = gc and gc:FindFirstChild("HumanoidRootPart")
                    local gd = gr and (gr.Position - sendPart.Position).Magnitude or math.huge
                    far = gd > 80
                    Gift.Log("TRACK", "gift #%d | player->gift %.1f | gift->goal %.1f | owner=%s | %s", #Gift.track, gd,
                        (sendPart.Position - goalCF.Position).Magnitude, tostring(IsOwner(sendPart)),
                        far and "far (spawned near your base): left for the end-of-run re-send" or "near: sending now")
                end
                if far then
                    -- gifts cannot be dragged, delivered at the end
                elseif quickPurchase then
                    if isGift then
                        TeleportPlayerOn(sendPart) -- directly on the new gift, then send it
                        task.wait()
                    end
                    local sent = SendItemHome(sendPart, goalCF)
                    if isGift then
                        Gift.Log("TRACK", "gift #%d quick send -> %s | gift->goal %.1f", #Gift.track, tostring(sent),
                            sendPart.Parent and (sendPart.Position - goalCF.Position).Magnitude or -1)
                    end
                    if sent and quickConfig.ConfirmHome then
                        ConfirmHome(sendPart, goalCF)
                    end
                else
                    lotModuleRef.TeleportMany({ { target = sendPart, goalCF = goalCF } }, false)
                end
            end
        end
    end

    return purchased
end

local function LoadItemList()
    local lm = ShopModule.LoadModule
    if type(lm) ~= "function" then
        warn("[Shop] LoadModule not available")
        return nil
    end

    local storeMap = lm("LT2ItemList")
    if not storeMap then return nil end

    local ClientItemInfo = ReplicatedStorage:FindFirstChild("ClientItemInfo")
    if not ClientItemInfo then
        warn("[Shop] ClientItemInfo not found in ReplicatedStorage")
        return nil
    end

    local items = {}
    for _, entry in ipairs(storeMap) do
        local ok, err = pcall(function()
            local folder = ClientItemInfo:FindFirstChild(entry.BoxItemName)
            if not folder then return end

            local nameVal = folder:FindFirstChild("ItemName")
            local imageVal = folder:FindFirstChild("ItemImage")
            local priceVal = folder:FindFirstChild("Price")

            if not (nameVal and imageVal and priceVal) then
                return
            end

            local price = (function()
                local raw = priceVal.Value
                if type(raw) == "number" then return raw end
                return tonumber(tostring(raw):gsub("[^%d]", "")) or 0
            end)()

            table.insert(items, {
                Name = nameVal.Value,
                Image = imageVal.Value,
                Price = price,
                BoxItemName = entry.BoxItemName,
                Store = entry.Store,
                IsBlueprint = entry.IsBlueprint == true,
                IsGift = entry.IsGift == true,
            })
        end)
        if not ok then
        end
    end

    return #items > 0 and items or nil
end

local ShopItemsCache = {}

local function GetShopItemsForStore(storeName)
    if ShopItemsCache[storeName] ~= nil then
        return ShopItemsCache[storeName] or nil
    end

    local config = StoreConfigs[storeName]
    if not config then
        ShopItemsCache[storeName] = false
        return nil
    end

    local npc = NPCs[config.NPCName]
    local store = npc and npc.Parent
    local anchor

    if store and store:FindFirstChild("Counter") then
        anchor = store.Counter.CFrame.p
    elseif store and store:IsA("Model") then
        local ok, piv = pcall(function() return store:GetPivot().Position end)
        if ok then anchor = piv end
    end

    if not anchor then
        ShopItemsCache[storeName] = false
        return nil
    end

    local stores = workspace:FindFirstChild("Stores")
    if not stores then
        ShopItemsCache[storeName] = false
        return nil
    end

    local bestContainer, bestDist = nil, math.huge

    for _, child in ipairs(stores:GetChildren()) do
        if child.Name ~= "ShopItems" then continue end

        local samplePos
        for _, desc in ipairs(child:GetDescendants()) do
            if desc:IsA("BasePart") then
                samplePos = desc.Position
                break
            end
        end

        if samplePos then
            local dist = (samplePos - anchor).Magnitude
            if dist < bestDist then
                bestDist = dist
                bestContainer = child
            end
        end
    end

    ShopItemsCache[storeName] = bestContainer or false
    return bestContainer
end

local function ResolveItemParts(item, limit, withGifts)
    local stores = workspace:FindFirstChild("Stores")
    if not stores then return {} end

    local results = {}

    local function searchContainer(shopItems)
        for _, box in ipairs(shopItems:GetChildren()) do
            if #results >= limit then break end
            if not box:IsA("Model") then continue end
            -- gifts only go through the normal buy loop
            if box.Name ~= "Box" and not withGifts then continue end

            local nameVal = box:FindFirstChild("BoxItemName")
            if not (nameVal and nameVal:IsA("StringValue")) then continue end
            if nameVal.Value ~= item.BoxItemName then continue end

            local main = box:FindFirstChild("Main")
            if main and main:IsA("BasePart") and not main.Anchored then
                -- gifts are not boxes
                if box.Name ~= "Box" then
                    Gift.mains[main] = true
                end
                table.insert(results, main)
            end
        end
    end

    local storeName = item.Store
    if storeName then
        local targetContainer = GetShopItemsForStore(storeName)
        if targetContainer then
            searchContainer(targetContainer)
            return results
        end
    end

    for _, child in ipairs(stores:GetChildren()) do
        if #results >= limit then break end
        if child.Name ~= "ShopItems" then continue end
        searchContainer(child)
    end

    return results
end

local function HardResetNPC(npcArg, npcName)

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local savedCF = root and root.CFrame
    if root then
        root.CFrame = root.CFrame * CFrame.new(0, 0, 40)
        task.wait(1.0)
    end

    InvalidateNPCID(npcName)
    local newID = FetchNPCID(npcName)
    if newID then npcArg.ID = newID end

    for _ = 1, 5 do
        local d = false
        local t = task.spawn(function()
            pcall(function() Remote:InvokeServer(npcArg, "EndChat") end)
            d = true
        end)
        local deadline = tick() + cleanupCallBudget
        while not d and tick() < deadline do task.wait(0.05) end
        if not d then pcall(task.cancel, t) end
        task.wait(0.3)
    end

    local rc = Player.Character
    local rr = rc and rc:FindFirstChild("HumanoidRootPart")
    if rr and savedCF then
        rr.CFrame = savedCF
        task.wait(0.3)
    end
end

local function NuclearReset()
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health = 0 end

    local deadline = tick() + 10
    repeat
        task.wait(0.2)
    until (Player.Character
           and Player.Character:FindFirstChild("HumanoidRootPart"))
       or tick() > deadline
    task.wait(0.5)
end

local restockPollRate = 0.5
local restockTimeout = 120

-- final position of every gift + copy the log to the clipboard
function Gift.Finish(goal, bought, total)
    Gift.StopPM()
    local r = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    for i, e in ipairs(Gift.track) do
        local m = e.main
        if m and m.Parent then
            Gift.Log("FINAL", "gift %d | gift->goal %.1f | player->gift %.1f | owner=%s", i,
                (m.Position - e.goal.Position).Magnitude, r and (r.Position - m.Position).Magnitude or -1, tostring(IsOwner(m)))
        else
            Gift.Log("FINAL", "gift %d | missing", i)
        end
    end
    Gift.Log("DONE", "bought %d/%d", bought, total)
    local fn = setclipboard or toclipboard
    if fn then pcall(fn, table.concat(Gift.lines, "\n")) end
end

local function RunBuyLoop(item, totalQty, pressedCF, onDone)
    isBuying = true
    cancelBuy = false
    table.clear(boughtSet)
    Gift.Reset()
    pcall(MaxSimRadius)
    StartOwnedWatch(item)
    if quickPurchase and quickConfig.FollowBox then StartBoxWatch() else StopBoxWatch() end
    if quickPurchase then StartHomeWatch() else StopHomeWatch() end
    FetchAllNPCIDs()

    local bought = 0
    local restockTimer = 0
    local movedToStore = false
    local setupFails = 0
    local prog = NewProgress("AutoBuy", totalQty)

    while bought < totalQty and isBuying do
        local stillNeed = totalQty - bought
        local parts = ResolveItemParts(item, stillNeed, true)

        if #parts == 0 then
            task.wait(restockPollRate)
            restockTimer += restockPollRate
            if restockTimer >= restockTimeout then break end
            continue
        end

        restockTimer = 0
        if not Gift.begun and Gift.mains[parts[1]] then
            Gift.Begin(item)
            Gift.StartBackupScan(item, parts[1])
        end

        for _, mainPart in ipairs(parts) do
            if not isBuying then break end
            if bought >= totalQty then break end
            if not mainPart or not mainPart.Parent then continue end
            if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end

            movedToStore = true
            if Gift.mains[mainPart] then
                Gift.ClearCounter(item, mainPart)
                TeleportPlayerOn(mainPart) -- stand on the shop gift so it can be moved to the counter
                task.wait()
            end
            local npcArg, resolvedNPCName = PositionForPurchase(mainPart, item, pressedCF, QuickStays())
            if not npcArg then
                -- cashier not ready: refetch and back off
                setupFails += 1
                if setupFails >= 5 then
                    Notify("AutoBuy", "Couldn't reach the cashier, stopped.", 3)
                    isBuying = false
                    break
                end
                local cfgS = StoreConfigs[item.Store]
                if cfgS then InvalidateNPCID(cfgS.NPCName) end
                pcall(FetchAllNPCIDs)
                task.wait(0.5)
                continue
            end
            setupFails = 0

            local ok = false
            local giveUp = tick() + 90

            while not ok and isBuying and tick() < giveUp do
                if not mainPart or not mainPart.Parent then break end

                ok = DoPurchase(mainPart, item, npcArg, resolvedNPCName, pressedCF)
                if cancelBuy then break end

                if ok then
                    npcFailStreak[resolvedNPCName] = 0
                    npcResetStreak[resolvedNPCName] = 0
                else
                    -- out of money: stop now instead of retrying for 90s
                    local fundsNow = FetchFunds()
                    if fundsNow and fundsNow < item.Price then
                        Notify("AutoBuy", "Out of money, stopped.", 3)
                        isBuying = false
                        break
                    end

                    npcFailStreak[resolvedNPCName] =
                        (npcFailStreak[resolvedNPCName] or 0) + 1

                    if npcFailStreak[resolvedNPCName] >= npcFailThreshold then
                        npcFailStreak[resolvedNPCName] = 0
                        npcResetStreak[resolvedNPCName] =
                            (npcResetStreak[resolvedNPCName] or 0) + 1

                        if allowNuclearReset
                           and npcResetStreak[resolvedNPCName] >= npcNuclearAfter then
                            npcResetStreak[resolvedNPCName] = 0
                            NuclearReset()
                            FetchAllNPCIDs()
                            npcArg, resolvedNPCName =
                                PositionForPurchase(mainPart, item, pressedCF, QuickStays())
                            if not npcArg then break end
                        else
                            HardResetNPC(npcArg, resolvedNPCName)
                            local rChar = Player.Character
                            local rRoot = rChar and rChar:FindFirstChild("HumanoidRootPart")
                            local cfg = StoreConfigs[item.Store]
                            if rRoot and cfg and not QuickStays() then
                                rRoot.CFrame = cfg.PlayerBuyCF
                                task.wait(0.15)
                            end
                        end
                    else
                        task.wait(quickPurchase and 0.05 or 0.3)
                    end

                    if isBuying and not cancelBuy and mainPart and mainPart.Parent then
                        ReplaceOnCounter(mainPart, item)
                    end
                end
            end

            if ok then
                bought += 1
                prog.Update(bought)
            end
        end
    end

    StopBoxWatch()
    StopOwnedWatch()
    local goal = pressedCF and (QuickStays() and pressedCF * CFrame.new(0, 0, -3) or pressedCF) or nil
    if pressedCF then
        if not cancelBuy and not Gift.begun then -- gift runs: no end-of-run item teleports
            -- Re-send strays
            for _ = 1, 3 do
                local okR, n = pcall(ReconcileDelivered, goal)
                if not (okR and type(n) == "number" and n > 0) then break end
                task.wait(0.15)
            end

            -- settle check
            if quickConfig.SettleWait > 0 and next(boughtSet) ~= nil then
                for _ = 1, 2 do
                    task.wait(quickConfig.SettleWait)
                    local okR, n = pcall(ReconcileDelivered, goal)
                    if not (okR and type(n) == "number" and n > 0) then break end
                end
            end

            -- counter scan
            if quickConfig.CounterScan and item and item.Store then
                local prevCount = math.huge
                for _ = 1, 3 do
                    local okS, found = pcall(FindOwnedOnCounter, item.Store, quickConfig.WideScan)
                    found = okS and found or {}
                    if #found == 0 or #found >= prevCount then break end
                    prevCount = #found
                    local set = {}
                    for _, p in ipairs(found) do
                        set[p] = true
                        boughtSet[p] = true
                        local okD, dcf = pcall(ComputeDropCF, item.Store, p)
                        if okD and dcf then dropOf[p] = dcf end
                    end
                    pcall(ReconcileDelivered, goal, false, set)
                    task.wait(0.15)
                end
            end
        end

        -- return
        if movedToStore or quickNeedsNear then
            if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
            local rChar = Player.Character
            local rRoot = rChar and rChar:FindFirstChild("HumanoidRootPart")
            if rRoot then rRoot.CFrame = pressedCF * CFrame.new(0, 0, 3) end
        end
    end

    StopHomeWatch()

    -- late watch
    if goal and not Gift.begun and quickConfig.LateWatch > 0 and next(boughtSet) ~= nil then
        local snap = {}
        for part in pairs(boughtSet) do snap[part] = true end
        local storeName = item and item.Store
        task.spawn(function()
            for _ = 1, 2 do
                task.wait(quickConfig.LateWatch)
                if isBuying then return end
                if quickConfig.CounterScan and storeName then
                    local okC, found = pcall(FindOwnedOnCounter, storeName, quickConfig.WideScan)
                    if okC then for _, p in ipairs(found) do snap[p] = true end end
                end
                pcall(ReconcileDelivered, goal, true, snap)
            end
        end)
    end

    if Gift.begun then pcall(Gift.Finish, goal, bought, totalQty) end

    prog.Finish(bought >= totalQty, bought)
    isBuying = false
    cancelBuy = false
    if onDone then onDone() end
end

-- TruckBuy
local TruckBuy = { running = false }

do
    local RunService = services.RunService

    local holdConn, holdCF
    local truckModel, truckMain, pivotOffset
    local bedOff, bedSize
    local savedOcclusion
    local noclipParts, noclipConn = {}, nil
    local placedCount, homeGroundY = 0, nil
    local homeTargets = {}
    local lastSendAt = 0

    local tpPreFire, tpOwnTimeout, tpSettle, tpArrive, tpMaxVisits = 0.05, 1, 0.1, 3, 3

    local function Say(text)
        pcall(Notify, "Antler", text, 3)
    end

    local function OwnedByMe(part)
        if type(isnetworkowner) == "function" then
            local ok, res = pcall(isnetworkowner, part)
            if ok then return res end
        end
        return part.ReceiveAge == 0
    end

    -- hold
    local function SetHold(mainCF)
        holdCF = mainCF
        if not holdConn then
            holdConn = RunService.Heartbeat:Connect(function()
                if holdCF and truckModel and truckModel.Parent and truckMain then
                    truckModel:PivotTo(holdCF * pivotOffset)
                    truckMain.AssemblyLinearVelocity = Vector3.zero
                    truckMain.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end
    end

    local function ReleaseHold()
        if holdConn then holdConn:Disconnect(); holdConn = nil end
        holdCF = nil
    end

    -- noclip
    local function EnableNoclip(model)
        noclipParts = {}
        local function grab(root)
            for _, v in ipairs(root:GetDescendants()) do
                if v:IsA("BasePart") and v.CanCollide then
                    table.insert(noclipParts, v)
                    v.CanCollide = false
                end
            end
        end
        grab(model)
        if Player.Character then grab(Player.Character) end

        noclipConn = RunService.Stepped:Connect(function()
            for _, v in ipairs(noclipParts) do
                if v.Parent and v.CanCollide then v.CanCollide = false end
            end
        end)
    end

    local function DisableNoclip()
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        for _, v in ipairs(noclipParts) do
            if v.Parent then v.CanCollide = true end
        end
        noclipParts = {}
    end

    -- home
    local function HomeOrigin(homeMainCF, uprightRot)
        return homeMainCF.Position + uprightRot:VectorToWorldSpace(Vector3.new(14, 0, 0))
    end

    local function HomeGridCF(index, homeMainCF, uprightRot, sample, groundY)
        local bs = sample.Size
        local cols, rows = 4, 4
        local i = index - 1
        local layer = math.floor(i / (cols * rows))
        local inLayer = i % (cols * rows)
        local x = ((inLayer % cols) - (cols - 1) / 2) * bs.X
        local z = (math.floor(inLayer / cols) - (rows - 1) / 2) * bs.Z
        local y = bs.Y / 2 + layer * bs.Y

        local origin = HomeOrigin(homeMainCF, uprightRot)
        return CFrame.new(origin.X, groundY, origin.Z) * uprightRot * CFrame.new(x, y, z)
    end

    local function FindGroundY(pos, ignore)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = ignore
        local hit = workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -200, 0), params)
        return hit and hit.Position.Y or (pos.Y - 2)
    end

    local function PlaceHome(boxes, homeMainCF, uprightRot, model, settle)
        if #boxes == 0 then return end

        if not homeGroundY then
            local ignore = { model, Player.Character }
            for _, b in ipairs(boxes) do
                if b.Parent then table.insert(ignore, b.Parent) end
            end
            homeGroundY = FindGroundY(HomeOrigin(homeMainCF, uprightRot), ignore)
        end

        local targets = {}
        for _, box in ipairs(boxes) do
            if box and box.Parent then
                local cf = homeTargets[box]
                if not cf then
                    placedCount = placedCount + 1
                    cf = HomeGridCF(placedCount, homeMainCF, uprightRot, boxes[1], homeGroundY)
                    homeTargets[box] = cf
                end
                targets[box] = cf
            end
        end

        for _ = 1, 4 do
            local wait = (settle or 0.12) - (tick() - lastSendAt)
            if wait > 0 then task.wait(wait) end
            local allThere = true
            for box, cf in pairs(targets) do
                if box.Parent and (box.Position - cf.Position).Magnitude > 3 then
                    allThere = false
                    box.CFrame = cf
                    box.AssemblyLinearVelocity = Vector3.zero
                    box.AssemblyAngularVelocity = Vector3.zero
                end
            end
            if allThere then break end
            lastSendAt = tick()
        end
    end

    -- sweep
    local function SweepLeftovers(item, homeMainCF, uprightRot, model, settle)
        local pm = workspace:FindFirstChild("PlayerModels")
        local counter = GetCounterPart(item.Store)
        if not (pm and counter) then return end

        local found = {}
        for _, m in ipairs(pm:GetChildren()) do
            if m:IsA("Model") and m.Name:find("Box Purchased by", 1, true)
               and (m.Name:find(Player.Name, 1, true) or m.Name:find(Player.DisplayName, 1, true)) then
                local v = m:FindFirstChild("PurchasedBoxItemName")
                local main = m:FindFirstChild("Main")
                if v and v.Value == item.BoxItemName and main and main:IsA("BasePart")
                   and (main.Position - counter.Position).Magnitude <= 40 then
                    table.insert(found, main)
                end
            end
        end

        if item.IsGift then
            for _, m in ipairs(pm:GetChildren()) do
                local main = m:IsA("Model") and m:FindFirstChild("Main")
                if main and main:IsA("BasePart") and Gift.PurchasedId(m) == item.BoxItemName and IsMine(m)
                   and (main.Position - counter.Position).Magnitude <= 40 then
                    Gift.sent[main] = true
                    table.insert(found, main)
                end
            end
        end

        PlaceHome(found, homeMainCF, uprightRot, model, settle)
    end

    -- counter
    local function CounterSlots(counter, sample, count, fit)
        local bs = sample.Size
        local lim = fit or math.huge
        local cols = math.max(1, math.floor(math.min(counter.Size.X, lim) / bs.X))
        local rows = math.max(1, math.floor(math.min(counter.Size.Z, lim) / bs.Z))
        local cap = math.min(cols * rows, count)

        if fit then
            cols = math.max(1, math.min(cols, math.ceil(math.sqrt(cap))))
            rows = math.max(1, math.min(rows, math.ceil(cap / cols)))
            cap = math.min(cols * rows, cap)
        end

        local slots = {}
        for i = 1, cap do
            local x = (((i - 1) % cols) - (cols - 1) / 2) * bs.X
            local z = (math.floor((i - 1) / cols) - (rows - 1) / 2) * bs.Z
            local y = counter.Size.Y / 2 + bs.Y / 2 + 0.05
            table.insert(slots, counter.CFrame * CFrame.new(x, y, z))
        end
        return slots
    end

    local function PlaceOnCounter(batch, slots, pause)
        for _ = 1, 4 do
            local allThere = true
            for i, box in ipairs(batch) do
                if box.Parent and (box.Position - slots[i].Position).Magnitude > 1.5 then
                    allThere = false
                    box.CFrame = slots[i]
                    box.AssemblyLinearVelocity = Vector3.zero
                    box.AssemblyAngularVelocity = Vector3.zero
                end
            end
            if allThere then break end
            task.wait(pause)
        end
    end

    -- truck
    local function FindTruck()
        local char = Player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        if not seat then
            return nil, "Sit in your truck's driver seat first."
        end
        local pm = workspace:FindFirstChild("PlayerModels")
        local m = seat
        while m and m.Parent ~= pm do m = m.Parent end
        if not (m and m:IsA("Model")) then
            return nil, "This seat isn't in one of your vehicles."
        end
        local info = m:FindFirstChild("BedInfo")
        local cfv = info and info:FindFirstChild("CFrame")
        local szv = info and info:FindFirstChild("Size")
        if not (cfv and szv and m.PrimaryPart) then
            return nil, "This vehicle has no cargo bed."
        end
        return m, nil, cfv.Value, szv.Value
    end

    local function Cleanup(homeMainCF)
        TruckBuy.running = false
        if homeMainCF and truckModel and truckModel.Parent then
            SetHold(homeMainCF)
            task.wait(0.3)
        end
        ReleaseHold()
        DisableNoclip()
        pcall(function()
            if savedOcclusion then Player.DevCameraOcclusionMode = savedOcclusion end
        end)
        savedOcclusion = nil
    end

    -- bed
    local function PlanBed(parts, triesOf, fromPos, yaw)
        local upRot = CFrame.Angles(0, yaw, 0)
        local flipped = CFrame.Angles(0, yaw, math.pi)
        local bandHalf = math.max(bedSize.Y / 2 - 0.5, 1.5)

        local anchor, best = parts[1], math.huge
        for _, p in ipairs(parts) do
            local d = (p.Position - fromPos).Magnitude
            if d < best then anchor, best = p, d end
        end

        local toBed = upRot * bedOff.Rotation
        local ordered = table.clone(parts)
        table.sort(ordered, function(a, b)
            return (a.Position - anchor.Position).Magnitude < (b.Position - anchor.Position).Magnitude
        end)

        local cluster = {}
        local loX, hiX, loZ, hiZ = math.huge, -math.huge, math.huge, -math.huge
        local minBottom, maxTop = math.huge, -math.huge
        for _, p in ipairs(ordered) do
            local rel = toBed:VectorToObjectSpace(p.Position)
            local nLoX, nHiX = math.min(loX, rel.X), math.max(hiX, rel.X)
            local nLoZ, nHiZ = math.min(loZ, rel.Z), math.max(hiZ, rel.Z)
            local fits = (nHiX - nLoX) <= bedSize.X - 1
                and (nHiZ - nLoZ) <= bedSize.Z - 1
                and math.abs(p.Position.Y - anchor.Position.Y) <= bandHalf
            if #cluster == 0 or fits then
                table.insert(cluster, p)
                loX, hiX, loZ, hiZ = nLoX, nHiX, nLoZ, nHiZ
                minBottom = math.min(minBottom, p.Position.Y - p.Size.Y / 2)
                maxTop = math.max(maxTop, p.Position.Y + p.Size.Y / 2)
            end
        end

        local mid = toBed:VectorToWorldSpace(Vector3.new((loX + hiX) / 2, 0, (loZ + hiZ) / 2))
        local center = Vector3.new(mid.X, 0, mid.Z)

        local attempt = 0
        for _, p in ipairs(cluster) do attempt = math.max(attempt, triesOf(p) or 0) end

        local rot, bedY
        if attempt == 0 and (maxTop - minBottom) <= bedSize.Y - 0.4 then
            rot, bedY = flipped, minBottom + 0.2 + bedSize.Y / 2
        elseif attempt <= 1 then
            rot, bedY = flipped, (minBottom + maxTop) / 2
        else
            rot, bedY = upRot, minBottom - 0.2 + bedSize.Y / 2
        end

        local bedPos = Vector3.new(center.X, bedY, center.Z)
        return cluster, CFrame.new(bedPos - rot:VectorToWorldSpace(bedOff.Position)) * rot, bedPos
    end

    local function Gone(batch)
        local n = 0
        for _, b in ipairs(batch) do if not b.Parent then n = n + 1 end end
        return n
    end

    -- TruckBuy Scoop
    local function Scoop(cands, slots, tries, yaw)
        local batch, inBatch = {}, {}
        local capacity = #slots
        local lastPos = truckMain.Position

        for _ = 1, 3 do
            if #batch >= capacity or not TruckBuy.running then break end

            local pool = {}
            for _, p in ipairs(cands) do
                if p.Parent and not inBatch[p] then table.insert(pool, p) end
            end
            if #pool == 0 then break end

            local cluster, bedCF, bedPos = PlanBed(pool, function(p) return tries[p] end, lastPos, yaw)
            SetHold(bedCF)
            lastPos = bedPos
            task.wait(0.05)

            local got = 0
            local deadline = tick() + 1
            local graceEnd
            repeat
                for _, p in ipairs(cluster) do
                    if not inBatch[p] and p.Parent and not p.Anchored and #batch < capacity and OwnedByMe(p) then
                        table.insert(batch, p)
                        inBatch[p] = true
                        got = got + 1
                    end
                end
                if got > 0 then
                    graceEnd = graceEnd or (tick() + 0.3)
                    local waiting = false
                    for _, p in ipairs(cluster) do
                        if not inBatch[p] and p.Parent and not p.Anchored then waiting = true break end
                    end
                    if not waiting or #batch >= capacity or tick() >= graceEnd then break end
                end
                RunService.Heartbeat:Wait()
            until tick() > deadline or not TruckBuy.running

            for _, p in ipairs(cluster) do
                if not inBatch[p] and p.Parent then tries[p] = (tries[p] or 0) + 1 end
            end
            if got > 0 then
                PlaceOnCounter(batch, slots)
                break
            end
        end

        return batch
    end

    -- TruckBuy Buy
    local function BuyBox(box, npcArg, npcName, item, holdCF, onBought)
        local giveUp = tick() + (onBought and 90 or 8)
        while TruckBuy.running and tick() < giveUp do
            if not box or not box.Parent then return false end

            local ok
            if onBought then
                ok = SpamPurchase(box, npcArg, item.Name, npcName, nil, quickPurchase and quickConfig.CycleGap or nil, onBought)
            else
                ok = QuickBuy(box, npcArg, item, holdCF)
            end
            if ok then
                npcFailStreak[npcName] = 0
                npcResetStreak[npcName] = 0
                return true
            end

            npcFailStreak[npcName] = (npcFailStreak[npcName] or 0) + 1
            if npcFailStreak[npcName] >= npcFailThreshold then
                npcFailStreak[npcName] = 0
                npcResetStreak[npcName] = (npcResetStreak[npcName] or 0) + 1

                if allowNuclearReset and npcResetStreak[npcName] >= npcNuclearAfter then
                    npcResetStreak[npcName] = 0
                    Say("Cashier stuck. Respawning...")
                    NuclearReset()
                    TruckBuy.running = false
                    return false
                end

                InvalidateNPCID(npcName)
                local newID = FetchNPCID(npcName)
                if newID then npcArg.ID = newID end
                FlushDialog(npcArg, 3)
            else
                task.wait(0.3)
            end
        end
        return false
    end

    -- TruckBuy Normal
    local function InsideBed(bedWorldCF, pos)
        local rel = bedWorldCF:PointToObjectSpace(pos)
        return math.abs(rel.X) <= bedSize.X / 2 + 0.5
            and math.abs(rel.Y) <= bedSize.Y / 2 + 0.5
            and math.abs(rel.Z) <= bedSize.Z / 2 + 0.5
    end

    local function SendHomeNow(box, homeMainCF, uprightRot, model)
        if not (box and box.Parent) or homeTargets[box] then return end
        if not homeGroundY then
            homeGroundY = FindGroundY(HomeOrigin(homeMainCF, uprightRot), { model, Player.Character, box.Parent })
        end
        placedCount = placedCount + 1
        local cf = HomeGridCF(placedCount, homeMainCF, uprightRot, box, homeGroundY)
        homeTargets[box] = cf
        box.CFrame = cf
        box.AssemblyLinearVelocity = Vector3.zero
        box.AssemblyAngularVelocity = Vector3.zero
        lastSendAt = tick()
    end

    local function NormalBatch(item, cands, need, counter, homeMainCF, uprightRot, model, yaw, myRun)
        local flipRot = CFrame.Angles(0, yaw, math.pi)
        local anchor = cands[1]
        local reach = math.max(bedSize.X, bedSize.Z) / 2
        local sum, n, lowY = Vector3.zero, 0, anchor.Position.Y
        for _, p in ipairs(cands) do
            if p.Parent and (p.Position - anchor.Position).Magnitude <= reach then
                sum = sum + p.Position
                n = n + 1
                if p.Position.Y < lowY then lowY = p.Position.Y end
            end
        end
        local center = n > 0 and (sum / n) or anchor.Position
        local bedPos = Vector3.new(center.X, lowY + bedSize.Y / 2 - anchor.Size.Y / 2 + 0.2, center.Z)
        local scoopCF = CFrame.new(bedPos - flipRot:VectorToWorldSpace(bedOff.Position)) * flipRot
        SetHold(scoopCF)
        task.wait(0.35)

        local bedWorld = scoopCF * bedOff
        local slots = CounterSlots(counter, anchor, math.min(need, #cands))
        local batch = {}
        local deadline = tick() + 1.5
        repeat
            batch = {}
            for _, p in ipairs(cands) do
                if p.Parent and not p.Anchored and InsideBed(bedWorld, p.Position) and OwnedByMe(p) then
                    table.insert(batch, p)
                    if #batch >= #slots then break end
                end
            end
            if #batch > 0 then break end
            task.wait(0.1)
        until tick() > deadline or not TruckBuy.running

        if #batch == 0 then return nil, "scoop" end
        PlaceOnCounter(batch, slots, 0.1)

        local npcArg, npcName = GetNPCArgForItem(item.Store, batch[1])
        if not npcArg or not npcArg.ID then return nil, "cashier" end

        local purchased = {}
        for _, box in ipairs(batch) do
            if not TruckBuy.running or TruckBuy.runId ~= myRun then break end
            local ok = BuyBox(box, npcArg, npcName, item, nil, function()
                SendHomeNow(box, homeMainCF, uprightRot, model)
            end)
            if ok then table.insert(purchased, box) end
        end

        for _, b in ipairs(batch) do
            if b.Parent and IsSuccessParent(b.Parent) and not table.find(purchased, b) then
                table.insert(purchased, b)
            end
        end

        PlaceHome(purchased, homeMainCF, uprightRot, model, 0.3)
        SweepLeftovers(item, homeMainCF, uprightRot, model, 0.3)
        return purchased
    end

    -- TruckBuy Send
    local function ConfirmNow(list)
        for _ = 1, 3 do
            task.wait(tpSettle)
            local allThere = true
            for _, job in ipairs(list) do
                local p = job.target
                if p.Parent and (p.Position - job.goal.Position).Magnitude > tpArrive then
                    allThere = false
                    p.CFrame = job.goal
                    p.AssemblyLinearVelocity = Vector3.zero
                    p.AssemblyAngularVelocity = Vector3.zero
                end
            end
            if allThere then break end
        end
    end

    local function SendJobs(jobs, myRun, yaw)
        local recent, byTarget = {}, {}
        local lastPos = truckMain.Position
        for _, job in ipairs(jobs) do byTarget[job.target] = job end

        local function Send(job)
            job.target.CFrame = job.goal
            job.target.AssemblyLinearVelocity = Vector3.zero
            job.target.AssemblyAngularVelocity = Vector3.zero
            job.done = true
            lastSendAt = tick()
            table.insert(recent, job)
        end

        local function TryClaim(job)
            if job.target.Anchored then return false end
            if OwnedByMe(job.target) then Send(job) return true end
            return false
        end

        -- arrival check runs in the background so the next batch starts right away
        local function Confirm()
            if #recent == 0 then return end
            local list = recent
            recent = {}
            TruckBuy.confirmBusy = (TruckBuy.confirmBusy or 0) + 1
            task.spawn(function()
                pcall(ConfirmNow, list)
                TruckBuy.confirmBusy = TruckBuy.confirmBusy - 1
            end)
        end

        for _ = 1, #jobs * 3 + 10 do
            if not TruckBuy.running or TruckBuy.runId ~= myRun then break end

            local parts = {}
            for _, job in ipairs(jobs) do
                if job.target.Parent and not job.skipped and not job.done and not TryClaim(job) then
                    table.insert(parts, job.target)
                end
            end
            if #parts == 0 then
                Confirm()
                break
            end

            local cluster, bedCF, bedPos = PlanBed(parts, function(p) return byTarget[p].tries end, lastPos, yaw)
            SetHold(bedCF)
            lastPos = bedPos
            task.wait(tpPreFire)

            local deadline = tick() + tpOwnTimeout
            repeat
                local all = true
                for _, p in ipairs(cluster) do
                    local job = byTarget[p]
                    if not job.done and p.Parent and not TryClaim(job) then all = false end
                end
                if all then break end
                RunService.Heartbeat:Wait()
            until tick() > deadline or not TruckBuy.running

            for _, p in ipairs(cluster) do
                local job = byTarget[p]
                if not job.done and p.Parent then
                    job.tries = (job.tries or 0) + 1
                    if job.tries >= tpMaxVisits then job.skipped = true end
                end
            end
            Confirm()
        end

        local sent = 0
        for _, job in ipairs(jobs) do if job.done then sent = sent + 1 end end
        for _, job in ipairs(jobs) do
            if not job.done and job.target.Parent then
                Gift.sent[job.target] = nil
                homeTargets[job.target] = nil
            end
        end
        return #jobs > 0 and sent == #jobs
    end

    -- TruckBuy Jobs
    local function BuildJobs(item, counter, homeMainCF, uprightRot, model, isGiftItem)
        local jobs = {}
        local pm = workspace:FindFirstChild("PlayerModels")
        if not pm then return jobs end

        if not homeGroundY then
            homeGroundY = FindGroundY(HomeOrigin(homeMainCF, uprightRot), { model, Player.Character })
        end

        for _, m in ipairs(pm:GetChildren()) do
            local main = m:IsA("Model") and m:FindFirstChild("Main")
            if main and main:IsA("BasePart") and not Gift.sent[main] and not homeTargets[main]
               and (main.Position - counter.Position).Magnitude <= 30 then
                local mine
                if isGiftItem then
                    mine = Gift.PurchasedId(m) == item.BoxItemName and IsMine(m)
                else
                    local v = m:FindFirstChild("PurchasedBoxItemName")
                    mine = m.Name:find("Box Purchased by", 1, true) ~= nil
                        and (m.Name:find(Player.Name, 1, true) or m.Name:find(Player.DisplayName, 1, true)) ~= nil
                        and v ~= nil and v.Value == item.BoxItemName
                end
                if mine then
                    placedCount = placedCount + 1
                    local cf = HomeGridCF(placedCount, homeMainCF, uprightRot, main, homeGroundY)
                    homeTargets[main] = cf
                    Gift.sent[main] = true
                    table.insert(jobs, { target = main, goal = cf })
                end
            end
        end
        return jobs
    end

    function TruckBuy.Stop()
        TruckBuy.running = false
    end

    -- TruckBuy Start
    function TruckBuy.Start(item, totalQty, onDone)
        if TruckBuy.running then return false, "Already running." end
        if isBuying then return false, "Stop the normal Auto Buy first." end
        if not item then return false, "Select an item first." end
        if item.IsBlueprint then return false, "Blueprints aren't supported by Truck Auto Buy." end
        if not item.Store or not StoreConfigs[item.Store] then
            return false, "That item's store isn't supported."
        end

        local model, err, bedCFv, bedSz = FindTruck()
        if not model then return false, err end

        local funds = FetchFunds()
        if funds == nil then return false, "Couldn't read your money." end
        if funds < item.Price then return false, "Need more money!" end
        if funds < item.Price * totalQty then
            totalQty = math.floor(funds / item.Price)
        end

        truckModel = model
        truckMain = model.PrimaryPart
        pivotOffset = truckMain.CFrame:ToObjectSpace(model:GetPivot())
        bedOff = bedCFv
        bedSize = bedSz

        local homeMainCF = truckMain.CFrame
        local _, yaw = homeMainCF:ToOrientation()
        local uprightRot = CFrame.Angles(0, yaw, 0)

        cancelBuy = false
        TruckBuy.running = true
        TruckBuy.runId = (TruckBuy.runId or 0) + 1
        local myRun = TruckBuy.runId
        EnableNoclip(model)
        placedCount = 0
        homeGroundY = nil
        homeTargets = {}

        pcall(function()
            savedOcclusion = Player.DevCameraOcclusionMode
            Player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
        end)

        task.spawn(function()
            FetchAllNPCIDs()
            SetHold(homeMainCF)
            Say(("Truck Auto Buy started: 0 / %d"):format(totalQty))
            local prog = NewProgress("AutoBuy", totalQty)
            local isGiftItem = item.IsGift == true
            if isGiftItem then Gift.Reset(); Gift.Begin(item) end

            local bought, restockTimer, scoopFails = 0, 0, 0
            local scoopTries = setmetatable({}, { __mode = "k" })

            while TruckBuy.running and TruckBuy.runId == myRun and bought < totalQty do
                local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
                if not model.Parent or not (hum and hum.SeatPart) then
                    Say("You left the driver seat. Stopping.")
                    break
                end

                local need = totalQty - bought
                local cands = ResolveItemParts(item, need, isGiftItem)

                if #cands == 0 then
                    task.wait(restockPollRate)
                    restockTimer = restockTimer + restockPollRate
                    if restockTimer >= restockTimeout then
                        Say("Out of stock. Stopping.")
                        break
                    end
                    continue
                end
                restockTimer = 0

                local counter = GetCounterPart(item.Store)
                if not counter then
                    Say("Couldn't find the store counter.")
                    break
                end

                -- normal items
                if not isGiftItem then
                    local purchased, why = NormalBatch(item, cands, need, counter, homeMainCF, uprightRot, model, yaw, myRun)
                    if not purchased then
                        if why == "cashier" then
                            Say("Couldn't reach the cashier.")
                            break
                        end
                        scoopFails = scoopFails + 1
                        if scoopFails >= 3 then
                            Say("Couldn't take ownership of the boxes. Stopping.")
                            break
                        end
                        continue
                    end
                    scoopFails = 0
                    bought = bought + #purchased
                    prog.Update(math.min(bought, totalQty))
                    if #purchased == 0 and TruckBuy.running then task.wait(0.5) end
                    continue
                end

                -- scoop
                local fit = math.min(bedSize.X, bedSize.Z) - 0.4
                local slots = CounterSlots(counter, cands[1], math.min(need, #cands), fit)
                local batch = Scoop(cands, slots, scoopTries, yaw)

                if #batch == 0 then
                    scoopFails = scoopFails + 1
                    if scoopFails >= 3 then
                        Say("Couldn't take ownership of the boxes. Stopping.")
                        break
                    end
                    continue
                end
                scoopFails = 0

                local npcArg, npcName = GetNPCArgForItem(item.Store, batch[1])
                if not npcArg or not npcArg.ID then
                    Say("Couldn't reach the cashier.")
                    break
                end

                -- buy
                local purchased = {}
                for i, box in ipairs(batch) do
                    if not TruckBuy.running or TruckBuy.runId ~= myRun then break end
                    local okBuy = BuyBox(box, npcArg, npcName, item, slots[i])
                    if okBuy then table.insert(purchased, box) end

                    prog.Update(math.min(bought + math.max(Gone(batch), #purchased), totalQty))
                end

                -- send
                local allSent = false
                if TruckBuy.running and TruckBuy.runId == myRun then
                    local jobs = BuildJobs(item, counter, homeMainCF, uprightRot, model, isGiftItem)
                    allSent = SendJobs(jobs, myRun, yaw)
                end

                for _, b in ipairs(batch) do
                    if b.Parent and IsSuccessParent(b.Parent) and not table.find(purchased, b) then
                        table.insert(purchased, b)
                    end
                end

                if not allSent then
                    PlaceHome(purchased, homeMainCF, uprightRot, model)
                    SweepLeftovers(item, homeMainCF, uprightRot, model)
                end

                bought = bought + math.max(#purchased, Gone(batch))
                prog.Update(math.min(bought, totalQty))

                if #purchased == 0 and TruckBuy.running then
                    task.wait(0.5)
                end
            end

            -- wait for the last arrival checks
            local t0 = tick()
            while (TruckBuy.confirmBusy or 0) > 0 and tick() - t0 < 1.5 do task.wait() end
            TruckBuy.confirmBusy = 0
            pcall(function()
                if model.Parent then SweepLeftovers(item, homeMainCF, uprightRot, model) end
            end)

            if TruckBuy.runId ~= myRun then return end
            if isGiftItem then Gift.StopPM() end

            Cleanup(homeMainCF)
            prog.Finish(bought >= totalQty, math.min(bought, totalQty))
            if onDone then onDone() end
        end)

        return true
    end
end

-- special purchase: move to the counter, spam buy once
local function SpecialPurchase(mainPart, item)
    local savedQuick = quickPurchase
    quickPurchase = false
    cancelBuy = false
    local ok, purchased = pcall(function()
        local npcArg, resolvedNPCName = PositionForPurchase(mainPart, item, nil)
        if not npcArg then return false end
        local bought = SpamPurchase(mainPart, npcArg, item.Name, resolvedNPCName)
        return bought
    end)
    quickPurchase = savedQuick
    return ok and purchased or false
end

local function PurchaseBlueprintPart(mainPart, item)
    return SpecialPurchase(mainPart, item)
end

local boxOpenTimeout = 10

local function OpenBlueprintBox(boxItemName)
    local PlayerModels = workspace:FindFirstChild("PlayerModels")
    if not PlayerModels then return false end

    local deadline = tick() + boxOpenTimeout

    while tick() < deadline do
        for _, model in ipairs(PlayerModels:GetChildren()) do
            if model:IsA("Model") and model.Name:find("Box Purchased by") then
                local nameVal = model:FindFirstChild("PurchasedBoxItemName")
                if nameVal and nameVal.Value == boxItemName then
                    local char = Player.Character
                    local head = char and char:FindFirstChild("Head")
                    if head then
                        Interact:FireServer(model, "Open box", head.CFrame)
                        task.wait(0.5)
                        return true
                    end
                end
            end
        end
        task.wait(0.2)
    end

    return false
end

local isBuyingBlueprints = false

local function RunBlueprintLoop(ShopItems, onDone)
    isBuyingBlueprints = true

    FetchAllNPCIDs()

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local returnCF = root and root.CFrame

    local blueprints = {}
    for _, item in ipairs(ShopItems) do
        if item.IsBlueprint then
            table.insert(blueprints, item)
        end
    end

    if #blueprints == 0 then
        isBuyingBlueprints = false
        if onDone then onDone() end
        return
    end


    for _, item in ipairs(blueprints) do
        if not isBuyingBlueprints then break end

        local parts = ResolveItemParts(item, 1)
        if #parts == 0 then
            continue
        end

        local mainPart = parts[1]
        if not mainPart or not mainPart.Parent then
            continue
        end

        local blueprintsFolder = Player:FindFirstChild("PlayerBlueprints")
            and Player.PlayerBlueprints:FindFirstChild("Blueprints")
        if blueprintsFolder and blueprintsFolder:FindFirstChild(item.BoxItemName) then
            continue
        end

        local funds = FetchFunds()
        if funds == nil or funds < item.Price then
            continue
        end

        local purchased = PurchaseBlueprintPart(mainPart, item)

        if purchased then
            local boxName = item.BoxItemName or item.Name
            OpenBlueprintBox(boxName)
        else
        end

        task.wait(0.2)
    end

    local returnChar = Player.Character
    local returnRoot = returnChar and returnChar:FindFirstChild("HumanoidRootPart")
    if returnRoot and returnCF then
        returnRoot.CFrame = returnCF
    end

    isBuyingBlueprints = false
    if onDone then onDone() end
end

local function ShopNotify(text)
    local ok = pcall(function() Notify("Azure", text, 3) end)
    if not ok then
        pcall(function()
            StarterGui:SetCore("SendNotification", { Title = "Azure", Text = text, Duration = 3 })
        end)
    end
end

function ShopModule.Init(Tab, lot)
    if lot ~= nil then lotModuleRef = lot end

    shopItemList = LoadItemList()
    local ShopItems = shopItemList

    if not ShopItems or #ShopItems == 0 then
        Tab:CreateSection("Hardware Store")
        return
    end

    local SelectedItem = ShopItems[1]
    local Quantity = 1

    local PurchaseBtn
    local Catalog

    local function RefreshFundsCache()
        task.spawn(function()
            local f = FetchFunds()
            if f ~= nil then cachedFunds = f end
        end)
    end

    local function UpdateDisplay()
        if not SelectedItem then return end
        if Catalog and Catalog.SetDisplay then
            Catalog:SetDisplay(("%s  $%d"):format(SelectedItem.Name, SelectedItem.Price * Quantity))
        end
    end

    local function SetBuyingState(buying)
        if not PurchaseBtn then return end
        if buying then
            PurchaseBtn:SetFullText("Abort Purchase")
        else
            PurchaseBtn:SetFullText("Purchase")
            RefreshFundsCache()
            UpdateDisplay()
        end
    end

    Tab:CreateSection("Stores")

    Catalog = Tab:CreateImageSelector("Select an Item", {
        MultiSelect = false,
        VisibleRows = 3,
        SlotSize = UDim2.new(0, 73, 0, 73),
    }, function(name)
        for _, item in pairs(ShopItems) do
            if item.Name == name then
                SelectedItem = item
                break
            end
        end
        UpdateDisplay()
    end)

    local BlueprintSlotObjs = {}
    local SlotRefs = {}

    for _, item in ipairs(ShopItems) do
        pcall(function()
            local slotObj = Catalog:AddSlot("", item.Name, "$" .. tostring(item.Price))
            SlotRefs[item.Name] = { slotObj = slotObj, item = item }
            if item.IsBlueprint then
                BlueprintSlotObjs[item.Name] = slotObj
            end
        end)
    end

    task.spawn(function()
        for _, item in ipairs(ShopItems) do
            task.wait()
            pcall(function()
                if not item.Image or item.Image == "" then return end
                local ref = SlotRefs[item.Name]
                if not ref or not ref.slotObj.ImageLabel then return end
                ref.slotObj.ImageLabel.Image = item.Image
            end)
        end
    end)

    Tab:CreateSlider("Quantity", 1, 1000, 1, function(val)
        Quantity = val
        UpdateDisplay()
    end)

    local TruckMode = false

    PurchaseBtn = Tab:CreateAction("Purchase", "", function()
        if TruckBuy.running then
            TruckBuy.Stop()
            return
        end
        if isBuying then
            cancelBuy = true
            isBuying = false
            return
        end

        if TruckMode then
            local ok, err = TruckBuy.Start(SelectedItem, Quantity, function()
                SetBuyingState(false)
            end)
            if ok then
                SetBuyingState(true)
            else
                pcall(function() Notify("Azure", err or "Couldn't start.", 3) end)
            end
            return
        end

        if not SelectedItem then return end
        if lotModuleRef == nil then return end
        if not SelectedItem.Store then return end
        if not StoreConfigs[SelectedItem.Store] then return end
        if lotModuleRef.IsBusy() then return end

        local funds = FetchFunds()
        if funds == nil then return end
        if funds < SelectedItem.Price then
            ShopNotify("Need more money!")
            return
        end

        local totalCost = SelectedItem.Price * Quantity
        local targetQty = Quantity
        if funds < totalCost then
            targetQty = math.floor(funds / SelectedItem.Price)
        end

        local char = Player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local pressedCF = root and root.CFrame

        SetBuyingState(true)

        task.spawn(function()
            RunBuyLoop(SelectedItem, targetQty, pressedCF, function()
                SetBuyingState(false)
            end)
        end)
    end, false)

    Tab:CreateToggle("Truck Auto Buy", false, function(state)
        TruckMode = state
        if state then
            pcall(function()
                Notify("Azure", "Truck mode on: sit in your truck and press Purchase.", 3)
            end)
        else
            TruckBuy.Stop()
        end
    end)

    RefreshFundsCache()
    task.spawn(function()
        while true do
            task.wait(3)
            RefreshFundsCache()
        end
    end)

    UpdateDisplay()
    ShopModule.UpdateDisplay = UpdateDisplay

    Tab:CreateSection("Special")

    Tab:CreateAction("Power of Ease ($10,009,000)", "", function()
        task.spawn(PurchasePowerOfEase)
    end, false)

    local BlueprintItems = {}
    for _, item in ipairs(ShopItems) do
        if item.IsBlueprint then
            table.insert(BlueprintItems, item)
        end
    end

    local function CheckAllBlueprintsOwned()
        if #BlueprintItems == 0 then return false end
        local playerBP = Player:FindFirstChild("PlayerBlueprints")
        if not playerBP then return false end
        local blueprintsFolder = playerBP:FindFirstChild("Blueprints")
        if not blueprintsFolder then return false end
        local owned = 0
        for _, item in ipairs(BlueprintItems) do
            if blueprintsFolder:FindFirstChild(item.BoxItemName) then
                owned += 1
            end
        end
        return owned >= #BlueprintItems
    end

    local BlueprintBtn

    local function GetTotalBlueprintCost()
        local blueprintsFolder = Player:FindFirstChild("PlayerBlueprints")
            and Player.PlayerBlueprints:FindFirstChild("Blueprints")
        local total = 0
        for _, item in ipairs(BlueprintItems) do
            local owned = blueprintsFolder and blueprintsFolder:FindFirstChild(item.BoxItemName)
            if not owned then
                total += tonumber(item.Price) or 0
            end
        end
        return total
    end

    local function UpdateBlueprintBtnState()
        if not BlueprintBtn then return end
        if isBuyingBlueprints then return end
        local allOwned = CheckAllBlueprintsOwned()
        BlueprintBtn:SetDisabled(allOwned)
        if allOwned then
            BlueprintBtn:SetFullText("All Blueprints Owned")
        else
            local total = GetTotalBlueprintCost()
            if total > 0 then
                BlueprintBtn:SetFullText("Purchase All Blueprints ($" .. tostring(total) .. ")")
            else

                BlueprintBtn:SetFullText("Purchase All Blueprints")
            end
        end
    end

    BlueprintBtn = Tab:CreateAction("Purchase All Blueprints", "", function()
        if isBuyingBlueprints then
            isBuyingBlueprints = false
            UpdateBlueprintBtnState()
            return
        end
        BlueprintBtn:SetFullText("Stop")
        task.spawn(function()
            RunBlueprintLoop(ShopItems, function()
                UpdateBlueprintBtnState()
            end)
        end)
    end, false)

    UpdateBlueprintBtnState()

    local rukiryItems = {
        { BoxItemName = "CanOfWorms", GoalCF = CFrame.new(317.3, 46.0, 1918.1) },
        { BoxItemName = "BagOfSand", GoalCF = CFrame.new(319.5, 46.0, 1914.9) },
        { BoxItemName = "LightBulb", GoalCF = CFrame.new(322.4, 43.6, 1916.4) },
    }

    local rukiryPlayerCf = CFrame.new(320.6, 45.8, 1919.2)

    local RukiryBtn
    local isBuyingRukiry = false

    local function PurchaseRukiryItem(mainPart, item, goalCF)
        local purchased = SpecialPurchase(mainPart, item)

        if purchased then
            task.wait(0.05)

            local PlayerModels = workspace:FindFirstChild("PlayerModels")
            local existingModels = {}
            if PlayerModels then
                for _, m in ipairs(PlayerModels:GetChildren()) do
                    existingModels[m] = true
                end
            end

            local boxModel = mainPart and mainPart.Parent
            if boxModel and boxModel:IsA("Model") then
                local ch = Player.Character
                local head = ch and ch:FindFirstChild("Head")
                if head then
                    Interact:FireServer(boxModel, "Open box", head.CFrame)
                end
            end

            local spawnedPart = nil
            local deadline = tick() + 5
            while tick() < deadline do
                task.wait(0.1)
                if PlayerModels then
                    for _, m in ipairs(PlayerModels:GetChildren()) do
                        if not existingModels[m] and m:IsA("Model") then
                            local itemNameVal = m:FindFirstChild("ItemName")
                            if not (itemNameVal and itemNameVal.Value == item.BoxItemName) then continue end
                            local ownerFolder = m:FindFirstChild("Owner")
                            local ownerString = ownerFolder and ownerFolder:FindFirstChild("OwnerString")
                            if not (ownerString and ownerString.Value == Player.Name) then continue end
                            local foundMain = m:FindFirstChild("Main")
                            if foundMain then
                                spawnedPart = foundMain
                                break
                            end
                        end
                    end
                end
                if spawnedPart then break end
            end

            if spawnedPart and spawnedPart.Parent then
                lotModuleRef.TeleportMany({ { target = spawnedPart, goalCF = goalCF } })
                if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
            else
            end
        end

        return purchased
    end

    local function RunRukiryLoop()
        isBuyingRukiry = true
        FetchAllNPCIDs()

        local returnChar = Player.Character
        local returnRoot = returnChar and returnChar:FindFirstChild("HumanoidRootPart")
        local rukiryReturnCF = returnRoot and returnRoot.CFrame

        for _, rukiryItem in ipairs(rukiryItems) do
            if not isBuyingRukiry then break end

            local itemDef = nil
            for _, shopItem in ipairs(ShopItems) do
                if shopItem.BoxItemName == rukiryItem.BoxItemName then
                    itemDef = shopItem
                    break
                end
            end

            if not itemDef then
                continue
            end

            local funds = FetchFunds()
            if funds == nil or funds < itemDef.Price then
                continue
            end

            local parts = ResolveItemParts(itemDef, 1)
            if #parts == 0 then
                continue
            end

            local mainPart = parts[1]
            if not mainPart or not mainPart.Parent then
                continue
            end

            local purchased = PurchaseRukiryItem(mainPart, itemDef, rukiryItem.GoalCF)

            if purchased then
            else
            end

            task.wait(0.2)
        end

        local retChar = Player.Character
        local retRoot = retChar and retChar:FindFirstChild("HumanoidRootPart")
        if retRoot then retRoot.CFrame = rukiryPlayerCf end

        local axeModel = nil
        local axeDeadline = tick() + 20
        while tick() < axeDeadline do
            task.wait(0.2)
            local PlayerModels = workspace:FindFirstChild("PlayerModels")
            if not PlayerModels then continue end

            local ch = Player.Character
            local root = ch and ch:FindFirstChild("HumanoidRootPart")

            for _, m in ipairs(PlayerModels:GetChildren()) do
                if not (m:IsA("Model") and m.Name == "Model") then continue end
                local toolName = m:FindFirstChild("ToolName")
                if not (toolName and toolName.Value == "Rukiryaxe") then continue end
                local ownerFolder = m:FindFirstChild("Owner")
                local ownerString = ownerFolder and ownerFolder:FindFirstChild("OwnerString")
                if not (ownerString and ownerString.Value == "") then continue end
                local lastInteraction = ownerFolder and ownerFolder:FindFirstChild("LastInteraction")
                if not (lastInteraction and lastInteraction.Value == 0) then continue end
                if root then
                    local handle = m:FindFirstChild("Handle") or m.PrimaryPart
                    if handle and (handle.Position - root.Position).Magnitude > 50 then continue end
                end
                axeModel = m
                break
            end

            if axeModel then break end
        end

        if axeModel then
            local handle = axeModel:FindFirstChild("Handle") or axeModel.PrimaryPart
            if handle then
                lotModuleRef.TeleportMany({ { target = handle, goalCF = handle.CFrame * CFrame.new(0, -1, 0) } })
                if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
                task.wait(0.1)
                Interact:FireServer(axeModel, "Pick up tool", handle.CFrame)
                task.wait(0.1)
                local rc = Player.Character
                local rr = rc and rc:FindFirstChild("HumanoidRootPart")
                if rr and rukiryReturnCF then
                    rr.CFrame = rukiryReturnCF
                end
            else
            end
        else
        end

        isBuyingRukiry = false
        RukiryBtn:SetFullText("Purchase Rukiry Axe ($7,400)")
    end

    RukiryBtn = Tab:CreateAction("Purchase Rukiry Axe ($7,400)", "", function()
        if isBuyingRukiry then
            isBuyingRukiry = false
            RukiryBtn:SetFullText("Purchase Rukiry Axe ($7,400)")
            return
        end
        RukiryBtn:SetFullText("Stop")
        task.spawn(RunRukiryLoop)
    end, false)

    Tab:CreateSection("Settings")

    local QuickPurchaseToggle = Tab:CreateToggle("Quick Purchase", false, function(state)
        quickPurchase = state
        quickNeedsNear = false
    end)

    local AutoRespawnToggle = Tab:CreateToggle("Auto Respawn", false, function(state)
        allowNuclearReset = state
    end)

    AutoRespawnToggle:AddTooltip(
        "If a cashier stays stuck after multiple soft resets, respawn\n" ..
        "your character to free it so buying can continue."
    )

    local function GetBlueprintsFolder()
        local playerBP = Player:FindFirstChild("PlayerBlueprints")
        return playerBP and playerBP:FindFirstChild("Blueprints")
    end

    local function UpdateBlueprintSlots()
        local bpFolder = GetBlueprintsFolder()
        for _, item in ipairs(BlueprintItems) do
            local owned = bpFolder ~= nil and bpFolder:FindFirstChild(item.BoxItemName) ~= nil
            local slotObj = BlueprintSlotObjs[item.Name]
            if slotObj then slotObj:SetEnabled(not owned) end
        end
    end

    local bpFolderConns = {}

    local function WireBlueprintFolder(folder)
        for _, c in ipairs(bpFolderConns) do c:Disconnect() end
        bpFolderConns = {}
        if not folder then return end
        table.insert(bpFolderConns, folder.ChildAdded:Connect(function()
            UpdateBlueprintSlots()
            UpdateBlueprintBtnState()
        end))
        table.insert(bpFolderConns, folder.ChildRemoved:Connect(function()
            UpdateBlueprintSlots()
            UpdateBlueprintBtnState()
        end))
    end

    local function WatchPlayerBlueprints()
        local playerBP = Player:FindFirstChild("PlayerBlueprints")
        if not playerBP then
            Player.ChildAdded:Connect(function(child)
                if child.Name ~= "PlayerBlueprints" then return end
                local sub = child:FindFirstChild("Blueprints")
                if sub then
                    WireBlueprintFolder(sub)
                    UpdateBlueprintSlots()
                    UpdateBlueprintBtnState()
                else
                    child.ChildAdded:Connect(function(subchild)
                        if subchild.Name == "Blueprints" then
                            WireBlueprintFolder(subchild)
                            UpdateBlueprintSlots()
                            UpdateBlueprintBtnState()
                        end
                    end)
                end
            end)
            return
        end

        local folder = playerBP:FindFirstChild("Blueprints")
        if folder then
            WireBlueprintFolder(folder)
        else
            playerBP.ChildAdded:Connect(function(child)
                if child.Name == "Blueprints" then
                    WireBlueprintFolder(child)
                    UpdateBlueprintSlots()
                    UpdateBlueprintBtnState()
                end
            end)
        end

        Player.ChildRemoved:Connect(function(child)
            if child.Name == "PlayerBlueprints" then
                for _, c in ipairs(bpFolderConns) do c:Disconnect() end
                bpFolderConns = {}
                UpdateBlueprintSlots()
                UpdateBlueprintBtnState()
                WatchPlayerBlueprints()
            end
        end)
    end

    WatchPlayerBlueprints()
    UpdateBlueprintSlots()
    UpdateBlueprintBtnState()
end

function ShopModule.GetItems()
    return shopItemList
end

function ShopModule.GetStock(itemName)
    if not shopItemList then return nil end
    for _, i in ipairs(shopItemList) do
        if i.Name == itemName then
            return #ResolveItemParts(i, 9999, true), i.Price
        end
    end
    return nil
end

function ShopModule.GetFunds()
    return FetchFunds()
end

function ShopModule.IsBuying()
    return isBuying
end

function ShopModule.Stop()
    if isBuying then cancelBuy = true end
    isBuying = false
end

function ShopModule.PurchaseItem(itemName, quantity, pressedCF, onDone)
    if isBuying then return false, "already buying" end
    if not shopItemList then return false, "not initialised" end

    local item
    for _, i in ipairs(shopItemList) do
        if i.Name == itemName then item = i; break end
    end

    if not item then return false, "item not found" end
    if not item.Store then return false, "item has no store" end
    if not StoreConfigs[item.Store] then return false, "no store config" end

    quantity = math.max(1, quantity or 1)
    pressedCF = pressedCF or (function()
        local c = Player.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        return r and r.CFrame
    end)()

    task.spawn(function()
        RunBuyLoop(item, quantity, pressedCF, onDone)
    end)

    return true
end

task.spawn(FetchAllNPCIDs)

return ShopModule
]===]

local ItemListSource = [===[return {

    { BoxItemName = "BasicHatchet", Store = "WoodRUs" },
    { BoxItemName = "Axe1", Store = "WoodRUs" },
    { BoxItemName = "Axe2", Store = "WoodRUs" },
    { BoxItemName = "Axe3", Store = "WoodRUs" },
    { BoxItemName = "SilverAxe", Store = "WoodRUs" },
    { BoxItemName = "BluesteelAxe", Store = "WoodRUs" },

    { BoxItemName = "StraightConveyor", Store = "WoodRUs" },
    { BoxItemName = "TightTurnConveyor", Store = "WoodRUs" },
    { BoxItemName = "TiltConveyor", Store = "WoodRUs" },
    { BoxItemName = "ConveyorFunnel", Store = "WoodRUs" },
    { BoxItemName = "ConveyorSwitch", Store = "WoodRUs" },
    { BoxItemName = "StraightSwitchConveyorLeft", Store = "WoodRUs" },
    { BoxItemName = "StraightSwitchConveyorRight",Store = "WoodRUs" },
    { BoxItemName = "LogSweeper", Store = "WoodRUs" },
    { BoxItemName = "ConveyorSupports", Store = "WoodRUs" },
    { BoxItemName = "TightTurnConveyorSupports", Store = "WoodRUs" },

    { BoxItemName = "Sawmill", Store = "WoodRUs" },
    { BoxItemName = "Sawmill2", Store = "WoodRUs" },
    { BoxItemName = "Sawmill3", Store = "WoodRUs" },
    { BoxItemName = "Sawmill4", Store = "WoodRUs" },
    { BoxItemName = "Sawmill4L", Store = "WoodRUs" },
    { BoxItemName = "ChopSaw", Store = "WoodRUs" },

    { BoxItemName = "Wire", Store = "WoodRUs" },
    { BoxItemName = "IcicleWireMaple", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireCandy", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireHalloween", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireHalloweenGreen", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireAmber", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireBlue", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireGreen", Store = "FurnitureStore" },
    { BoxItemName = "IcicleWireRed", Store = "FurnitureStore" },
    { BoxItemName = "NeonWireWhite", Store = "LogicStore" },
    { BoxItemName = "NeonWireRed", Store = "LogicStore" },
    { BoxItemName = "NeonWireOrange", Store = "LogicStore" },
    { BoxItemName = "NeonWireYellow", Store = "LogicStore" },
    { BoxItemName = "NeonWireGreen", Store = "LogicStore" },
    { BoxItemName = "NeonWireCyan", Store = "LogicStore" },
    { BoxItemName = "NeonWireBlue", Store = "LogicStore" },
    { BoxItemName = "NeonWireViolet", Store = "LogicStore" },
    { BoxItemName = "Button0", Store = "WoodRUs" },
    { BoxItemName = "Lever0", Store = "WoodRUs" },
    { BoxItemName = "PressurePlate", Store = "WoodRUs" },
    { BoxItemName = "GateNOT", Store = "LogicStore" },
    { BoxItemName = "SignalSustain", Store = "LogicStore" },
    { BoxItemName = "SignalDelay", Store = "LogicStore" },
    { BoxItemName = "GateAND", Store = "LogicStore" },
    { BoxItemName = "GateOR", Store = "LogicStore" },
    { BoxItemName = "GateXOR", Store = "LogicStore" },
    { BoxItemName = "ClockSwitch", Store = "LogicStore" },
    { BoxItemName = "WoodChecker", Store = "LogicStore" },
    { BoxItemName = "Laser", Store = "LogicStore" },
    { BoxItemName = "LaserReceiver", Store = "LogicStore" },
    { BoxItemName = "Hatch", Store = "LogicStore" },

    { BoxItemName = "UtilityTruck", Store = "WoodRUs" },
    { BoxItemName = "UtilityTruck2", Store = "CarStore" },
    { BoxItemName = "Pickup1", Store = "CarStore" },
    { BoxItemName = "SmallTrailer", Store = "CarStore" },
    { BoxItemName = "Trailer2", Store = "CarStore" },

    { BoxItemName = "Seat_Armchair", Store = "FurnitureStore" },
    { BoxItemName = "Seat_Loveseat", Store = "FurnitureStore" },
    { BoxItemName = "Bed1", Store = "FurnitureStore" },
    { BoxItemName = "FloorLamp1", Store = "FurnitureStore" },
    { BoxItemName = "Lamp1", Store = "FurnitureStore" },
    { BoxItemName = "WallLight1", Store = "FurnitureStore" },
    { BoxItemName = "WallLight2", Store = "FurnitureStore" },
    { BoxItemName = "Refridgerator", Store = "FurnitureStore" },
    { BoxItemName = "Stove", Store = "FurnitureStore" },
    { BoxItemName = "Dishwasher", Store = "FurnitureStore" },
    { BoxItemName = "Toilet", Store = "FurnitureStore" },
    { BoxItemName = "FireworkLauncher", Store = "FurnitureStore" },
    { BoxItemName = "GlassDoor1", Store = "FurnitureStore" },
    { BoxItemName = "GlassPane4", Store = "FurnitureStore" },
    { BoxItemName = "GlassPane3", Store = "FurnitureStore" },
    { BoxItemName = "GlassPane2", Store = "FurnitureStore" },
    { BoxItemName = "GlassPane1", Store = "FurnitureStore" },
    { BoxItemName = "2026CGift_White", Store = "FurnitureStore", IsGift = true },
    { BoxItemName = "2026CGift_Wobble", Store = "FurnitureStore", IsGift = true },
    { BoxItemName = "2026CGift_Fragile", Store = "WoodRUs", IsGift = true },
    { BoxItemName = "2026CGift_Dice", Store = "WoodRUs", IsGift = true },
    { BoxItemName = "2026CGift_Green", Store = "FineArt", IsGift = true },
    { BoxItemName = "2026CGift_Puzzling", Store = "FineArt", IsGift = true },
    { BoxItemName = "2026CGift_Fixie", Store = "CarStore", IsGift = true },

    { BoxItemName = "Painting3", Store = "FineArt" },
    { BoxItemName = "Painting2", Store = "FineArt" },
    { BoxItemName = "Painting1", Store = "FineArt" },
    { BoxItemName = "Painting7", Store = "FineArt" },
    { BoxItemName = "Painting6", Store = "FineArt" },
    { BoxItemName = "Painting9", Store = "FineArt" },
    { BoxItemName = "Painting8", Store = "FineArt" },

    { BoxItemName = "BagOfSand", Store = "WoodRUs" },
    { BoxItemName = "CanOfWorms", Store = "ShackShop" },
    { BoxItemName = "LightBulb", Store = "FurnitureStore" },
    { BoxItemName = "Dynamite", Store = "ShackShop" },
    { BoxItemName = "WorkLight", Store = "WoodRUs" },

    { BoxItemName = "Wall2Tall", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2Short", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2TallThin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2ShortThin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2TallCorner", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2Corner", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall2ShortCorner", Store = "WoodRUs", IsBlueprint = true },

    { BoxItemName = "Wall1Tall", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1Short", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1TallThin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1ShortThin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1TallCorner", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1Corner", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall1ShortCorner", Store = "WoodRUs", IsBlueprint = true },

    { BoxItemName = "Wall3Tall", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall3", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall3TallThin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall3Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall3TallCorner", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wall3Corner", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor1Large", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor1Small", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor1Tiny", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor2Large", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor2", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor2Small", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Floor2Tiny", Store = "WoodRUs", IsBlueprint = true },

    { BoxItemName = "Wedge1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge1_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge2", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge2_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge3", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge3_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge4", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge4_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge5", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge5_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge6", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge6_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge7", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge7_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge8", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge8_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge9", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge9_Thin", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge10", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Wedge10_Thin", Store = "WoodRUs", IsBlueprint = true },

    { BoxItemName = "Stair1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Stair2", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Ladder1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Post", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Door1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Door2", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Door3", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Table1", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Table2", Store = "WoodRUs", IsBlueprint = true },
    { BoxItemName = "Chair1", Store = "WoodRUs", IsBlueprint = true },

    { BoxItemName = "Cabinet1CornerWide", Store = "FurnitureStore", IsBlueprint = true },
    { BoxItemName = "Cabinet1", Store = "FurnitureStore", IsBlueprint = true },
    { BoxItemName = "Cabinet1Thin", Store = "FurnitureStore", IsBlueprint = true },
    { BoxItemName = "Cabinet1CornerTight", Store = "FurnitureStore", IsBlueprint = true },
    { BoxItemName = "CounterTop1", Store = "FurnitureStore", IsBlueprint = true },
    { BoxItemName = "CounterTop1Thin", Store = "FurnitureStore", IsBlueprint = true },
    { BoxItemName = "CounterTop1Sink", Store = "FurnitureStore", IsBlueprint = true },
}
]===]

-- waypoints
do
	local tab = ui.category("Waypoints")
	local places = {
		{"The Den", CFrame.new(323, 49, 1930)},
		{"Lighthouse", CFrame.new(1464.8, 356.3, 3257.2)},
		{"Safari", CFrame.new(111.853, 11.0005, -998.805)},
		{"Bridge", CFrame.new(112.308, 11.0005, -782.358)},
		{"Bob's Shack", CFrame.new(260, 8, -2542)},
		{"EndTimes Cave", CFrame.new(113, -214, -951)},
		{"The Swamp", CFrame.new(-1209, 132, -801)},
		{"The Cabin", CFrame.new(1244, 66, 2306)},
		{"Volcano", CFrame.new(-1585, 625, 1140)},
		{"Boxed Cars", CFrame.new(509, 5.2, -1463)},
		{"Tiaga Peak", CFrame.new(1560, 410, 3274)},
		{"Land Store", CFrame.new(258, 5, -99)},
		{"Link's Logic", CFrame.new(4605, 3, -727)},
		{"Palm Island", CFrame.new(2549, -5, -42)},
		{"Palm Island 2", CFrame.new(1960, -5.900, -1501)},
		{"Palm Island 3", CFrame.new(4344, -5.900, -1813)},
		{"Fine Art Shop", CFrame.new(5207, -166, 719)},
		{"SnowGlow Biome", CFrame.new(-1086.85, -5.89978, -945.316)},
		{"Cave", CFrame.new(3581, -179, 430)},
		{"Shrine Of Sight", CFrame.new(-1600, 195, 919)},
		{"Fancy Furnishings", CFrame.new(491, 13, -1720)},
		{"Docks", CFrame.new(1114, 3.2, -197)},
		{"Strange Man", CFrame.new(1061, 20, 1131)},
		{"Wood Dropoff", CFrame.new(323.406, -2.8, 134.734)},
		{"Snow Biome", CFrame.new(889.955, 59.7999, 1195.55)},
		{"Wood RUs", CFrame.new(265, 5, 57)},
		{"Green Box", CFrame.new(-1668.05, 351.174, 1475.39)},
		{"Spawn", CFrame.new(172, 2, 74)},
		{"Cherry Meadow", CFrame.new(220.9, 59.8, 1305.8)},
		{"Bird Cave", CFrame.new(4813.1, 33.5, -978.8)},
	}

	local byName, names = {}, {}
	for _, p in ipairs(places) do
		byName[p[1]] = p[2]
		names[#names + 1] = p[1]
	end

	local areas = tab.section("Locations")
	areas.dropdown("Teleport to Area", function(v)
		functions.teleport(byName[v])
	end, names, nil, true)

	local plr = tab.section("Teleport to Player")
	plr.dropdown("Choose Player", functions.teleportToPlayer, nil, true, true)

	local base = tab.section("Teleport to Players Base")
	base.dropdown("Select Player Base", functions.teleportToBase, nil, true, true)
end

do
	local tab = ui.category("Shop")
	local cur
	local null = setmetatable({}, {__index = function() return function(self) return self end end})

	local function sec()
		if not cur then cur = tab.section("Shop") end
		return cur
	end

	-- adapter
	local api = {}

	function api:CreateSection(name)
		cur = tab.section(tostring(name))
		return null
	end

	function api:CreateRow()
		return self
	end

	function api:CreateInfoBox()
		return null
	end

	function api:CreateToggle(title, default, cb)
		local state = default == true
		local tip
		local tipShown = false
		local t = sec().toggle(title, function(v)
			state = v and true or false
			-- toggle explanation shows once
			if state and tip and not tipShown then
				tipShown = true
				ui.notify("notify", tip, 8)
			end
			if cb then cb(state) end
		end, default == true or nil)
		local obj = {}
		function obj:SetState(v)
			v = v and true or false
			if state == v then return end -- guard
			t:ChangeState(v)
		end
		function obj:GetState() return state end
		function obj:AddTooltip(text)
			tip = text
			return self
		end
		function obj:SetDisabled() end
		return obj
	end

	function api:CreateAction(title, btnText, cb)
		local obj = {Disabled = false}
		local function label(t)
			if t and t ~= "" then return title .. "  [" .. t .. "]" end
			return title
		end
		local b = sec().button(label(btnText), function()
			if obj.Disabled then return end
			if cb then cb() end
		end, true)
		if b and b.text then
			b.text.TextSize = 13
			b.text.TextTruncate = Enum.TextTruncate.AtEnd
		end
		function obj:SetText(t)
			if b and b.text then b.text.Text = label(t) end
		end
		function obj:SetFullText(t)
			if b and b.text then b.text.Text = t end
		end
		function obj:SetDisabled(d)
			self.Disabled = d and true or false
			if b and b.text then b.text.TextTransparency = d and 0.5 or 0 end
		end
		function obj:AddTooltip() return self end
		return obj
	end

	function api:CreateSlider(title, min, max, default, cb)
		default = math.clamp(tonumber(default) or min, min, max)
		sec().slider(title, function(v)
			if cb then cb(tonumber(v)) end
		end, min, max, default, true)
		local obj = {}
		function obj:AddTooltip() return self end
		function obj:SetDisabled() end
		return obj
	end

	-- the item picker: a searchable dropdown of "Name  $price"
	function api:CreateImageSelector(title, cfg, cb)
		local entries = {}
		local list = {} --Shared with the dropdown, it rebuilds from this table each time it opens
		local byDisplay = {}
		local pending = false
		local d = sec().dropdown(title, function(v)
			local n = byDisplay[v]
			if n and cb then cb(n) end
		end, list, nil, true)
		local function rebuild()
			pending = false
			for i = #list, 1, -1 do table.remove(list, i) end
			byDisplay = {}
			for _, e in ipairs(entries) do
				if e.enabled then
					local s = e.name .. "  " .. e.price
					list[#list + 1] = s
					byDisplay[s] = e.name
				end
			end
		end
		local function queue()
			if not pending then
				pending = true
				task.defer(rebuild)
			end
		end
		local obj = {}
		-- the text shown on the dropdown (item and the total price)
		function obj:SetDisplay(text)
			if d then pcall(function() d:Set(text, true) end) end
		end
		function obj:AddSlot(img, name, price)
			local e = {name = name, price = price or "", enabled = true}
			entries[#entries + 1] = e
			queue()
			local slot = {ImageLabel = {Image = ""}}
			function slot:SetEnabled(en)
				e.enabled = en and true or false
				queue()
			end
			return slot
		end
		return obj
	end

	for _, name in ipairs({"CreateToggle", "CreateAction", "CreateSlider", "CreateImageSelector"}) do
		local fn = api[name]
		api[name] = function(self, ...)
			local ok, res = pcall(fn, self, ...)
			if ok then return res end
			warn("[shop] " .. name .. " failed: " .. tostring(res))
			return null
		end
	end

	-- load
	task.spawn(function()
		local deadline = tick() + 20
		repeat task.wait() until lotModule or tick() > deadline
		if not lotModule then
			-- the shop still loads, it just cannot buy yet
			warn("[shop] the Items module did not load in time, buying will not work until it does")
		end
		task.wait(1)
		local okList, itemList = pcall(function() return loadstring(ItemListSource)() end)
		local okShop, shop = pcall(function() return loadstring(ShopSource)(services, remotes) end)
		if not (okShop and shop) then
			warn("[shop] load failed: " .. tostring(shop))
			return
		end
		shop.NotifyHandler = function(title, text, duration)
			ui.notify("notify", tostring(text), duration or 3, nil, {Title = ui.pickTitle(title)})
		end
		shop.ProgressHandler = function(title, text)
			return ui.notify("notify", tostring(text), 0, nil, {Progress = true, Title = ui.pickTitle(title)})
		end
		shop.LoadModule = function(name)
			if name == "LT2ItemList" and okList then return itemList end
			return nil
		end
		local ok, err = pcall(shop.Init, api, lotModule)
		if not ok then warn("[shop] init failed: " .. tostring(err)) end
		if not lotModule then
			-- the Items module was late, hand it over as soon as it is up
			task.spawn(function()
				repeat task.wait(0.5) until lotModule
				shop.SetLOT(lotModule)
			end)
		end
	end)
end

do
	local tab = ui.category("Wood")
	local cur
	local null = setmetatable({}, {__index = function() return function(self) return self end end})

	local function sec()
		if not cur then cur = tab.section("Tree Options") end
		return cur
	end

	-- adapter
	local api = {}

	function api:CreateSection(name)
		cur = tab.section(tostring(name))
		return null
	end

	function api:CreateRow()
		return self
	end

	function api:Notify(title, text)
		ui.notify("notify", tostring(text), 3, nil, {Title = ui.pickTitle(title)})
	end

	function api:CreateInfoBox()
		return null
	end

	function api:CreateToggle(title, default, cb)
		local on = default == true
		local t = sec().toggle(title, function(v)
			on = v and true or false
			if cb then cb(on) end
		end, default == true or nil)
		local obj = {}
		function obj:SetState(v)
			v = v and true or false
			if on == v then return end
			t:ChangeState(v)
		end
		function obj:GetState() return on end
		function obj:AddTooltip() return self end
		function obj:SetDisabled() end
		return obj
	end

	function api:CreateAction(title, btnText, cb)
		local obj = {Disabled = false}
		local function label(t)
			if t and t ~= "" then return title .. "  [" .. t .. "]" end
			return title
		end
		local b = sec().button(label(btnText), function()
			if obj.Disabled then return end
			if cb then cb() end
		end, true)
		if b and b.text then
			b.text.TextSize = 13
			b.text.TextTruncate = Enum.TextTruncate.AtEnd
		end
		function obj:SetText(t)
			if b and b.text then b.text.Text = label(t) end
		end
		function obj:SetFullText(t)
			if b and b.text then b.text.Text = t end
		end
		function obj:SetDisabled(d)
			self.Disabled = d and true or false
			if b and b.text then b.text.TextTransparency = d and 0.5 or 0 end
		end
		function obj:AddTooltip() return self end
		return obj
	end

	function api:CreateSlider(title, min, max, default, cb)
		default = math.clamp(tonumber(default) or min, min, max)
		sec().slider(title, function(v)
			if cb then cb(tonumber(v)) end
		end, min, max, default, true)
		local obj = {}
		function obj:AddTooltip() return self end
		function obj:SetDisabled() end
		return obj
	end

	-- searchable list, trees that are not on the map are left out
	function api:CreateDropdown(title, options, selected, cb)
		local names, hidden, list = {}, {}, {}
		for _, n in ipairs(options or {}) do names[#names + 1] = n end
		local current = selected
		local d

		local function rebuild()
			for i = #list, 1, -1 do table.remove(list, i) end
			for _, n in ipairs(names) do
				if not hidden[n] then list[#list + 1] = n end
			end
		end
		local function show()
			if not (d and current) then return end
			local text = hidden[current] and "None Found" or current
			pcall(function() d:Set(text, true) end)
		end

		rebuild()
		d = sec().dropdown(title, function(v)
			if hidden[v] then return end
			current = v
			if cb then cb(v) end
		end, list, nil, true)
		show()

		local obj = {}
		function obj:SetOptionDisabled(n, off)
			hidden[n] = off and true or nil
			rebuild()
			if current == n then show() end
		end
		function obj:AddOption(n, index)
			for _, e in ipairs(names) do
				if e == n then rebuild() return end
			end
			table.insert(names, math.clamp(tonumber(index) or (#names + 1), 1, #names + 1), n)
			rebuild()
		end
		function obj:SetSelected(n)
			current = n
			show()
		end
		function obj:AddTooltip() return self end
		function obj:SetDisabled() end
		return obj
	end

	for _, name in ipairs({"CreateToggle", "CreateAction", "CreateSlider", "CreateDropdown"}) do
		local fn = api[name]
		api[name] = function(self, ...)
			local ok, res = pcall(fn, self, ...)
			if ok then return res end
			warn("[tree] " .. name .. " failed: " .. tostring(res))
			return null
		end
	end

	-- load
	task.spawn(function()
		local deadline = tick() + 20
		repeat task.wait() until lotModule or tick() > deadline
		if not lotModule then
			warn("[tree] the Items module did not load in time, selling and teleporting will not work")
		end
		task.wait(1)

		local okAxes, axes = pcall(function() return loadstring([==[local LT2Axes = {}

-- damage the server expects, read from the game's own axe module
function LT2Axes.ToolDamage(tool, treeClass)
    local value = tool and tool:FindFirstChild("ToolName");
    if value then
        local storage = game:GetService("ReplicatedStorage");
        local classes = storage:FindFirstChild("AxeClasses");
        local module = classes and classes:FindFirstChild("AxeClass_" .. tostring(value.Value));
        if not module then
            local purchasables = storage:FindFirstChild("Purchasables");
            local tools = purchasables and purchasables:FindFirstChild("Tools");
            local all = tools and tools:FindFirstChild("AllTools");
            local folder = all and all:FindFirstChild(tostring(value.Value));
            module = folder and folder:FindFirstChild("AxeClass");
        end;
        if module then
            local ok, stats = pcall(function()
                return require(module).new();
            end);
            if ok and type(stats) == "table" then
                local special = stats.SpecialTrees and stats.SpecialTrees[treeClass];
                if special then return special.Damage, true end;
                return stats.Damage, false;
            end;
        end;
    end;
    return nil;
end;

-- tools in the hand and the backpack
function LT2Axes.Tools(player)
    local tools = {};
    local char = player.Character;
    local held = char and char:FindFirstChildOfClass("Tool");
    if held then table.insert(tools, held) end;
    for _, tool in ipairs(player.Backpack:GetChildren()) do
        if tool:IsA("Tool") then table.insert(tools, tool) end;
    end;
    return tools;
end;

-- best axe for a tree, an axe with a special entry for it wins right away
function LT2Axes.Best(player, treeClass)
    local bestTool;
    local bestDamage;
    for _, tool in ipairs(LT2Axes.Tools(player)) do
        local damage, special = LT2Axes.ToolDamage(tool, treeClass or "Generic");
        if damage then
            if special then return tool, damage end;
            if not bestDamage or damage > bestDamage then
                bestTool = tool;
                bestDamage = damage;
            end;
        end;
    end;
    if treeClass == "LoneCave" then return nil end;
    return bestTool, bestDamage;
end;

return LT2Axes
]==])() end)
		if not (okAxes and axes) then
			warn("[tree] axe data failed: " .. tostring(axes))
			return
		end
		state.treeAxes = axes
		_G.LT2Axes = axes

		local okTree, mod = pcall(function() return loadstring([==[local TreeModule = {}

local Settings = {
    SyncDelay = 0.1,
    ReadyDelay = 0.1,

    FiresPerSection = 100,
    FireDelay = 0.01,
    SweepDelay = 0.1,

    LogDropDistance = 6,

    SellPosition = Vector3.new(315, 0, 88),

    RespawnResumeDelay = 1,
}

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local isChopping = false
local preChopCFrame = nil
local preChopCameraCFrame = nil
local preChopLogModels = {}
local notify = function() end

local function SilenceRegionAlternates()
    local function killAlternate(parent)
        for _, child in ipairs(parent:GetChildren()) do
            if child.Name == "Alternate" and child:IsA("Sound") then
                child.Volume = 0
                pcall(function() child:Stop() end)
            end
        end
        parent.ChildAdded:Connect(function(child)
            if child.Name == "Alternate" and child:IsA("Sound") then
                child.Volume = 0
                pcall(function() child:Stop() end)
            end
        end)
    end

    local function scanClientSounds()
        local pg = player:WaitForChild("PlayerGui", 10)
        local sounds = pg and pg:FindFirstChild("ClientSounds")
        if not sounds then return end

        local function processRegion(folder)
            killAlternate(folder)
        end

        local function scanAll()
            for _, child in ipairs(sounds:GetChildren()) do
                if child.Name == "Region_Main" or child.Name == "Region_Mountain" then
                    processRegion(child)
                end
            end
        end

        scanAll()

        sounds.ChildAdded:Connect(function(child)
            if child.Name == "Region_Main" or child.Name == "Region_Mountain" then
                processRegion(child)
            end
        end)
    end

    task.spawn(scanClientSounds)
end

SilenceRegionAlternates()

local function ReadAxeName(tool)
    if not tool then return nil end
    local tipChild = tool:FindFirstChild("ToolTip")
    return (tipChild and tipChild:IsA("StringValue")) and tipChild.Value or tool.ToolTip
end

local function GetBackpackAxe(treeClass)
    local tool = _G.LT2Axes.Best(player, treeClass);
    if not tool then return nil, nil end
    return tool, ReadAxeName(tool);
end

-- equip the chosen axe when chopping starts, put it away the moment chopping is done
local AutoEquip = { tool = nil }

local function EquipAxe(tool)
    local char = player.Character
    if not (tool and tool.Parent and char) or tool.Parent == char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and tool.Parent == player.Backpack then
        pcall(function()
            hum:EquipTool(tool)
        end)
        AutoEquip.tool = tool -- we equipped it, so we put it away when done
    end
end

local function UnequipAxe()
    local t = AutoEquip.tool
    AutoEquip.tool = nil
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if t and hum and t.Parent == char then
        pcall(function()
            hum:UnequipTools()
        end)
    end
end

local function FindPriorityTree(treeClass)
    local bestModel = nil
    local maxSections = -1
    for _, folder in ipairs(Workspace:GetChildren()) do
        if folder.Name:lower():match("treeregion") then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model")
                and model:FindFirstChild("TreeClass")
                and model.TreeClass.Value == treeClass then
                    local count = 0
                    for _, part in ipairs(model:GetChildren()) do
                        if part.Name == "WoodSection" then count += 1 end
                    end
                    if treeClass == "Generic" and count < 12 then continue end
                    if count > maxSections then
                        maxSections = count
                        bestModel = model
                    end
                end
            end
        end
    end
    return bestModel
end

local function GetSectionsBottomFirst(treeModel)
    local sections = {}
    for _, part in ipairs(treeModel:GetChildren()) do
        if part.Name == "WoodSection" then
            table.insert(sections, part)
        end
    end
    table.sort(sections, function(a, b)
        return a.Position.Y < b.Position.Y
    end)
    return sections
end

local function SnapshotLogModels()
    preChopLogModels = {}
    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then return end
    for _, model in ipairs(logModels:GetChildren()) do
        preChopLogModels[model] = true
    end
end

local function IsOwnedByLocalPlayer(model)
    local ownerObj = model:FindFirstChild("Owner")
    if ownerObj then
        if ownerObj:IsA("ObjectValue") and ownerObj.Value == player then return true end
        if ownerObj:IsA("StringValue") and ownerObj.Value == player.Name then return true end
    end
    local ownerStr = model:FindFirstChild("OwnerString")
    if ownerStr and ownerStr:IsA("StringValue") and ownerStr.Value == player.Name then
        return true
    end
    return false
end

local function CountWoodSections(model)
    local count = 0
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Name == "WoodSection" then
            count += 1
        end
    end
    return count
end

local function CountTreeSections(model)
    local count = 0
    for _, part in ipairs(model:GetChildren()) do
        if part.Name == "WoodSection" then count += 1 end
    end
    return count
end

local function ScanForTreeTypes()
    local found, seen = {}, {}
    for _, folder in ipairs(Workspace:GetChildren()) do
        if folder.Name:lower():match("treeregion") then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") then
                    local tc = model:FindFirstChild("TreeClass")
                    if tc and tc:IsA("StringValue") and not seen[tc.Value] then
                        if CountTreeSections(model) > 1 then
                            seen[tc.Value] = true
                            table.insert(found, tc.Value)
                        end
                    end
                end
            end
        end
    end
    return #found > 0 and found or {"None Found"}
end

local function CollectNewStumps(treeClass)
    local results = {}
    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then return results end
    for _, model in ipairs(logModels:GetChildren()) do
        if preChopLogModels[model] then continue end
        if model:IsA("Model") then
            local tc = model:FindFirstChild("TreeClass")
            if tc and tc.Value == treeClass then
                local iw = model:FindFirstChild("InnerWood")
                if iw and iw:IsA("BasePart") then
                    table.insert(results, iw)
                end
            end
        end
    end
    if #results == 0 then
        warn("[TreeModule] No InnerWood found after chop for TreeClass:", treeClass)
    end
    return results
end

local function CollectAllOwnedStumps()
    local results = {}
    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then return results end
    for _, model in ipairs(logModels:GetChildren()) do
        if not model:IsA("Model") then continue end
        if not IsOwnedByLocalPlayer(model) then continue end
        local iw = model:FindFirstChild("InnerWood")
        if iw and iw:IsA("BasePart") then
            table.insert(results, iw)
        end
    end
    if #results == 0 then
        warn("[TreeModule] No owned InnerWood found.")
    end
    return results
end

local function CollectSingleSectionStumps()
    local results = {}
    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then return results end
    for _, model in ipairs(logModels:GetChildren()) do
        if not model:IsA("Model") then continue end
        if not IsOwnedByLocalPlayer(model) then continue end
        if CountWoodSections(model) ~= 1 then continue end
        local iw = model:FindFirstChild("InnerWood")
        if iw and iw:IsA("BasePart") then
            table.insert(results, iw)
        end
    end
    if #results == 0 then
        warn("[TreeModule] No single-section logs ready to sell. Chop logs into sections first.")
    end
    return results
end

local function SellLogModelSectionBySection(model, LOT, sellPos, sectionIndex)
    sectionIndex = sectionIndex or 0

    local sections = {}
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") and part.Name == "WoodSection" then
            table.insert(sections, part)
        end
    end
    table.sort(sections, function(a, b) return a.Position.Y < b.Position.Y end)

    if #sections == 0 then
        warn("[TreeModule] No WoodSections found in model:", model.Name)
        return sectionIndex
    end

    for _, section in ipairs(sections) do
        if not section or not section.Parent then continue end

        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("Weld") or desc:IsA("WeldConstraint") or desc:IsA("ManualWeld") then
                if desc.Part0 == section or desc.Part1 == section then
                    pcall(function() desc:Destroy() end)
                end
            end
        end

        task.wait(0.1)

        sectionIndex += 1
        local cf = CFrame.new(sellPos.X + ((sectionIndex - 1) * 3), sellPos.Y, sellPos.Z)
        if LOT.IsBusy() then repeat task.wait(0.05) until not LOT.IsBusy() end
        LOT.TeleportObjectTo(section, cf)
        repeat task.wait(0.05) until not LOT.IsBusy()
    end

    return sectionIndex
end

local function SellAllOwnedTreesSectionBySection(LOT, sellPos, onComplete)
    task.spawn(function()
        local logModels = Workspace:FindFirstChild("LogModels")
        if not logModels then
            if onComplete then onComplete() end
            return
        end

        local ownedModels = {}
        for _, model in ipairs(logModels:GetChildren()) do
            if model:IsA("Model") and IsOwnedByLocalPlayer(model) then
                table.insert(ownedModels, model)
            end
        end

        if #ownedModels == 0 then
            warn("[TreeModule] No owned log models found.")
            if onComplete then onComplete() end
            return
        end

        print(("[TreeModule] Selling %d log model(s) section by section."):format(#ownedModels))

        local globalIndex = 0
        for _, model in ipairs(ownedModels) do
            if not model or not model.Parent then continue end
            globalIndex = SellLogModelSectionBySection(model, LOT, sellPos, globalIndex)
        end

        if onComplete then onComplete() end
    end)
end

local function CleanupState()
    isChopping = false

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if hrp and preChopCFrame then
        hrp.CFrame = preChopCFrame
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    end
    UnequipAxe() -- right as we are back at the original position

    player.CameraMode = Enum.CameraMode.Classic

    if preChopCameraCFrame then
        camera.CFrame = preChopCameraCFrame
    end
end

local function WaitForLogsToSettle(treeClass)
    local velocityThreshold = 0.5
    local stableDuration = 0.3
    local timeoutSecs = 10
    local pollRate = 0.05

    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then task.wait(1.5) return end

    local innerWoods = {}
    for _, model in ipairs(logModels:GetChildren()) do
        if preChopLogModels[model] then continue end
        if model:IsA("Model") then
            local tc = model:FindFirstChild("TreeClass")
            if tc and tc.Value == treeClass then
                local iw = model:FindFirstChild("InnerWood")
                if iw and iw:IsA("BasePart") then
                    table.insert(innerWoods, iw)
                end
            end
        end
    end

    if #innerWoods == 0 then task.wait(1.5) return end

    local deadline = tick() + timeoutSecs
    local stableFrom = nil

    while tick() < deadline do
        local allStill = true
        for _, iw in ipairs(innerWoods) do
            if not iw or not iw.Parent then continue end
            if iw.AssemblyLinearVelocity.Magnitude > velocityThreshold then
                allStill = false
                break
            end
        end
        if allStill then
            if not stableFrom then
                stableFrom = tick()
            elseif tick() - stableFrom >= stableDuration then
                return
            end
        else
            stableFrom = nil
        end
        task.wait(pollRate)
    end
    warn("[TreeModule] WaitForLogsToSettle timed out - proceeding anyway.")
end

local function RunLOTBatch(LOT, stumps, goalCFBuilder, onComplete)
    if not LOT then if onComplete then onComplete() end return end
    if #stumps == 0 then
        warn("[TreeModule] RunLOTBatch: nothing to teleport.")
        if onComplete then onComplete() end
        return
    end

    task.spawn(function()
        for i, stump in ipairs(stumps) do
            if LOT.IsBusy() then
                repeat task.wait(0.1) until not LOT.IsBusy()
            end
            local goalCF = goalCFBuilder(i, stump)
            LOT.TeleportObjectTo(stump, goalCF, true)
            task.spawn(function()
                repeat task.wait(0.1) until not LOT.IsBusy()
            end)
        end
        if onComplete then onComplete() end
    end)
end

local plankSellCf = CFrame.new(315, 0, 88) * CFrame.Angles(math.rad(90), 0, 0)
local plankLockTime = 1
local sellPlanksOn = false
local hoverOutline = nil
local hoverPlank = nil
local plankConn = nil
local clickConn = nil
local isSelling = false

local function FindOwnedPlank(part)
    if not part then return nil end
    local current = part
    while current and current ~= Workspace do
        if current.Name == "Plank" and current:IsA("Model") then
            local playerModels = Workspace:FindFirstChild("PlayerModels")
            if not playerModels then return nil end
            if current.Parent ~= playerModels then return nil end
            local owner = current:FindFirstChild("Owner")
            if not owner then return nil end
            local ownerStr = owner:FindFirstChild("OwnerString")
            if not ownerStr or not ownerStr:IsA("StringValue") then return nil end
            if ownerStr.Value ~= player.Name then return nil end
            return current
        end
        current = current.Parent
    end
    return nil
end

local function ClearHoverOutline()
    if hoverOutline then hoverOutline:Destroy(); hoverOutline = nil end
    hoverPlank = nil
end

-- boxes come from Azure's selection, so they use its colors, outline and fill
local lotRef = nil

local function NewStyledBox()
    if lotRef and lotRef.NewHoverBox then
        local ok, box = pcall(lotRef.NewHoverBox)
        if ok and box then return box end
    end
    local box = Instance.new("SelectionBox")
    box.Color3 = Color3.fromRGB(111, 142, 207)
    box.SurfaceColor3 = Color3.fromRGB(33, 84, 185)
    box.LineThickness = 0.05
    box.SurfaceTransparency = 0.88
    box.Parent = Workspace
    return box
end

local function ApplyHoverOutline(model)
    if hoverPlank == model then return end
    ClearHoverOutline()
    hoverPlank = model
    hoverOutline = NewStyledBox()
    hoverOutline.Adornee = model
end

local function StopSellPlanks()
    sellPlanksOn = false
    isSelling = false
    ClearHoverOutline()
    if plankConn then plankConn:Disconnect(); plankConn = nil end
    if clickConn then clickConn:Disconnect(); clickConn = nil end
end

local function StartSellPlanks(LOT)
    if not LOT then warn("[TreeModule] LOT not available for Sell Planks.") return end

    lotRef = LOT
    sellPlanksOn = true
    isSelling = false
    local mouse = player:GetMouse()

    plankConn = RunService.RenderStepped:Connect(function()
        if not sellPlanksOn then return end
        if isSelling then ClearHoverOutline() return end
        local plank = FindOwnedPlank(mouse.Target)
        if plank then ApplyHoverOutline(plank) else ClearHoverOutline() end
    end)

    clickConn = mouse.Button1Down:Connect(function()
        if not sellPlanksOn or isSelling then return end
        if not hoverPlank or not hoverPlank.Parent then return end

        local plank = hoverPlank
        ClearHoverOutline()
        isSelling = true

        task.spawn(function()
            if LOT.IsBusy() then repeat task.wait(0.05) until not LOT.IsBusy() end

            local target = plank.PrimaryPart
            if not target then
                for _, v in ipairs(plank:GetDescendants()) do
                    if v:IsA("BasePart") then target = v; break end
                end
            end

            if not target then
                warn("[TreeModule] Plank has no BasePart to teleport.")
                isSelling = false
                return
            end

            if LOT.Select then pcall(LOT.Select, target) end
            LOT.TeleportObjectTo(target, plankSellCf)
            repeat task.wait(0.05) until not LOT.IsBusy()

            local lockDeadline = tick() + plankLockTime
            while tick() < lockDeadline and target and target.Parent do
                target.CFrame = plankSellCf
                target.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                target.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                RunService.Heartbeat:Wait()
            end

            if LOT.Deselect then pcall(LOT.Deselect, target) end
            isSelling = false
        end)
    end)
end

local RemoteProxy = ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("RemoteProxy")
local NPCDialogRemote = ReplicatedStorage:WaitForChild("NPCDialog"):WaitForChild("PlayerChatted")
local NPCPromptChat = ReplicatedStorage:WaitForChild("NPCDialog"):WaitForChild("PromptChat")

local function CutHeightFrac(sizeY)
    return math.clamp(0.1 + (8 - sizeY) / 60, 0.1, 0.2)
end

local function FireCutSection(section, tool, axeName, treeClass, stopFn)
    if not section or not section.Parent then return end

    local idObj = section:FindFirstChild("ID")
    if not idObj then return end

    local cutEvent = section:FindFirstChild("CutEvent")
                  or section.Parent:FindFirstChild("CutEvent")
                  or (section.Parent.Parent and section.Parent.Parent:FindFirstChild("CutEvent"))
    if not cutEvent then return end

    local damage = _G.LT2Axes.ToolDamage(tool, treeClass);
    if not damage then return end
    local height = section.Size.Y * CutHeightFrac(section.Size.Y)

    local args = {
        sectionId = idObj.Value,
        faceVector = Vector3.new(0, 0, -1),
        height = height,
        hitPoints = damage,
        cooldown = 0,
        cuttingClass = "Axe",
        tool = tool,
    }

    EquipAxe(tool)
    for _ = 1, Settings.FiresPerSection do
        if not section.Parent then break end
        if stopFn and stopFn() then break end
        RemoteProxy:FireServer(cutEvent, args)
        task.wait(Settings.FireDelay)
    end
end

local function FireCutAtHeight(section, tool, axeName, treeClass, height)
    if not section or not section.Parent then return end
    local idObj = section:FindFirstChild("ID")
    if not idObj then return end

    local cutEvent = section:FindFirstChild("CutEvent")
                  or section.Parent:FindFirstChild("CutEvent")
                  or (section.Parent.Parent and section.Parent.Parent:FindFirstChild("CutEvent"))

    if not cutEvent then
        warn("[TreeModule] CutEvent not found for section:", section:GetFullName())
        for _, c in ipairs(section.Parent:GetChildren()) do
            print("  parent child:", c.Name, c.ClassName)
        end
        return
    end

    local damage = _G.LT2Axes.ToolDamage(tool, treeClass);
    if not damage then return end
    local args = {
        sectionId = idObj.Value,
        faceVector = Vector3.new(0, 0, -1),
        height = height,
        hitPoints = damage,
        cooldown = 0,
        cuttingClass = "Axe",
        tool = tool,
    }

    EquipAxe(tool)
    for _ = 1, Settings.FiresPerSection do
        if not section.Parent then break end
        RemoteProxy:FireServer(cutEvent, args)
        task.wait(Settings.FireDelay)
    end
end

local sectionChopRunning = false
local sectionChopAbort = false

local function ChopLogsIntoSections(onComplete)
    local userDone = onComplete
    sectionChopRunning = true
    sectionChopAbort = false
    onComplete = function()
        sectionChopRunning = false
        sectionChopAbort = false
        UnequipAxe()
        if userDone then userDone() end
    end
    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then
        warn("[TreeModule] No LogModels folder.")
        if onComplete then onComplete() end
        return
    end

    local ownedModels = {}
    for _, model in ipairs(logModels:GetChildren()) do
        if model:IsA("Model") and IsOwnedByLocalPlayer(model) then
            table.insert(ownedModels, model)
        end
    end

    if #ownedModels == 0 then
        warn("[TreeModule] No owned log models to chop.")
        if onComplete then onComplete() end
        return
    end

    local function SnapshotModels()
        local snap = {}
        for _, m in ipairs(logModels:GetChildren()) do snap[m] = true end
        return snap
    end

    local function SectionCount(model)
        local count = 0
        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("BasePart") and desc.Name == "WoodSection" then
                count += 1
            end
        end
        return count
    end

    local function BuildConnectionMap(model)
        local map = {}
        for _, desc in ipairs(model:GetDescendants()) do
            if (desc:IsA("Weld") or desc:IsA("ManualWeld")) and desc.Name == "Tree Weld" then
                local p0, p1 = desc.Part0, desc.Part1
                if p0 and p1 and p0.Name == "WoodSection" and p1.Name == "WoodSection" then
                    map[p0] = (map[p0] or 0) + 1
                    map[p1] = (map[p1] or 0) + 1
                end
            end
        end
        return map
    end

    local function FindStump(model)
        local iw = model:FindFirstChild("InnerWood", true)
        if not iw then return nil end
        for _, desc in ipairs(model:GetDescendants()) do
            if (desc:IsA("Weld") or desc:IsA("ManualWeld")) then
                local p0, p1 = desc.Part0, desc.Part1
                if p0 == iw and p1 and p1.Name == "WoodSection" then return p1 end
                if p1 == iw and p0 and p0.Name == "WoodSection" then return p0 end
            end
        end
        return nil
    end

    local function FindTipWeld(model, tip)
        for _, desc in ipairs(model:GetDescendants()) do
            if (desc:IsA("Weld") or desc:IsA("ManualWeld")) and desc.Name == "Tree Weld" then
                local p0, p1 = desc.Part0, desc.Part1
                if p0 == tip and p1 and p1.Name == "WoodSection" then return desc, p1 end
                if p1 == tip and p0 and p0.Name == "WoodSection" then return desc, p0 end
            end
        end
        return nil
    end

    task.spawn(function()
        local queue = {}
        for _, m in ipairs(ownedModels) do
            table.insert(queue, m)
        end

        while #queue > 0 and not sectionChopAbort do
            local model = table.remove(queue, 1)
            if not model or not model.Parent then continue end

            local tc = model:FindFirstChild("TreeClass")
            local treeClass = tc and tc.Value or "Generic"
            local tool, axeName = GetBackpackAxe(treeClass)
            local stump = FindStump(model)

            if not tool then
                warn("[TreeModule] No axe found for model:", model.Name, "- skipping.")
                continue
            end

            while model and model.Parent and SectionCount(model) > 1 and not sectionChopAbort do
                local connMap = BuildConnectionMap(model)

                local tip = nil
                for section, count in pairs(connMap) do
                    if count == 1 and section ~= stump and section.Parent then
                        tip = section
                        break
                    end
                end

                if not tip then break end

                local weld, parent = FindTipWeld(model, tip)
                if not weld or not parent then break end

                local cutSection = parent:FindFirstChild("ID") and parent or tip
                local jointWorldPos = (weld.Part0.CFrame * weld.C0).Position
                local localY = (cutSection.CFrame:Inverse() * CFrame.new(jointWorldPos)).Position.Y
                local height = math.clamp(localY + cutSection.Size.Y / 2, 0.05, cutSection.Size.Y - 0.05)

                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.CFrame = CFrame.new(jointWorldPos + cutSection.CFrame.RightVector * 4)
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    task.wait(0.1)
                end

                local before = SnapshotModels()

                FireCutAtHeight(cutSection, tool, axeName, treeClass, height)

                task.wait(0.1)

                for _, m in ipairs(logModels:GetChildren()) do
                    if not before[m] and m:IsA("Model") and IsOwnedByLocalPlayer(m) then
                        if SectionCount(m) > 1 then
                            table.insert(queue, m)
                        end
                    end
                end
            end
        end

        print(sectionChopAbort and "[TreeModule] Chopping aborted." or "[TreeModule] Done chopping logs into sections.")
        if onComplete then onComplete() end
    end)
end

local bridgeNPCID = nil
local bridgeLastPaid = 0
local bridgePaidWindow = 120

local function BridgeSafeInvoke(npcArg, action)
    local co = coroutine.running()
    local done = false
    local thread = task.spawn(function()
        pcall(function() NPCDialogRemote:InvokeServer(npcArg, action) end)
        if not done then done = true; task.spawn(co) end
    end)
    task.delay(7, function()
        if not done then done = true; pcall(task.cancel, thread); task.spawn(co) end
    end)
    coroutine.yield()
end

local function PayBridgeToll()
    local seranok = Workspace:FindFirstChild("Bridge")
        and Workspace.Bridge:FindFirstChild("TollBooth0")
        and Workspace.Bridge.TollBooth0:FindFirstChild("Seranok")

    if not seranok then
        warn("[TreeModule] Seranok not found - cannot lower bridge.")
        return
    end

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local npcRoot = seranok:FindFirstChild("HumanoidRootPart")
    hrp.CFrame = npcRoot
        and CFrame.new(npcRoot.Position + Vector3.new(3, 0, 0))
        or seranok:GetPivot() * CFrame.new(3, 0, 0)
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    task.wait(0.1)

    if not seranok:FindFirstChild("Dialog") then
        Instance.new("Dialog", seranok)
    end

    if not bridgeNPCID then
        local lastData = nil
        local conn = NPCPromptChat.OnClientEvent:Connect(function(_, data)
            if data then lastData = data end
        end)
        pcall(function() NPCPromptChat:FireServer(true, seranok, seranok.Dialog) end)
        local t = tick()
        repeat task.wait(0.05) until lastData or tick() - t > 5
        conn:Disconnect()
        pcall(function() NPCPromptChat:FireServer(false, seranok, seranok.Dialog) end)
        task.wait(0.1)

        if lastData then
            bridgeNPCID = lastData.ID
        else
            warn("[TreeModule] Failed to get Seranok NPC ID.")
            return
        end
    end

    local npcArg = {
        ID = bridgeNPCID,
        Character = seranok,
        Name = "Seranok",
        Dialog = seranok.Dialog,
    }

    BridgeSafeInvoke(npcArg, "Initiate")
    task.wait(0.05)
    BridgeSafeInvoke(npcArg, "ConfirmPurchase")
    task.wait(0.05)
    BridgeSafeInvoke(npcArg, "EndChat")

    print("[TreeModule] Bridge toll paid - waiting for bridge to lower.")
    task.wait(1.5)
end

local function TreeHasFallen(treeClass)
    local logModels = Workspace:FindFirstChild("LogModels")
    if not logModels then return false end
    for _, model in ipairs(logModels:GetChildren()) do
        if preChopLogModels[model] then continue end
        if not model:IsA("Model") then continue end
        local tc = model:FindFirstChild("TreeClass")
        if tc and tc.Value == treeClass then return true end
    end
    return false
end

local function WaitForRespawn()

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum or hum.Health <= 0 then
        player.CharacterAdded:Wait()
    end

    local deadline = tick() + 30
    repeat
        task.wait(0.1)
        char = player.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
    until (char and hum and hum.Health > 0 and char:FindFirstChild("HumanoidRootPart"))
       or tick() > deadline

    task.wait(Settings.RespawnResumeDelay)
end

local function StartChopping(treeClass, LOT, onComplete)
    if isChopping then return end

    SnapshotLogModels()

    local treeModel = FindPriorityTree(treeClass)
    if not treeModel then
        notify("Error", "No Tree Found")
        if onComplete then onComplete() end
        return
    end

    local sections = GetSectionsBottomFirst(treeModel)
    if #sections == 0 then
        notify("Error", "Tree Has No Wood")
        if onComplete then onComplete() end
        return
    end

    local tool, axeName = GetBackpackAxe(treeClass)
    if not tool then
        notify("Error", "You Need An Axe!")
        if onComplete then onComplete() end
        return
    end

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        if onComplete then onComplete() end
        return
    end

    preChopCFrame = hrp.CFrame
    preChopCameraCFrame = camera.CFrame
    isChopping = true

    if treeClass == "LoneCave" then
        PayBridgeToll()
        char = player.Character
        hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            isChopping = false
            if onComplete then onComplete() end
            return
        end
    end

    EquipAxe(tool)

    local targetPart = sections[1]
    for _, s in ipairs(sections) do
        local idObj = s:FindFirstChild("ID")
        if idObj and idObj.Value == 1 then
            targetPart = s
            break
        end
    end
    hrp.CFrame = targetPart.CFrame
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)

    local lockConn = nil

    local function StartLockConn()
        if lockConn then lockConn:Disconnect() end
        lockConn = RunService.Heartbeat:Connect(function()
            local c = player.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r and targetPart and targetPart.Parent then
                r.CFrame = targetPart.CFrame
                r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
        end)
    end

    local function StopLockConn()
        if lockConn then lockConn:Disconnect(); lockConn = nil end
    end

    local playerDied = false
    local diedConn = nil

    local function HookDiedEvent()
        if diedConn then diedConn:Disconnect(); diedConn = nil end
        local c = player.Character
        local hum2 = c and c:FindFirstChildOfClass("Humanoid")
        if not hum2 then return end
        diedConn = hum2.Died:Connect(function()
            playerDied = true
            StopLockConn()
        end)
    end

    HookDiedEvent()
    StartLockConn()
    task.wait(Settings.SyncDelay)

    task.spawn(function()
        local baseSection = nil

        local function RefreshBaseSection()
            baseSection = nil
            local fresh = GetSectionsBottomFirst(treeModel)
            if #fresh == 0 then return end
            baseSection = fresh[1]
            for _, s in ipairs(fresh) do
                local idObj = s:FindFirstChild("ID")
                if idObj and idObj.Value == 1 then
                    baseSection = s
                    break
                end
            end
        end

        RefreshBaseSection()

        while not TreeHasFallen(treeClass) and isChopping do
            if playerDied then
                StopLockConn()
                WaitForRespawn()
                if not isChopping then break end
                if TreeHasFallen(treeClass) then break end

                tool, axeName = GetBackpackAxe(treeClass)
                if not tool then
                    notify("Error", "No Axe After Respawn")
                    isChopping = false
                    break
                end

                local newChar = player.Character
                local newHRP = newChar and newChar:FindFirstChild("HumanoidRootPart")
                if newHRP and targetPart and targetPart.Parent then
                    newHRP.CFrame = targetPart.CFrame
                    newHRP.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end

                playerDied = false
                HookDiedEvent()
                StartLockConn()
                task.wait(Settings.SyncDelay)

                RefreshBaseSection()
            end

            if not baseSection or not baseSection.Parent then
                RefreshBaseSection()
                if not baseSection then break end
            end

            FireCutSection(baseSection, tool, axeName, treeClass, function()
                return TreeHasFallen(treeClass) or playerDied
            end)

            task.wait(Settings.SweepDelay)
        end

        StopLockConn()
        if diedConn then diedConn:Disconnect(); diedConn = nil end

        if not isChopping then
            CleanupState()
            if onComplete then onComplete() end
            return
        end

        task.wait(0.3)
        CleanupState()

        local stumps = CollectNewStumps(treeClass)
        local currentHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

        RunLOTBatch(LOT, stumps, function(i, _)
            return currentHRP
                and (currentHRP.CFrame * CFrame.new((i - 1) * 5, 0, -Settings.LogDropDistance))
                or CFrame.new(0, 0, 0)
        end, onComplete)
    end)
end

local function WatchForRemovedTreeTypes(onClassEmpty)
    local connections = {}

    local function CountTreeClass(className)
        local count = 0
        for _, folder in ipairs(Workspace:GetChildren()) do
            if folder.Name:lower():match("treeregion") then
                for _, model in ipairs(folder:GetChildren()) do
                    if model:IsA("Model") then
                        local tc = model:FindFirstChild("TreeClass")
                        if tc and tc.Value == className and CountTreeSections(model) > 1 then
                            count += 1
                        end
                    end
                end
            end
        end
        return count
    end

    local function WatchFolder(folder)
        local conn = folder.ChildRemoved:Connect(function(model)
            if not model:IsA("Model") then return end
            local tc = model:FindFirstChild("TreeClass")
            if not tc or not tc:IsA("StringValue") then return end
            local className = tc.Value

            task.delay(0.5, function()
                local remaining = CountTreeClass(className)
                onClassEmpty(className, remaining == 0)
            end)
        end)
        table.insert(connections, conn)
    end

    for _, folder in ipairs(Workspace:GetChildren()) do
        if folder.Name:lower():match("treeregion") then
            WatchFolder(folder)
        end
    end

    local workspaceConn = Workspace.ChildAdded:Connect(function(child)
        if child.Name:lower():match("treeregion") then
            WatchFolder(child)
        end
    end)
    table.insert(connections, workspaceConn)

    return function()
        for _, conn in ipairs(connections) do conn:Disconnect() end
    end
end

local function WatchForNewTreeTypes(knownSet, onNewClass)
    local connections = {}

    local function WatchFolder(folder)
        local conn = folder.ChildAdded:Connect(function(model)
            if not model:IsA("Model") then return end

            task.delay(0.5, function()
                if not model or not model.Parent then return end
                local tc = model:FindFirstChild("TreeClass")
                if not tc or not tc:IsA("StringValue") then return end
                if CountTreeSections(model) <= 1 then return end
                local className = tc.Value
                if knownSet[className] then return end
                knownSet[className] = true
                onNewClass(className)
            end)
        end)
        table.insert(connections, conn)
    end

    for _, folder in ipairs(Workspace:GetChildren()) do
        if folder.Name:lower():match("treeregion") then
            WatchFolder(folder)
        end
    end

    local workspaceConn = Workspace.ChildAdded:Connect(function(child)
        if child.Name:lower():match("treeregion") then
            WatchFolder(child)
        end
    end)
    table.insert(connections, workspaceConn)

    return function()
        for _, conn in ipairs(connections) do
            conn:Disconnect()
        end
    end
end

function TreeModule.Init(Tab, LOT)
    notify = function(title, text)
        if Tab.Notify then Tab:Notify(title, text) end
    end
    lotRef = LOT
    Tab:CreateSection("Tree Options")

    local priorityTrees = {
        "Generic", "Cherry", "Birch", "Oak", "Walnut", "Koa", "Pine", "Palm", "Fir",
        "Volcano", "Frost", "GreenSwampy", "GoldSwampy",
        "SnowGlow", "CaveCrawler", "LoneCave", "Spook", "Sinister",
    }

    local treeTypes = ScanForTreeTypes()

    local function ScanAllTreeClasses()
        local found, seen = {}, {}
        for _, folder in ipairs(Workspace:GetChildren()) do
            if folder.Name:lower():match("treeregion") then
                for _, model in ipairs(folder:GetChildren()) do
                    if model:IsA("Model") then
                        local tc = model:FindFirstChild("TreeClass")
                        if tc and tc:IsA("StringValue") and not seen[tc.Value] then
                            seen[tc.Value] = true
                            table.insert(found, tc.Value)
                        end
                    end
                end
            end
        end
        return found
    end

    local allTreeClasses = ScanAllTreeClasses()

    local foundSet = {}
    for _, t in ipairs(treeTypes) do foundSet[t] = true end
    local prioritySet = {}
    for _, t in ipairs(priorityTrees) do prioritySet[t] = true end

    local allClassSet = {}
    for _, t in ipairs(allTreeClasses) do allClassSet[t] = true end

    local orderedOptions = {}
    local disabledInDrop = {}

    for _, t in ipairs(priorityTrees) do
        if foundSet[t] then table.insert(orderedOptions, t) end
    end

    for _, t in ipairs(treeTypes) do
        if not prioritySet[t] then table.insert(orderedOptions, t) end
    end

    for _, t in ipairs(priorityTrees) do
        if not foundSet[t] and allClassSet[t] then
            table.insert(orderedOptions, t)
            disabledInDrop[t] = true
        end
    end

    for _, t in ipairs(priorityTrees) do
        if not allClassSet[t] then
            table.insert(orderedOptions, t)
            disabledInDrop[t] = true
        end
    end

    local selectedTree = "Error"
    for _, t in ipairs(orderedOptions) do
        if not disabledInDrop[t] then selectedTree = t; break end
    end

    local chopQuantity = 1
    local chopButton
    local chopSessionActive = false

    local treeDropdown = Tab:CreateDropdown("Target Tree Type", orderedOptions, selectedTree, function(sel)
        selectedTree = sel
    end)

    for t in pairs(disabledInDrop) do
        treeDropdown:SetOptionDisabled(t, true)
    end

    local knownSet = {}
    for k, v in pairs(foundSet) do knownSet[k] = v end

    WatchForNewTreeTypes(knownSet, function(newClass)
        print(("[TreeModule] New tree type detected: %s - enabling in dropdown."):format(newClass))

        if disabledInDrop[newClass] then
            disabledInDrop[newClass] = nil
            treeDropdown:SetOptionDisabled(newClass, false)
        else

            local insertAt = #orderedOptions + 1
            for i, opt in ipairs(orderedOptions) do
                if disabledInDrop[opt] then
                    insertAt = i
                    break
                end
            end
            table.insert(orderedOptions, insertAt, newClass)
            treeDropdown:AddOption(newClass, insertAt)
        end

        if selectedTree == "Error" then
            selectedTree = newClass
            treeDropdown:SetSelected(newClass)
        end
    end)

    WatchForRemovedTreeTypes(function(className, isEmpty)
        if isEmpty then

            disabledInDrop[className] = true
            treeDropdown:SetOptionDisabled(className, true)
            print(("[TreeModule] No more '%s' trees - disabled in dropdown."):format(className))

            if selectedTree == className then
                selectedTree = "Error"
                for _, t in ipairs(orderedOptions) do
                    if not disabledInDrop[t] then
                        selectedTree = t
                        treeDropdown:SetSelected(t)
                        break
                    end
                end
            end
        else

            if disabledInDrop[className] then
                disabledInDrop[className] = nil
                treeDropdown:SetOptionDisabled(className, false)
                print(("[TreeModule] '%s' trees available again - enabled in dropdown."):format(className))
            end
        end
    end)

    Tab:CreateSlider("Quantity", 1, 25, 1, function(val)
        chopQuantity = val
    end)

    local function GetTree(Tree, Quantity)
        local requirements = {LP = player; Booleans = {done = false; failed = false}};
        if Tree == "None Found" or Tree == "Error" then
            notify("Error", "Select A Tree");
            return;
        end;
        if not FindPriorityTree(Tree) then
            notify("Error", "No Tree Found");
            return;
        end;
        local axe = GetBackpackAxe(Tree);
        if not axe then
            if Tree == "LoneCave" then
                notify("Error", "You Need An End Times Axe");
            else
                notify("Error", "You Need An Axe!");
            end;
            return;
        end;
        chopSessionActive = true;
        if type(chopButton) == "table" and chopButton.SetFullText then
            chopButton:SetFullText("Abort Get Tree");
        end;
        for i = 1, Quantity do
            if not chopSessionActive then break end;
            if not FindPriorityTree(Tree) then
                requirements.Booleans.failed = true;
                notify("Error", "No Tree Found");
                break;
            end;
            requirements.Booleans.done = false;
            StartChopping(Tree, LOT, function()
                requirements.Booleans.done = true;
            end);
            repeat task.wait() until requirements.Booleans.done or not chopSessionActive;
        end;
        local aborted = not chopSessionActive;
        chopSessionActive = false;
        if type(chopButton) == "table" and chopButton.SetFullText then
            chopButton:SetFullText("Get Tree");
        end;
        if aborted then
            notify("Notify", "Get Tree Aborted");
        elseif not requirements.Booleans.failed then
            notify("Notify", "Done");
        end;
    end;

    chopButton = Tab:CreateAction("Get Tree", "", function()
        if chopSessionActive then
            chopSessionActive = false;
            isChopping = false;
            return;
        end;
        GetTree(selectedTree, chopQuantity);
    end)

    Tab:CreateSection("Log Options")

    local chopSectionsButton
    chopSectionsButton = Tab:CreateAction("Chop All Trees", "", function()
        if not LOT then warn("[TreeModule] LOT not available.") return end

        -- pressing it while it chops aborts
        if sectionChopRunning then
            sectionChopAbort = true
            if type(chopSectionsButton) == "table" and chopSectionsButton.SetFullText then
                chopSectionsButton:SetFullText("Aborting...")
            end
            return
        end

        if type(chopSectionsButton) == "table" and chopSectionsButton.SetFullText then
            chopSectionsButton:SetFullText("Abort Chopping")
        end

        ChopLogsIntoSections(function()
            if type(chopSectionsButton) == "table" and chopSectionsButton.SetText then
                chopSectionsButton:SetText("")
            end
        end)
    end)

    local LogRow = Tab:CreateRow()

    local tpAllButton = LogRow:CreateAction("TP All Logs", "", function()
        if not LOT then warn("[TreeModule] LOT not available.") return end
        if LOT.IsBusy() then warn("[TreeModule] LOT busy.") return end

        local stumps = CollectAllOwnedStumps()
        local currentHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if #stumps == 0 then return end

        if type(tpAllButton) == "table" and tpAllButton.SetText then
            tpAllButton:SetText("Working...")
        end

        RunLOTBatch(LOT, stumps, function(_, _)
            return currentHRP
                and (currentHRP.CFrame * CFrame.new(0, 0, -Settings.LogDropDistance))
                or CFrame.new(0, 0, 0)
        end, function()
            if type(tpAllButton) == "table" and tpAllButton.SetText then
                tpAllButton:SetText("")
            end
        end)
    end)

    local sellButton = LogRow:CreateAction("Sell All Logs", "", function()
        if not LOT then warn("[TreeModule] LOT not available.") return end
        if LOT.IsBusy() then warn("[TreeModule] LOT busy.") return end

        local stumps = CollectSingleSectionStumps()
        if #stumps == 0 then return end

        if type(sellButton) == "table" and sellButton.SetText then
            sellButton:SetText("Selling...")
        end

        local sellPos = Settings.SellPosition
        RunLOTBatch(LOT, stumps, function(_, _)
            return CFrame.new(sellPos.X, sellPos.Y, sellPos.Z)
        end, function()
            if type(sellButton) == "table" and sellButton.SetText then
                sellButton:SetText("")
            end
        end)
    end)
    Tab:CreateToggle("Click To Sell", false, function(state)
        if state then StartSellPlanks(LOT) else StopSellPlanks() end
    end)

    local pcEnabled = false
    local pcIsCutting = false
    local pcOutline = nil
    local pcCutPlanes = {}
    local pcTrackedSection = nil
    local pcCurrentTarget = nil
    local pcHoverConn = nil
    local pcClickConn = nil
    local pcVisualConn = nil
    local pcMouse = player:GetMouse()

    local pcFireDelay = 0.03
    local pcCutTimeout = 90
    local pcBlue = Color3.fromRGB(74, 120, 255)
    local pcMaxCutUnits = 100
    local pcDetectRadius = 8
    local RemoteProxyPC = ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("RemoteProxy")

    local function pcReadAxeName(tool)
        if not tool then return nil end
        local tip = tool:FindFirstChild("ToolTip")
        return (tip and tip:IsA("StringValue")) and tip.Value or tool.ToolTip
    end

    local function pcGetPlankTreeClass(plankModel)
        if not plankModel then return nil end
        local tc = plankModel:FindFirstChild("TreeClass")
        if tc and tc:IsA("StringValue") then return tc.Value end
        for _, v in ipairs(plankModel:GetDescendants()) do
            if v.Name == "TreeClass" and v:IsA("StringValue") then return v.Value end
        end
        return nil
    end

    local function pcGetBestAxe(treeClass)
        local tool, damage = _G.LT2Axes.Best(player, treeClass);
        if not tool then return nil, nil, 0 end
        return tool, pcReadAxeName(tool), damage
    end

    local function pcFindOwnedPlank(part)
        if not part then return nil end
        local pm = Workspace:FindFirstChild("PlayerModels")
        if not pm then return nil end
        local cur = part
        while cur and cur.Parent ~= pm do cur = cur.Parent end
        if not cur or not cur:IsA("Model") or cur.Name ~= "Plank" then return nil end
        local owner = cur:FindFirstChild("Owner")
        local ownerStr = owner and owner:FindFirstChild("OwnerString")
        if not ownerStr or ownerStr.Value ~= player.Name then return nil end
        return cur
    end

    local function pcGetPlankSection(model)
        if not model then return nil end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") and d:FindFirstChild("ID") then return d end
        end
        return nil
    end

    local function pcGetCutStep(section)
        return math.max(0.5, 1 / math.min(section.Size.X, section.Size.Z))
    end

    local function pcGetCutHeights(section)
        local sizeY = section.Size.Y
        local step = pcGetCutStep(section)
        local out = {}
        local h = step
        while h < sizeY - 0.01 do table.insert(out, h); h = h + step end
        return out, step
    end

    local function pcIsPlankEligible(section, treeClass)
        if not section then return false end
        local heights = pcGetCutHeights(section)
        if #heights > pcMaxCutUnits then return false end
        if treeClass == "LoneCave" then
            local t = pcGetBestAxe("LoneCave")
            if not t then return false end
        end
        return true
    end

    local function pcStyleColor()
        if lotRef and lotRef.GetSelectionStyle then
            local ok, st = pcall(lotRef.GetSelectionStyle)
            if ok and st and st.Border then return st.Border end
        end
        return pcBlue
    end

    local function pcEnsureOutline()
        if pcOutline and pcOutline.Parent then return end
        pcOutline = NewStyledBox()
    end

    local function pcSetOutlineTarget(model)
        pcEnsureOutline()
        if pcOutline.Adornee ~= model then pcOutline.Adornee = model end
    end

    local function pcClearCutPlanes()
        for _, e in ipairs(pcCutPlanes) do pcall(function() e.part:Destroy() end) end
        pcCutPlanes = {}
        pcTrackedSection = nil
    end

    local function pcRebuildCutPlanes(section)
        pcClearCutPlanes()
        if not section or not section.Parent then return end
        local heights = pcGetCutHeights(section)
        local sx = section.Size.X + 0.08
        local sz = section.Size.Z + 0.08
        local sizeY = section.Size.Y
        for _, h in ipairs(heights) do
            local localCF = CFrame.new(0, -sizeY / 2 + h, 0)
            local p = Instance.new("Part")
            p.Anchored = true; p.CanCollide = false; p.CanTouch = false
            p.CanQuery = false; p.CastShadow = false
            p.Size = Vector3.new(sx, 0.04, sz)
            p.Color = pcStyleColor(); p.Material = Enum.Material.Neon
            p.Transparency = 0.2
            p.CFrame = section.CFrame * localCF
            p.Parent = Workspace
            table.insert(pcCutPlanes, { part = p, localCF = localCF })
        end
        pcTrackedSection = section
    end

    local function pcFindCutEvent(section)
        local cur = section
        while cur and cur ~= Workspace do
            local ce = cur:FindFirstChild("CutEvent")
            if ce then return ce end
            cur = cur.Parent
        end
        return nil
    end

    local function pcFireUntilSplit(section, tool, damage, height)
        local idObj = section:FindFirstChild("ID")
        local cutEvent = pcFindCutEvent(section)
        if not idObj or not cutEvent then return nil end
        local pm = Workspace:FindFirstChild("PlayerModels")
        local snapshot = {}
        if pm then for _, m in ipairs(pm:GetChildren()) do snapshot[m] = true end end
        local args = {
            sectionId = idObj.Value, faceVector = Vector3.new(0,0,-1),
            height = height, hitPoints = damage, cooldown = 0,
            cuttingClass = "Axe", tool = tool,
        }
        EquipAxe(tool)
        local lastPos = section.Position
        local function FindNewSection()
            if not pm then return nil end
            for _, m in ipairs(pm:GetChildren()) do
                if not snapshot[m] and m:IsA("Model") and m.Name == "Plank" then
                    local owner = m:FindFirstChild("Owner")
                    local ownerStr = owner and owner:FindFirstChild("OwnerString")
                    if ownerStr and ownerStr.Value == player.Name then
                        local sec = pcGetPlankSection(m)
                        if sec and (sec.Position - lastPos).Magnitude <= pcDetectRadius then
                            return sec
                        end
                    end
                end
            end
            return nil
        end
        local originalSizeY = section.Size.Y
        local deadline = tick() + pcCutTimeout
        while tick() < deadline and pcEnabled do
            if section.Parent then lastPos = section.Position end
            if not section.Parent then task.wait(0.05); return FindNewSection() end
            RemoteProxyPC:FireServer(cutEvent, args)
            task.wait(pcFireDelay)
            if not section.Parent or section.Size.Y ~= originalSizeY then
                task.wait(0.05); return FindNewSection()
            end
        end
        return nil
    end

    local function pcTeleportAbovePlank(section, cutHeight)
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp or not section or not section.Parent then return end
        local bottomY = -section.Size.Y / 2
        local localCutY = bottomY + (cutHeight or 0)
        local worldPos = (section.CFrame * CFrame.new(0, localCutY + 3, 0)).Position
        if (hrp.Position - worldPos).Magnitude <= pcDetectRadius then return end
        hrp.CFrame = CFrame.new(worldPos)
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end

    local pcStatusBB = nil
    local pcSessionCutCount = 0
    local pcSessionCutTotal = 0.0

    local function pcShowStatus(text)
        -- status billboard removed
        return nil
    end

    local function pcHideStatus()
        if pcStatusBB then pcStatusBB:Destroy(); pcStatusBB = nil end
    end

    local function pcCountCuts(section)
        local heights = pcGetCutHeights(section)
        return #heights, #heights + 1
    end

    local function pcCutPlankIntoUnits(plankModel)
        pcIsCutting = true
        pcCurrentTarget = plankModel
        pcSetOutlineTarget(plankModel)
        local treeClass = pcGetPlankTreeClass(plankModel)
        local tool, axeName, damage = pcGetBestAxe(treeClass)
        if not tool then
            pcSetOutlineTarget(nil); pcClearCutPlanes()
            pcIsCutting = false; pcCurrentTarget = nil; return
        end
        EquipAxe(tool)
        local section = pcGetPlankSection(plankModel)
        if not section then
            pcSetOutlineTarget(nil); pcClearCutPlanes()
            pcIsCutting = false; pcCurrentTarget = nil; return
        end

        local step = pcGetCutStep(section)
        local cutsNeeded, planksTotal = pcCountCuts(section)
        local statusLbl = pcShowStatus(
            string.format("%d planks | ETA --", planksTotal)
        )

        local cutsDone = 0
        local avgCutTime = nil

        local function formatETA(secsLeft)
            local s = math.floor(secsLeft)
            local m = math.floor(s / 60)
            s = s % 60
            return m > 0 and string.format("%dm %ds", m, s) or string.format("%ds", s)
        end

        local function updateStatus()
            if not statusLbl or not statusLbl.Parent then return end
            local planksLeft = math.max(0, planksTotal - cutsDone - 1)
            local cutsLeft = math.max(0, cutsNeeded - cutsDone)
            local etaStr = "--"
            if avgCutTime and cutsLeft > 0 then
                etaStr = formatETA(avgCutTime * cutsLeft)
            elseif cutsLeft == 0 then
                etaStr = "done"
            end
            statusLbl.Text = string.format("%d planks | ETA %s", planksLeft, etaStr)
        end

        pcTeleportAbovePlank(section, step)
        task.wait(0.1)

        local cur = section
        while pcEnabled and cur and cur.Parent do
            if cur.Size.Y <= step + 0.05 then break end
            pcRebuildCutPlanes(cur)
            pcCurrentTarget = cur.Parent
            pcSetOutlineTarget(pcCurrentTarget)
            pcTeleportAbovePlank(cur, step)

            local t0 = tick()
            local newSec = pcFireUntilSplit(cur, tool, damage, step)
            local elapsed = tick() - t0

            cutsDone += 1

            pcSessionCutCount += 1
            pcSessionCutTotal += elapsed
            avgCutTime = pcSessionCutTotal / pcSessionCutCount

            pcClearCutPlanes()
            updateStatus()

            if not newSec then break end
            local nextPiece = cur
            if not (cur.Parent and cur.Size.Y > newSec.Size.Y) then nextPiece = newSec end
            if nextPiece and nextPiece.Parent then
                cur = nextPiece
                pcCurrentTarget = nextPiece.Parent
                pcSetOutlineTarget(pcCurrentTarget)
            end
            task.wait(0.1)
        end

        pcSessionCutCount = 0
        pcSessionCutTotal = 0.0
        pcClearCutPlanes()
        pcHideStatus()
        UnequipAxe()
        pcIsCutting = false
    end

    local function pcStop()
        pcSessionCutCount = 0
        pcSessionCutTotal = 0.0
        pcEnabled = false
        if pcHoverConn then pcHoverConn:Disconnect(); pcHoverConn = nil end
        if pcClickConn then pcClickConn:Disconnect(); pcClickConn = nil end
        if pcVisualConn then pcVisualConn:Disconnect(); pcVisualConn = nil end
        if pcOutline then pcOutline.Adornee = nil end
        pcClearCutPlanes()
        pcCurrentTarget = nil
        pcHideStatus()
    end

    Tab:CreateToggle("1x1 Cutter", false, function(state)
        if state then
            pcEnabled = true
            pcIsCutting = false

            pcVisualConn = RunService.Heartbeat:Connect(function()
                if not pcTrackedSection or not pcTrackedSection.Parent then return end
                local cf = pcTrackedSection.CFrame
                for _, e in ipairs(pcCutPlanes) do
                    if e.part.Parent then e.part.CFrame = cf * e.localCF end
                end
            end)

            local lastSection = nil
            pcHoverConn = RunService.RenderStepped:Connect(function()
                if not pcEnabled or pcIsCutting then return end
                local target = pcMouse.Target
                local plank = pcFindOwnedPlank(target)
                if plank then
                    local sec = pcGetPlankSection(plank)
                    local tc = pcGetPlankTreeClass(plank)
                    if sec and pcIsPlankEligible(sec, tc) then
                        if pcCurrentTarget ~= plank then
                            pcCurrentTarget = plank
                            pcSetOutlineTarget(plank)
                        end
                        if sec ~= lastSection then
                            lastSection = sec
                            pcRebuildCutPlanes(sec)
                        end
                    else
                        if pcCurrentTarget then
                            pcCurrentTarget = nil
                            pcSetOutlineTarget(nil)
                            pcClearCutPlanes()
                            lastSection = nil
                        end
                    end
                else
                    local clearOk = true
                    if pcCurrentTarget and target and target:IsDescendantOf(pcCurrentTarget) then
                        clearOk = false
                    end
                    if clearOk and pcCurrentTarget then
                        pcCurrentTarget = nil
                        pcSetOutlineTarget(nil)
                        pcClearCutPlanes()
                        lastSection = nil
                    end
                end
            end)

            pcClickConn = pcMouse.Button1Down:Connect(function()
                if not pcEnabled or pcIsCutting then return end
                local plank = pcFindOwnedPlank(pcMouse.Target)
                if not plank then return end
                local sec = pcGetPlankSection(plank)
                local tc = pcGetPlankTreeClass(plank)
                if not pcIsPlankEligible(sec, tc) then return end
                task.spawn(function() pcCutPlankIntoUnits(plank) end)
            end)

        else
            pcStop()
        end
    end)

    TreeModule.Unload = function()
        chopSessionActive = false
        isChopping = false
        StopSellPlanks()
        pcStop()
        if pcOutline then pcall(function() pcOutline:Destroy() end) pcOutline = nil end
    end
end

return TreeModule
]==])() end)
		if okTree and mod then
			treeModule = mod
			local ok, err = pcall(mod.Init, api, lotModule)
			if not ok then warn("[tree] init failed: " .. tostring(err)) end
		else
			warn("[tree] load failed: " .. tostring(mod))
		end

		-- mod options
		local okMod, modTree = pcall(function() return loadstring([==[local ModTreeModule = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()
local RemoteProxy = ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("RemoteProxy")

local ClientPlacedBlueprint = ReplicatedStorage
    :WaitForChild("PlaceStructure")
    :WaitForChild("ClientPlacedBlueprint")

local lotModuleRef = nil
local Lib = nil

function ModTreeModule.SetLOT(lot) lotModuleRef = lot end

local debugMode = false

local function DebugLog(level, ...)
    if not debugMode then return end
    if level == "warn" then warn(...) else print(...) end
end

local modTpCf = CFrame.new(-1420, 380, 1400)
local dropZoneCf = CFrame.new(-360, 92, -100)
local disappearTimeout = 60
local chopFires = 100
local chopFireDelay = 0.03
local chopConfirmTimeout = 40

local blueprintName = "Wall2"
local tileEndOffset = CFrame.new(0, 5, -1.8)
local tileOffset4l = CFrame.new(0, 8.5, -1.8)
local matchTolerance = 1

local isModding = false
local isModSawmill = false
local currentSession = nil

local modAliveRef = { false }
local sawmillAliveRef = { false }

local function Notify(title, text)
    if Lib and Lib.Notify then
        Lib:Notify(title, text)
    end
end

local function NotifyDebug(title, text)
    Notify(title, text)
    DebugLog("print", ("[%s] %s"):format(title, text))
end

local function GetBlueprintOffset(sawmill)
    local itemName = sawmill:FindFirstChild("ItemName")
    if itemName and itemName.Value == "Sawmill4L" then return tileOffset4l end
    return tileEndOffset
end

local function GetSawmillParticlesCF(sawmill)
    local particles = sawmill:FindFirstChild("Particles", true)
    if particles and particles:IsA("BasePart") then return particles.CFrame end
    return select(1, sawmill:GetBoundingBox())
end

local function FindExistingBlueprint(targetCF)
    local pm = workspace:FindFirstChild("PlayerModels")
    if not pm then return nil end
    for _, model in ipairs(pm:GetChildren()) do
        local itemName = model:FindFirstChild("ItemName")
        if not itemName or itemName.Value ~= blueprintName then continue end
        local owner = model:FindFirstChild("Owner")
        local ownerString = owner and owner:FindFirstChild("OwnerString")
        local ownerVal = owner and owner.Value
        local isOwner = (ownerString and ownerString.Value == Player.Name)
                     or (ownerVal and ownerVal == Player)
        if not isOwner then continue end
        local cf = (model:FindFirstChild("MainCFrame") and model.MainCFrame.Value)
                or (model.PrimaryPart and model.PrimaryPart.CFrame)
                or model:GetPivot()
        if (cf.Position - targetCF.Position).Magnitude <= matchTolerance then
            return model
        end
    end
    return nil
end

local function PlaceBlueprintAtSawmill(sawmill)
    local particlesCF = GetSawmillParticlesCF(sawmill)
    local offset = GetBlueprintOffset(sawmill)
    local finalCF = particlesCF * offset * CFrame.Angles(math.rad(90), 0, 0)
    local existing = FindExistingBlueprint(finalCF)
    if existing then
        DebugLog("print", "[ModTree] Blueprint already at sawmill - skipping placement.")
        return false
    end
    DebugLog("print", "[ModTree] Placing blueprint at sawmill output...")
    ClientPlacedBlueprint:FireServer(blueprintName, finalCF, Player)
    DebugLog("print", "[ModTree] Blueprint placed.")
    return true
end

local function ReadAxeName(tool)
    if not tool then return nil end
    local tip = tool:FindFirstChild("ToolTip")
    return (tip and tip:IsA("StringValue")) and tip.Value or tool.ToolTip
end

local function GetBestAxe(treeClass)
    local tool, damage = _G.LT2Axes.Best(Player, treeClass);
    if not tool then return nil, nil, 0 end
    return tool, ReadAxeName(tool), damage
end

local function AnalyzeTree(treeModel)
    local entries = {}

    for _, part in ipairs(treeModel:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "Stump" then
            local idVal = part:FindFirstChild("ID")
            if idVal and (idVal:IsA("IntValue") or idVal:IsA("NumberValue")) then
                local childIDs = {}
                local childFolder = part:FindFirstChild("ChildIDs")
                if childFolder then
                    for _, child in ipairs(childFolder:GetChildren()) do
                        if child.Name == "Child" and (child:IsA("IntValue") or child:IsA("NumberValue")) then
                            table.insert(childIDs, child.Value)
                        end
                    end
                end
                table.insert(entries, {
                    part = part,
                    id = idVal.Value,
                    childIDs = childIDs,
                    hasChildren = #childIDs > 0,
                })
            end
        end
    end

    table.sort(entries, function(a, b) return a.id < b.id end)

    local stumpEntry, targetEntry = entries[1], nil
    for i = #entries, 1, -1 do
        if entries[i].hasChildren then targetEntry = entries[i]; break end
    end

    local tipID = nil
    if targetEntry then
        for _, cid in ipairs(targetEntry.childIDs) do
            if not tipID or cid > tipID then tipID = cid end
        end
    end

    return { all = entries, stump = stumpEntry, target = targetEntry, tipID = tipID }
end

local function GetAncestorModel(instance)
    local current = instance
    while current and not current:IsA("Model") do current = current.Parent end
    return current
end

local sawmillNames = {
    Sawmill = true, Sawmill2 = true, Sawmill3 = true,
    Sawmill4 = true, Sawmill4L = true,
}

local function IsValidSawmill(model)
    if not model or not model:IsA("Model") then return false end
    local itemName = model:FindFirstChild("ItemName")
    return itemName and itemName:IsA("StringValue") and sawmillNames[itemName.Value] == true
end

local function IsValidTree(model)
    if not model or not model:IsA("Model") then return false end
    local logModels = workspace:FindFirstChild("LogModels")
    if not logModels or model.Parent ~= logModels then return false end
    for _, desc in ipairs(model:GetDescendants()) do
        if desc:IsA("BasePart") and desc:FindFirstChild("ID") then return true end
    end
    return false
end

local function WaitForSawmillClick(aliveRef)
    local result, done, conn = nil, false, nil
    conn = Mouse.Button1Down:Connect(function()
        local target = Mouse.Target
        if not target then return end
        local playerModels = workspace:FindFirstChild("PlayerModels")
        if not playerModels then return end
        local current = target
        while current and current.Parent ~= playerModels do current = current.Parent end
        if IsValidSawmill(current) then
            result = current; done = true; conn:Disconnect()
        end
    end)
    while not done and aliveRef[1] do task.wait() end
    if conn.Connected then conn:Disconnect() end
    return result
end

local function WaitForTreeQueueThenSawmill(aliveRef)
    local queue = {}
    local queueSet = {}
    local sawmill = nil
    local done = false
    local conn

    conn = Mouse.Button1Down:Connect(function()
        if not aliveRef[1] or done then return end
        local target = Mouse.Target
        if not target then return end

        do
            local playerModels = workspace:FindFirstChild("PlayerModels")
            if playerModels then
                local current = target
                while current and current.Parent ~= playerModels do
                    current = current.Parent
                end
                if IsValidSawmill(current) then
                    sawmill = current
                    done = true
                    conn:Disconnect()
                    return
                end
            end
        end

        local model = GetAncestorModel(target)
        if not IsValidTree(model) then return end
        if queueSet[model] then
            Notify("Mod Tree", ("Already queued - %d tree(s) selected. Click your sawmill when ready."):format(#queue))
            return
        end
        queueSet[model] = true
        table.insert(queue, model)
        DebugLog("print", ("[ModTree] Tree queued: %s (total=%d)"):format(model.Name, #queue))
        Notify("Mod Tree", ("%d tree(s) queued - click your sawmill when ready."):format(#queue))
    end)

    while not done and aliveRef[1] do task.wait() end
    if conn.Connected then conn:Disconnect() end

    return queue, sawmill
end

-- equip the chosen axe when chopping starts, put it away the moment chopping is done
local AutoEquip = { tool = nil }

local function EquipAxe(tool)
    local char = Player.Character
    if not (tool and tool.Parent and char) or tool.Parent == char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and tool.Parent == Player.Backpack then
        pcall(function()
            hum:EquipTool(tool)
        end)
        AutoEquip.tool = tool -- we equipped it, so we put it away when done
    end
end

local function UnequipAxe()
    local t = AutoEquip.tool
    AutoEquip.tool = nil
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if t and hum and t.Parent == char then
        pcall(function()
            hum:UnequipTools()
        end)
    end
end

local function FireCutSection(section, tool, axeName, treeClass, stopFn)
    if not section or not section.Parent then return false end

    local idObj = section:FindFirstChild("ID")
    if not idObj then
        DebugLog("warn", "[ModTree] FireCutSection: no ID on", section:GetFullName()); return false
    end

    local cutEvent, current = nil, section
    while current and current ~= workspace do
        cutEvent = current:FindFirstChild("CutEvent")
        if cutEvent then break end
        current = current.Parent
    end
    if not cutEvent then
        DebugLog("warn", "[ModTree] FireCutSection: CutEvent not found for", section:GetFullName()); return false
    end

    local char = Player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = CFrame.lookAt(section.Position + section.CFrame.RightVector * 4, section.Position)
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        task.wait(0.1)
    end

    local sizeY = section.Size.Y
    local height = sizeY * math.clamp(0.1 + (8 - sizeY) / 60, 0.1, 0.2)
    local damage = _G.LT2Axes.ToolDamage(tool, treeClass);
    if not damage then return false end

    local args = {
        sectionId = idObj.Value,
        faceVector = Vector3.new(0, 0, -1),
        height = height,
        hitPoints = damage,
        cooldown = 0,
        cuttingClass = "Axe",
        tool = tool,
    }

    EquipAxe(tool)
    for _ = 1, chopFires do
        if not section.Parent then break end
        if stopFn and stopFn() then break end
        RemoteProxy:FireServer(cutEvent, args)
        task.wait(chopFireDelay)
    end

    return true
end

local function GetAllLavaTouchParts()
    local parts = {}
    local volcano = workspace:FindFirstChild("Region_Volcano")
    if not volcano then
        DebugLog("warn", "[ModTree] Region_Volcano not found.")
        return parts
    end
    for _, child in ipairs(volcano:GetChildren()) do
        for _, desc in ipairs(child:GetDescendants()) do
            if desc:IsA("BasePart")
            and (desc:FindFirstChildOfClass("TouchTransmitter") or desc:FindFirstChild("TouchInterest")) then
                table.insert(parts, desc)
            end
        end
    end
    return parts
end

local function SafeTeleportMany(batch)
    if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
    lotModuleRef.TeleportMany(batch)
    if lotModuleRef.IsBusy() then lotModuleRef.WaitForBatch() end
end

local function RunSingleTreeMod(aliveRef, sawmill, sawmillCF, treeModel, treeIndex, treeTotal)
    local session = {
        touchParts = nil,
        touchSizes = nil,
        touchCFs = nil,
        lavaRestored = false,
    }

    local finished = false

    local function RestoreLava()
        if session.lavaRestored then return end
        session.lavaRestored = true
        if session.touchParts then
            for i, tp in ipairs(session.touchParts) do
                pcall(function()
                    if tp and tp.Parent then
                        tp.Size = session.touchSizes[i]
                        tp.CFrame = session.touchCFs[i]
                    end
                end)
            end
        end
    end

    local function Cancelled()
        return (not aliveRef[1]) or (not isModding)
    end

    local function Sleep(duration)
        local deadline = tick() + duration
        while tick() < deadline do
            if Cancelled() then return false end
            task.wait()
        end
        return not Cancelled()
    end

    local function Bail(title, text)
        if not finished then
            finished = true
            RestoreLava()
            if title then Notify(title, text) end
        end
        return false
    end

    local prefix = ("[%d/%d]"):format(treeIndex, treeTotal)

    DebugLog("print", ("[ModTree] %s Analysing tree: %s"):format(prefix, treeModel.Name))
    local analysis = AnalyzeTree(treeModel)

    if #analysis.all == 0 then
        return Bail("Mod Tree", prefix .. " No wood sections found.")
    end
    if not analysis.target then
        return Bail("Mod Tree", prefix .. " No weld-holding section found.")
    end

    local baseSection = nil
    for _, entry in ipairs(analysis.all) do
        if entry.id == 1 then baseSection = entry.part; break end
    end
    if not baseSection then baseSection = analysis.all[1].part end
    if not baseSection then
        return Bail("Mod Tree", prefix .. " Could not resolve base section.")
    end

    local treeClassObj = treeModel:FindFirstChild("TreeClass")
    local treeClass = treeClassObj and treeClassObj.Value or nil

    local logModels = workspace:FindFirstChild("LogModels")
    local beforeLogs = {}
    if logModels then
        for _, m in ipairs(logModels:GetChildren()) do beforeLogs[m] = true end
    end

    local function GetOurNewLogModels()
        local result = {}
        if logModels then
            for _, m in ipairs(logModels:GetChildren()) do
                if not beforeLogs[m] and m:IsA("Model") then
                    table.insert(result, m)
                end
            end
        end
        return result
    end

    local function FindSectionInScope(targetID)
        for _, entry in ipairs(analysis.all) do
            if entry.id == targetID and entry.part and entry.part.Parent then
                return entry.part
            end
        end
        for _, desc in ipairs(treeModel:GetDescendants()) do
            if desc:IsA("BasePart") then
                local idVal = desc:FindFirstChild("ID")
                if idVal and idVal.Value == targetID then return desc end
            end
        end
        for _, model in ipairs(GetOurNewLogModels()) do
            for _, desc in ipairs(model:GetDescendants()) do
                if desc:IsA("BasePart") then
                    local idVal = desc:FindFirstChild("ID")
                    if idVal and idVal.Value == targetID then return desc end
                end
            end
        end
        return nil
    end

    if Cancelled() then return Bail(nil, nil) end

    DebugLog("print", ("[ModTree] %s Teleporting tree to mod zone..."):format(prefix))
    local tpOk, tpErr = pcall(function()
        SafeTeleportMany({ { target = baseSection, goalCF = dropZoneCf } })
        baseSection.CFrame = modTpCf
    end)
    if not tpOk then
        return Bail("Mod Tree", prefix .. " Teleport failed: " .. tostring(tpErr))
    end
    if Cancelled() then return Bail(nil, nil) end

    local touchParts = GetAllLavaTouchParts()
    if #touchParts == 0 then
        return Bail("Mod Tree", prefix .. " No lava touch parts found.")
    end
    DebugLog("print", ("[ModTree] %s Found %d lava touch part(s)."):format(prefix, #touchParts))

    local touchSizes, touchCFs = {}, {}
    for i, tp in ipairs(touchParts) do
        touchSizes[i] = tp.Size
        touchCFs[i] = tp.CFrame
        pcall(function() tp.Size = Vector3.new(0.1, 0.1, 0.1) end)
    end
    session.touchParts = touchParts
    session.touchSizes = touchSizes
    session.touchCFs = touchCFs

    local targetSection = analysis.target.part
    local tipID = analysis.tipID
    DebugLog("print", ("[ModTree] %s Target ID=%d | Tip ID=%d"):format(prefix, analysis.target.id, tipID))

    local maxBurnAttempts = 5
    local burnConfirmed = false

    for attempt = 1, maxBurnAttempts do
        if Cancelled() then break end

        if attempt > 1 then
            DebugLog("print", ("[ModTree] %s Retrying burn (%d/%d)."):format(prefix, attempt, maxBurnAttempts))
            pcall(function() baseSection.CFrame = modTpCf end)
            if not Sleep(0.1) then break end
        end

        local lockConn = RunService.Heartbeat:Connect(function()
            pcall(function()
                local targetCF = targetSection.CFrame
                for _, tp in ipairs(touchParts) do
                    tp.Size = Vector3.new(0.1, 0.1, 0.1)
                    tp.CFrame = targetCF
                end
            end)
        end)
        local lockOk = Sleep(0.1)
        lockConn:Disconnect()

        for i, tp in ipairs(touchParts) do
            pcall(function() tp.Size = touchSizes[i]; tp.CFrame = touchCFs[i] end)
        end

        if not lockOk then break end
        if not Sleep(0.1) then break end

        if treeModel:FindFirstChild("Burning") then
            DebugLog("print", ("[ModTree] %s Burning confirmed (attempt %d/%d)."):format(prefix, attempt, maxBurnAttempts))
            burnConfirmed = true
            break
        end

        DebugLog("warn", ("[ModTree] %s Burning not detected (attempt %d/%d)."):format(prefix, attempt, maxBurnAttempts))
    end

    RestoreLava()

    if Cancelled() then return Bail(nil, nil) end
    if not burnConfirmed then
        return Bail("Mod Tree", prefix .. " Could not confirm the tree is burning.")
    end

    DebugLog("print", ("[ModTree] %s Repositioning sections."):format(prefix))
    local tipSection = FindSectionInScope(tipID)
    pcall(function() targetSection.CFrame = CFrame.new(1279, 52, 2328) end)
    pcall(function() baseSection.CFrame = dropZoneCf end)

    if tipSection and tipSection.Parent then
        local halfHeight = tipSection.Size.Y / 2
        local adjustedCF = sawmillCF * CFrame.new(0, 0, 0)
        pcall(function() tipSection.CFrame = adjustedCF end)
        DebugLog("print", ("[ModTree] %s Tip (ID=%d) placed at sawmill (height offset %.2f)."):format(prefix, tipID, halfHeight))
        if not Sleep(1) then return Bail(nil, nil) end
    else
        DebugLog("warn", ("[ModTree] %s Tip (ID=%d) not available at burn time."):format(prefix, tipID))
    end

    DebugLog("print", ("[ModTree] %s Waiting for weld-holder removal..."):format(prefix))
    local disappearDeadline = tick() + disappearTimeout
    while tick() < disappearDeadline do
        if Cancelled() then return Bail(nil, nil) end
        if not targetSection or not targetSection.Parent then break end
        task.wait(0.1)
    end
    if targetSection and targetSection.Parent then
        DebugLog("warn", ("[ModTree] %s Weld-holder did not disappear in time - proceeding."):format(prefix))
    else
        DebugLog("print", ("[ModTree] %s Weld-holder removed."):format(prefix))
    end

    DebugLog("print", ("[ModTree] %s Chopping stump..."):format(prefix))

    local stumpID = analysis.stump and analysis.stump.id or 1
    local stumpSection = FindSectionInScope(stumpID)

    local tool, axeName = GetBestAxe(treeClass)
    if not tool then
        DebugLog("warn", ("[ModTree] %s No axe found - skipping stump chop."):format(prefix))
        Notify("Mod Tree", prefix .. " No axe found - equip one to chop the stump.")
    else
        DebugLog("print", ("[ModTree] %s Using '%s' (treeClass=%s)."):format(prefix, axeName, tostring(treeClass)))

        local initialSize = stumpSection and stumpSection.Size
                         or Vector3.new(math.huge, math.huge, math.huge)

        local function TreeHasFallen()
            if not stumpSection or not stumpSection.Parent then return true end
            return stumpSection.Size.Y < initialSize.Y - 1
        end

        local chopDone = false
        local chopDeadline = tick() + chopConfirmTimeout

        while not chopDone and tick() < chopDeadline do
            if Cancelled() then return Bail(nil, nil) end
            if not stumpSection or not stumpSection.Parent then
                stumpSection = FindSectionInScope(stumpID)
                if stumpSection then initialSize = stumpSection.Size end
            end
            if not stumpSection or not stumpSection.Parent then
                DebugLog("warn", ("[ModTree] %s Stump section lost - aborting chop."):format(prefix)); break
            end
            FireCutSection(stumpSection, tool, axeName, treeClass,
                function() return Cancelled() or TreeHasFallen() end)
            chopDone = TreeHasFallen()
        end

        if Cancelled() then return Bail(nil, nil) end

        if chopDone then
            DebugLog("print", ("[ModTree] %s Chop confirmed."):format(prefix))
        else
            DebugLog("warn", ("[ModTree] %s Chop timed out - proceeding anyway."):format(prefix))
        end
    end

    if Cancelled() then return Bail(nil, nil) end
    DebugLog("print", ("[ModTree] %s Done."):format(prefix))
    finished = true
    return true
end

local function RunModLoop(onDone)
    modAliveRef = { true }
    local aliveRef = modAliveRef

    isModding = true

    local char0 = Player.Character
    local root0 = char0 and char0:FindFirstChild("HumanoidRootPart")
    local preModCF = root0 and root0.CFrame

    local finished = false

    local function ReturnPlayer(cf)
        if not cf then return end
        local ch = Player.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp then
            pcall(function()
                hrp.CFrame = cf
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end)
        end
    end

    local function Finish(notifyTitle, notifyText, returnCF)
        if finished then return end
        finished = true
        ReturnPlayer(returnCF or preModCF)
        UnequipAxe() -- right as we are back at the original position
        if notifyTitle then Notify(notifyTitle, notifyText) end
        isModding = false
        currentSession = nil
        if onDone then onDone() end
    end

    local function Cancelled()
        return (not aliveRef[1]) or (not isModding)
    end

    local function FinishCancel()
        DebugLog("print", "[ModTree] Cancelled - returning player.")
        Finish(nil, nil, preModCF)
    end

    local function FinishError(msg)
        DebugLog("warn", "[ModTree] " .. msg)
        Finish("Mod Tree", "Failed: " .. msg, preModCF)
    end

    if not lotModuleRef then return FinishError("LOT teleport module is not available.") end
    if not _G.LT2Axes then return FinishError("LT2Axes is not loaded.") end

    NotifyDebug("Mod Tree", "Click trees to queue them, then click your sawmill to start.")

    local treeQueue, sawmill = WaitForTreeQueueThenSawmill(aliveRef)

    if Cancelled() then return FinishCancel() end
    if not sawmill then return FinishError("No sawmill was selected.") end
    if #treeQueue == 0 then return FinishError("No trees were selected.") end

    DebugLog("print", ("[ModTree] %d tree(s) queued. Sawmill: %s"):format(#treeQueue, sawmill.Name))

    local sawmillParticles = sawmill:FindFirstChild("Particles", true)
    local sawmillCF
    if sawmillParticles and sawmillParticles:IsA("BasePart") then
        sawmillCF = sawmillParticles.CFrame
    else
        DebugLog("warn", "[ModTree] Particles part not found - using bounding box.")
        sawmillCF = select(1, sawmill:GetBoundingBox())
    end

    local function SawmillStandCF()
        return sawmillCF * CFrame.new(0, 8, 6)
    end

    NotifyDebug("Mod Tree", ("Processing %d tree(s)..."):format(#treeQueue))

    local successCount = 0
    for i, treeModel in ipairs(treeQueue) do
        if Cancelled() then return FinishCancel() end

        DebugLog("print", ("[ModTree] Starting tree %d/%d: %s"):format(i, #treeQueue, treeModel.Name))
        Notify("Mod Tree", ("Tree %d/%d - modding %s"):format(i, #treeQueue, treeModel.Name))

        local ok = RunSingleTreeMod(aliveRef, sawmill, sawmillCF, treeModel, i, #treeQueue)

        if Cancelled() then return FinishCancel() end

        if ok then
            successCount = successCount + 1
            DebugLog("print", ("[ModTree] Tree %d/%d succeeded."):format(i, #treeQueue))
        else
            DebugLog("warn", ("[ModTree] Tree %d/%d failed/skipped."):format(i, #treeQueue))
        end

        if i < #treeQueue then task.wait(1) end
    end

    local summary = ("Done! %d/%d tree(s) modded."):format(successCount, #treeQueue)
    DebugLog("print", "[ModTree] " .. summary)
    Finish("Mod Tree", summary, SawmillStandCF())
end

function ModTreeModule.Init(Tab, lot, lib)
    if lot ~= nil then lotModuleRef = lot end
    if lib ~= nil then Lib = lib end

    Tab:CreateSection("Mod Options")

    local ModSawmillBtn

    local function SetSawmillState(active)
        if ModSawmillBtn then
            ModSawmillBtn:SetText(active and "Cancel" or "")
        end
    end

    ModSawmillBtn = Tab:CreateAction("Mod Sawmill", "", function()
        if isModSawmill then
            isModSawmill = false
            sawmillAliveRef[1] = false
            SetSawmillState(false)
            DebugLog("print", "[ModTree] Mod Sawmill cancelled.")
            return
        end

        isModSawmill = true
        SetSawmillState(true)

        task.spawn(function()
            sawmillAliveRef = { true }
            local aliveRef = sawmillAliveRef

            local function done()
                isModSawmill = false
                SetSawmillState(false)
            end

            NotifyDebug("Mod Sawmill", "Click your sawmill.")

            local sawmill = WaitForSawmillClick(aliveRef)
            if not aliveRef[1] then return end

            if not sawmill then
                Notify("Mod Sawmill", "No sawmill selected.")
                return done()
            end

            local ok, placed = pcall(function() return PlaceBlueprintAtSawmill(sawmill) end)
            if ok then
                if placed then
                    Notify("Mod Sawmill", "Fill the blueprint!")
                else
                    Notify("Mod Sawmill", "Blueprint already placed - fill it if you haven't!")
                end
            else
                DebugLog("warn", "[ModTree] Mod Sawmill failed: " .. tostring(placed))
                Notify("Mod Sawmill", "Failed to place blueprint.")
            end

            done()
        end)
    end, false)

    ModSawmillBtn:AddTooltip(
        "Places a Floor2 blueprint at your sawmill's output end.\n" ..
        "After placement, fill the blueprint with wood planks\n" ..
        "so the modded log lands on a full surface."
    )
end

ModTreeModule.Unload = function()
    isModSawmill = false
    isModding = false
    sawmillAliveRef[1] = false
    modAliveRef[1] = false
end

return ModTreeModule
]==])() end)
		if okMod and modTree then
			state.modTree = modTree
			local lib = {Notify = function(_, title, text) functions.notify(tostring(title), tostring(text)) end}
			local ok, err = pcall(modTree.Init, api, lotModule, lib)
			if not ok then warn("[tree] mod options init failed: " .. tostring(err)) end
		else
			warn("[tree] mod options load failed: " .. tostring(modTree))
		end
	end)
end

-- settings
local settings = ui.category("Settings")
local sec = settings.section("UI")
sec.textbox("Config Name", function(t) print("Config", t) end, "name...")
sec.keybind("Toggle UI", function() ui.mainframe.Visible = not ui.mainframe.Visible end, Enum.KeyCode.LeftAlt)
sec.label("Azure UI Library")
sec.button("Unload Azure", function() functions.unload() end, true)

library.ThemeEditor(ui, settings)

-- button
local btn = Instance.new("TextButton")
btn.Name = "ToggleUI"
btn.Parent = ui.screengui
btn.AnchorPoint = Vector2.new(0, 0.5)
btn.Size = UDim2.new(0, 60, 0, 30)
btn.Position = UDim2.new(0, 5, 0.567, 0)
btn.BorderSizePixel = 0
btn.Visible = library.mobile
btn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
btn.AutoButtonColor = false
btn.Text = "Open/Close"
btn.TextColor3 = Color3.fromRGB(236, 239, 244)
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 11
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

-- press feedback
btn.InputBegan:Connect(function(i)
	if isPress(i) then
		ts:Create(btn, TweenInfo.new(0.08, quad, OUT), {Size = UDim2.new(0, 56, 0, 27)}):Play()
	end
end)
btn.InputEnded:Connect(function(i)
	if isPress(i) then
		ts:Create(btn, TweenInfo.new(0.12, quad, OUT), {Size = UDim2.new(0, 60, 0, 30)}):Play()
	end
end)

-- theme
local function themeBtn()
	btn.BackgroundColor3 = Themes.DarkContrastColor
	btn.TextColor3 = Themes.TextColor
end
table.insert(Refreshers, themeBtn)
themeBtn()

-- tap
local moved = false
btn.MouseButton1Click:Connect(function()
	if moved then
		moved = false
		return
	end
	ui.mainframe.Visible = not ui.mainframe.Visible
end)

-- drag
local drag, start, origin
btn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		drag, start, origin = true, i.Position, btn.Position
		moved = false
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then drag = false end
		end)
	end
end)
game:GetService("UserInputService").InputChanged:Connect(function(i)
	if drag and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - start
		if math.abs(d.X) + math.abs(d.Y) > 4 then
			moved = true
		end
		if moved then
			btn.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end
end)

ui.notify("notify", "Azure loaded", 4)

-- reachable from the executor
pcall(function()
	library.Unload = functions.unload
	local env = getgenv()
	env.Azure = library
	if env.library == nil then env.library = library end
	if env.rgb == nil then env.rgb = rgb end
end)
return library
