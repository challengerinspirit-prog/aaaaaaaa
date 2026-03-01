-- Sailor HUB | Xeno Executor (Roblox Drawing API)
-- Compatible with: Xeno, and most modern executors supporting Drawing API

local Drawing = Drawing
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- ─── Utilities ───────────────────────────────────────────────────────────────
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function vec(x, y) return Vector2.new(x, y) end

-- ─── Theme ───────────────────────────────────────────────────────────────────
local T = {
    bg           = rgb(22, 24, 27),
    sidebar      = rgb(27, 29, 33),
    card         = rgb(33, 36, 41),
    cardHover    = rgb(40, 44, 51),
    accent       = rgb(88, 140, 255),
    accentDim    = rgb(55, 90, 180),
    toggleOn     = rgb(70, 140, 255),
    toggleOff    = rgb(58, 62, 70),
    text         = rgb(230, 232, 238),
    textDim      = rgb(130, 135, 150),
    textAccent   = rgb(140, 185, 255),
    border       = rgb(45, 50, 58),
    white        = rgb(255, 255, 255),
    shadow       = rgb(0, 0, 0),
}

-- ─── State ───────────────────────────────────────────────────────────────────
local S = {
    winX = 200, winY = 150,
    winW = 580, winH = 400,
    activeTab = 8,
    dragging = false,
    dragOffX = 0, dragOffY = 0,
    toggleAcrylic      = true,
    toggleTransparency = true,
    dropdownOpen       = false,
    dropdownSelected   = "Darker",
    dropdownOptions    = {"Default", "Dark", "Darker", "Light"},
    minimizeBind       = "Insert",
    visible            = true,
    tabs = {
        "Farm", "Farm (No Quest)", "Bosses",
        "Automation", "Shop", "Teleport", "PVP", "Settings"
    }
}

-- ─── Drawing Object Pool ─────────────────────────────────────────────────────
local objects = {}

local function newRect(props)
    local r = Drawing.new("Square")
    r.Filled = true
    r.Thickness = 1
    for k, v in pairs(props) do r[k] = v end
    table.insert(objects, r)
    return r
end

local function newText(props)
    local t = Drawing.new("Text")
    t.Font = Drawing.Fonts.UI
    t.Size = props.Size or 14
    t.Center = props.Center or false
    t.Outline = false
    for k, v in pairs(props) do t[k] = v end
    table.insert(objects, t)
    return t
end

local function newCircle(props)
    local c = Drawing.new("Circle")
    c.Filled = true
    c.Thickness = 1
    for k, v in pairs(props) do c[k] = v end
    table.insert(objects, c)
    return c
end

local function newLine(props)
    local l = Drawing.new("Line")
    l.Thickness = 1
    for k, v in pairs(props) do l[k] = v end
    table.insert(objects, l)
    return l
end

local function clearAll()
    for _, obj in ipairs(objects) do
        pcall(function() obj:Remove() end)
    end
    objects = {}
end

-- ─── Hit Detection ────────────────────────────────────────────────────────────
local function mouseIn(x, y, w, h)
    local mp = UserInputService:GetMouseLocation()
    return mp.X >= x and mp.X <= x+w and mp.Y >= y and mp.Y <= y+h
end

-- ─── Draw Rounded Rect (simulated with overlapping rects) ────────────────────
local function drawRoundedRect(x, y, w, h, color, alpha)
    local a = alpha or 1
    -- main body
    newRect({Position=vec(x+4, y), Size=vec(w-8, h), Color=color, Transparency=a})
    newRect({Position=vec(x, y+4), Size=vec(w, h-8), Color=color, Transparency=a})
    -- corners (circles)
    for _, corner in ipairs({{x+4,y+4},{x+w-4,y+4},{x+4,y+h-4},{x+w-4,y+h-4}}) do
        newCircle({Position=vec(corner[1],corner[2]), Radius=4, Color=color, Transparency=a})
    end
end

-- ─── Draw Toggle ─────────────────────────────────────────────────────────────
local function drawToggle(x, y, on)
    local col = on and T.toggleOn or T.toggleOff
    drawRoundedRect(x, y, 40, 20, col)
    -- knob
    local kx = on and x+29 or x+11
    newCircle({Position=vec(kx, y+10), Radius=7, Color=T.white})
end

-- ─── Draw Chevron ─────────────────────────────────────────────────────────────
local function drawChevron(x, y, color)
    newLine({From=vec(x,y+3), To=vec(x+4,y+7), Color=color, Thickness=1.5})
    newLine({From=vec(x+4,y+7), To=vec(x+8,y+3), Color=color, Thickness=1.5})
end

-- ─── Main Render Function ─────────────────────────────────────────────────────
local function render()
    clearAll()
    if not S.visible then return end

    local wx, wy = S.winX, S.winY
    local ww, wh = S.winW, S.winH
    local sbW = 148

    -- Shadow
    newRect({Position=vec(wx+3,wy+3), Size=vec(ww,wh), Color=T.shadow, Transparency=0.35})

    -- Window BG
    drawRoundedRect(wx, wy, ww, wh, T.bg)

    -- ── Title Bar ────────────────────────────────────────────────────────────
    drawRoundedRect(wx, wy, ww, 34, T.sidebar)
    -- cover bottom round of titlebar
    newRect({Position=vec(wx,wy+20), Size=vec(ww,14), Color=T.sidebar})

    newText({Position=vec(wx+12, wy+10), Text="Sailor HUB  by vibecoding",
             Color=T.textDim, Size=13})

    -- Close / Max / Min dots
    local dotColors = {rgb(220,80,80), rgb(230,165,50), rgb(75,190,100)}
    local dotLabels = {"×","□","−"}
    for i, dc in ipairs(dotColors) do
        local dx = wx + ww - 18 - (i-1)*22
        local hover = mouseIn(dx-7, wy+10, 14, 14)
        newCircle({Position=vec(dx, wy+17), Radius=6,
                   Color=hover and T.white or dc})
        if hover then
            newText({Position=vec(dx-4, wy+10), Text=dotLabels[i],
                     Color=T.bg, Size=11})
        end
    end

    -- ── Sidebar ──────────────────────────────────────────────────────────────
    newRect({Position=vec(wx, wy+34), Size=vec(sbW, wh-34), Color=T.sidebar})

    for i, tab in ipairs(S.tabs) do
        local ty = wy + 34 + (i-1)*40 + 4
        local active = S.activeTab == i
        local hover  = mouseIn(wx, ty, sbW, 36)

        if active then
            -- indicator
            newRect({Position=vec(wx,ty+6), Size=vec(3,24), Color=T.accent})
            drawRoundedRect(wx+6, ty+2, sbW-12, 32, T.card)
        elseif hover then
            drawRoundedRect(wx+6, ty+2, sbW-12, 32, T.card)
        end

        -- arrow
        newText({Position=vec(wx+14, ty+11),
                 Text="›",
                 Color=active and T.textAccent or T.textDim,
                 Size=15})

        newText({Position=vec(wx+26, ty+11),
                 Text=tab,
                 Color=active and T.white or (hover and T.text or T.textDim),
                 Size=13})
    end

    -- ── Content Area ─────────────────────────────────────────────────────────
    local cx = wx + sbW + 12
    local cy = wy + 34 + 10
    local cw = ww - sbW - 22

    -- Title
    newText({Position=vec(cx, cy), Text="Settings", Color=T.text, Size=20})

    -- Card: Refresh list
    local r1y = cy + 32
    local r1h = mouseIn(cx, r1y, cw, 40) and T.cardHover or T.card
    drawRoundedRect(cx, r1y, cw, 40, r1h)
    newText({Position=vec(cx+10, r1y+13), Text="Refresh list", Color=T.text, Size=13})
    newText({Position=vec(cx+cw-14, r1y+13), Text="›", Color=T.textDim, Size=14})

    -- Card: Set as autoload
    local r2y = r1y + 48
    local r2c = mouseIn(cx, r2y, cw, 50) and T.cardHover or T.card
    drawRoundedRect(cx, r2y, cw, 50, r2c)
    newText({Position=vec(cx+10, r2y+8),  Text="Set as autoload", Color=T.text, Size=13})
    newText({Position=vec(cx+10, r2y+26), Text="Current autoload config: none",
             Color=T.textDim, Size=11})
    newText({Position=vec(cx+cw-14, r2y+20), Text="›", Color=T.textDim, Size=14})

    -- Section header
    local secY = r2y + 60
    newText({Position=vec(cx, secY), Text="Interface", Color=T.text, Size=15})

    -- Theme row + Dropdown
    local thY = secY + 24
    drawRoundedRect(cx, thY, cw, 44, T.card)
    newText({Position=vec(cx+10, thY+8),  Text="Theme",                    Color=T.text, Size=13})
    newText({Position=vec(cx+10, thY+24), Text="Changes the interface theme.", Color=T.textDim, Size=11})
    -- dropdown box
    local ddX = cx+cw-108
    local ddHov = mouseIn(ddX, thY+10, 98, 26)
    drawRoundedRect(ddX, thY+10, 98, 26, ddHov and T.cardHover or T.bg)
    newRect({Position=vec(ddX,thY+10), Size=vec(98,26), Color=T.border, Transparency=0})
    -- border line
    newLine({From=vec(ddX,thY+10), To=vec(ddX+98,thY+10), Color=T.border, Thickness=1})
    newLine({From=vec(ddX,thY+36), To=vec(ddX+98,thY+36), Color=T.border, Thickness=1})
    newLine({From=vec(ddX,thY+10), To=vec(ddX,thY+36),    Color=T.border, Thickness=1})
    newLine({From=vec(ddX+98,thY+10), To=vec(ddX+98,thY+36), Color=T.border, Thickness=1})
    newText({Position=vec(ddX+8, thY+17), Text=S.dropdownSelected, Color=T.text, Size=12})
    newText({Position=vec(ddX+78, thY+17), Text=S.dropdownOpen and "▲" or "▼",
             Color=T.textDim, Size=10})

    if S.dropdownOpen then
        for i, opt in ipairs(S.dropdownOptions) do
            local oy = thY + 36 + (i-1)*26
            local oh = mouseIn(ddX, oy, 98, 26)
            drawRoundedRect(ddX, oy, 98, 26, oh and T.cardHover or T.card)
            newText({Position=vec(ddX+8, oy+7),
                     Text=opt,
                     Color=(opt == S.dropdownSelected) and T.accent or T.text,
                     Size=12})
        end
    end

    -- Acrylic row
    local acY = thY + 52
    drawRoundedRect(cx, acY, cw, 44, T.card)
    newText({Position=vec(cx+10, acY+8),  Text="Acrylic",                              Color=T.text, Size=13})
    newText({Position=vec(cx+10, acY+24), Text="The blurred background requires graphic quality 8+",
             Color=T.textDim, Size=11})
    drawToggle(cx+cw-48, acY+12, S.toggleAcrylic)

    -- Transparency row
    local trY = acY + 52
    drawRoundedRect(cx, trY, cw, 44, T.card)
    newText({Position=vec(cx+10, trY+8),  Text="Transparency",                    Color=T.text, Size=13})
    newText({Position=vec(cx+10, trY+24), Text="Makes the interface transparent.", Color=T.textDim, Size=11})
    drawToggle(cx+cw-48, trY+12, S.toggleTransparency)

    -- Minimize Bind row
    local mbY = trY + 52
    drawRoundedRect(cx, mbY, cw, 44, T.card)
    newText({Position=vec(cx+10, mbY+15), Text="Minimize Bind", Color=T.text, Size=13})
    newText({Position=vec(cx+cw-55, mbY+15), Text=S.minimizeBind, Color=T.textAccent, Size=13})
end

-- ─── Input Handling ───────────────────────────────────────────────────────────
local mouse = UserInputService:GetMouseLocation

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end

    -- Keyboard: toggle visibility with Insert
    if input.KeyCode == Enum.KeyCode.Insert then
        S.visible = not S.visible
        render()
        return
    end

    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not S.visible then return end

    local mp = UserInputService:GetMouseLocation()
    local mx, my = mp.X, mp.Y
    local wx, wy = S.winX, S.winY
    local ww, wh = S.winW, S.winH
    local sbW = 148

    -- Close button
    if mouseIn(wx+ww-24, wy+10, 14, 14) then
        S.visible = false
        render()
        return
    end

    -- Title bar drag start
    if mouseIn(wx, wy, ww-80, 34) then
        S.dragging = true
        S.dragOffX = mx - wx
        S.dragOffY = my - wy
        return
    end

    -- Tabs
    for i = 1, #S.tabs do
        local ty = wy + 34 + (i-1)*40 + 4
        if mouseIn(wx, ty, sbW, 36) then
            S.activeTab = i
            S.dropdownOpen = false
            render()
            return
        end
    end

    -- Content interactions
    local cx = wx + sbW + 12
    local cy = wy + 34 + 10
    local cw = ww - sbW - 22
    local secY = cy + 32 + 48 + 60
    local thY  = secY + 24
    local acY  = thY + 52
    local trY  = acY + 52

    -- Acrylic toggle
    if mouseIn(cx+cw-48, acY+12, 40, 20) then
        S.toggleAcrylic = not S.toggleAcrylic
        S.dropdownOpen = false
        render()
        return
    end

    -- Transparency toggle
    if mouseIn(cx+cw-48, trY+12, 40, 20) then
        S.toggleTransparency = not S.toggleTransparency
        S.dropdownOpen = false
        render()
        return
    end

    -- Dropdown open/close
    local ddX = cx+cw-108
    if mouseIn(ddX, thY+10, 98, 26) then
        S.dropdownOpen = not S.dropdownOpen
        render()
        return
    end

    -- Dropdown option select
    if S.dropdownOpen then
        for i, opt in ipairs(S.dropdownOptions) do
            local oy = thY + 36 + (i-1)*26
            if mouseIn(ddX, oy, 98, 26) then
                S.dropdownSelected = opt
                S.dropdownOpen = false
                render()
                return
            end
        end
        S.dropdownOpen = false
        render()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        S.dragging = false
    end
end)

-- ─── Drag & Hover Loop ────────────────────────────────────────────────────────
local lastMX, lastMY = 0, 0

RunService.RenderStepped:Connect(function()
    if not S.visible then return end

    local mp = UserInputService:GetMouseLocation()

    -- Dragging
    if S.dragging then
        S.winX = mp.X - S.dragOffX
        S.winY = mp.Y - S.dragOffY
        render()
        return
    end

    -- Re-render on mouse move for hover effects
    if mp.X ~= lastMX or mp.Y ~= lastMY then
        lastMX, lastMY = mp.X, mp.Y
        render()
    end
end)

-- ─── Initial Render ───────────────────────────────────────────────────────────
render()
print("[SailorHUB] Loaded! Press Insert to toggle.")
