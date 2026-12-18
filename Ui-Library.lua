local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==============================================
-- PASTA DA LIBRARY
--==============================================
local LIBRARY_FOLDER = ".Spoof-Hub"

local function ensureFolder()
    if type(makefolder) == "function" and type(isfolder) == "function" then
        if not isfolder(LIBRARY_FOLDER) then
            pcall(makefolder, LIBRARY_FOLDER)
        end
    end
end

ensureFolder()

--==============================================
-- DEFAULTS
--==============================================
local DEFAULT_CONFIG = {
    Title = "UI Library",
    ScriptName = "CustomUILibrary",
    IconImage = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Isonash1.png",
    BackgroundImage = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Isonash2.png",
    OrbitImage = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Isonash3.png",
    OrbitEnabled = true,
    OrbitRadius = 60,
    OrbitOffsetX = -11,
    OrbitSpeed = 3,
    OrbitIconSize = 69,
    Width = 780,
    Height = 450,

    ToggleButtonWidth = 115,
    ToggleButtonHeight = 109,

    ReferenceScreenWidth = 1080,

    Theme = {
        Background = Color3.fromRGB(25, 25, 30),
        Secondary  = Color3.fromRGB(35, 35, 42),
        Tertiary   = Color3.fromRGB(45, 45, 55),
        Accent     = Color3.fromRGB(220, 50, 50),
        Text       = Color3.fromRGB(240, 240, 245),
        SubText    = Color3.fromRGB(160, 160, 170),
        Stroke     = Color3.fromRGB(60, 60, 70),
    },

    Font = Enum.Font.GothamMedium,
    FontBold = Enum.Font.GothamBold,

    loadSaveConfig = false,
    AutoLoadLastConfig = false,
    AutoLoadDelay = 3,
}

--==============================================
-- URL GITHUB -> RAW
--==============================================
local function toRawGithubUrl(url)
    if type(url) ~= "string" then return url end
    local user, repo, branch, path = url:match(
        "^https?://github%.com/([^/]+)/([^/]+)/blob/([^/]+)/(.+)$"
    )
    if user and repo and branch and path then
        return "https://raw.githubusercontent.com/" .. user .. "/" .. repo .. "/" .. branch .. "/" .. path
    end
    local u2, r2, b2, p2 = url:match(
        "^https?://github%.com/([^/]+)/([^/]+)/raw/([^/]+)/(.+)$"
    )
    if u2 and r2 and b2 and p2 then
        return "https://raw.githubusercontent.com/" .. u2 .. "/" .. r2 .. "/" .. b2 .. "/" .. p2
    end
    return url
end

local ASSET_CACHE = {}

local function carregarIcone(url, fileName)
    if type(url) ~= "string" or url == "" then return nil end
    fileName = fileName or "ui_icon.png"
    local fullPath = LIBRARY_FOLDER .. "/" .. fileName
    local rawUrl = toRawGithubUrl(url)
    local ok, resultado = pcall(function()
        local dados = game:HttpGet(rawUrl)
        if type(dados) ~= "string" or #dados == 0 then
            error("Download vazio: " .. tostring(rawUrl))
        end
        if dados:sub(1, 1) == "<" then
            error("Resposta não é uma imagem (HTML): " .. tostring(rawUrl))
        end
        ensureFolder()
        writefile(fullPath, dados)
        return getcustomasset(fullPath)
    end)
    if ok and resultado then return resultado end
    if type(isfile) == "function" and type(getcustomasset) == "function" then
        local ok2, res2 = pcall(function()
            if isfile(fullPath) then return getcustomasset(fullPath) end
        end)
        if ok2 and res2 then return res2 end
    end
    return nil
end

local function carregarIconeCached(url, fileName)
    local key = tostring(url)
    if ASSET_CACHE[key] then return ASSET_CACHE[key] end
    local asset = carregarIcone(url, fileName)
    if asset then ASSET_CACHE[key] = asset end
    return asset
end

-- Modelo visual selecionado
local MODEL_FILE = LIBRARY_FOLDER .. "/selected_model.txt"
local SELECTED_MODEL = "Isonash"

if type(readfile) == "function" and type(isfile) == "function" then
    local ok, savedModel = pcall(function()
        if isfile(MODEL_FILE) then return readfile(MODEL_FILE) end
    end)
    if ok and (savedModel == "Isonash" or savedModel == "Malfoid") then
        SELECTED_MODEL = savedModel
    end
end

local MODEL_ASSETS = {
    Isonash = {
        Icon = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Isonash1.png",
        Background = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Isonash2.png",
        Orbit = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Isonash3.png",
    },
    Malfoid = {
        Icon = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Malfoid1.png",
        Background = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Malfoid2.png",
        Orbit = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Malfoid3.png",
    },
}

local function loadModelAssets(model)
    local assets = MODEL_ASSETS[model] or MODEL_ASSETS.Isonash
    return {
        Icon = carregarIconeCached(assets.Icon, string.lower(model) .. "_icon.png"),
        Background = carregarIconeCached(assets.Background, string.lower(model) .. "_background.png"),
        Orbit = carregarIconeCached(assets.Orbit, string.lower(model) .. "_orbit.png"),
    }
end

local initialAssets = loadModelAssets(SELECTED_MODEL)
DEFAULT_CONFIG.IconImage = initialAssets.Icon
DEFAULT_CONFIG.BackgroundImage = initialAssets.Background
DEFAULT_CONFIG.OrbitImage = initialAssets.Orbit

task.spawn(function()
    for modelName in pairs(MODEL_ASSETS) do
        if modelName ~= SELECTED_MODEL then
            loadModelAssets(modelName)
        end
    end
end)

--==============================================
-- PALETAS DOS MODELOS
--==============================================
local PALETTES = {
    Isonash = {
        Accent     = Color3.fromRGB(220, 50, 50),
        Background = Color3.fromRGB(25, 25, 30),
        Secondary  = Color3.fromRGB(35, 35, 42),
        Tertiary   = Color3.fromRGB(45, 45, 55),
        Stroke     = Color3.fromRGB(60, 60, 70),
    },
    Malfoid = {
        Accent     = Color3.fromRGB(35, 190, 85),
        Background = Color3.fromRGB(12, 30, 18),
        Secondary  = Color3.fromRGB(20, 55, 31),
        Tertiary   = Color3.fromRGB(29, 78, 43),
        Stroke     = Color3.fromRGB(45, 130, 68),
    },
}

--==============================================
-- UTILITÁRIOS
--==============================================
local function new(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    return inst
end

local function corner(parent, radius)
    return new("UICorner", { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
end

local function stroke(parent, color, thickness)
    return new("UIStroke", { Color = color, Thickness = thickness or 1, Parent = parent })
end

local function padding(parent, all)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, all), PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all), PaddingRight = UDim.new(0, all),
        Parent = parent,
    })
end

local function tween(obj, time, props)
    TweenService:Create(obj,
        TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        props):Play()
end

local function merge(base, override)
    local out = {}
    for k, v in pairs(base) do
        if type(v) == "table" then
            local t = {}
            for k2, v2 in pairs(v) do t[k2] = v2 end
            out[k] = t
        else
            out[k] = v
        end
    end
    for k, v in pairs(override or {}) do
        if type(v) == "table" and type(out[k]) == "table" then
            for k2, v2 in pairs(v) do out[k][k2] = v2 end
        else
            out[k] = v
        end
    end
    return out
end

--==============================================
-- PERSISTÊNCIA
--==============================================
local function jsonEncode(data)
    local ok, result = pcall(function()
        return game:GetService("HttpService"):JSONEncode(data)
    end)
    return ok and result or nil
end

local function jsonDecode(data)
    local ok, result = pcall(function()
        return game:GetService("HttpService"):JSONDecode(data)
    end)
    return ok and result or nil
end

local function getConfigFileName(config)
    local safeName = tostring(config.ScriptName or "CustomUILibrary"):gsub("[^%w_%-]", "_")
    return LIBRARY_FOLDER .. "/" .. safeName .. "_config.json"
end

local function canUseFileApi()
    return type(readfile) == "function"
        and type(writefile) == "function"
        and type(isfile) == "function"
end

local function loadSavedConfig(fileName)
    if not canUseFileApi() then return {} end
    if type(isfolder) == "function" and not isfolder(LIBRARY_FOLDER) then return {} end
    if not isfile(fileName) then return {} end
    local ok, content = pcall(readfile, fileName)
    if not ok or type(content) ~= "string" or content == "" then return {} end
    local decoded = jsonDecode(content)
    return type(decoded) == "table" and decoded or {}
end

local function saveConfig(fileName, data)
    if not canUseFileApi() then return false end
    ensureFolder()
    local encoded = jsonEncode(data)
    if not encoded then return false end
    return pcall(writefile, fileName, encoded)
end

--==============================================
-- BUILDER
--==============================================
local function Build(userConfig)
    local CONFIG = merge(DEFAULT_CONFIG, userConfig or {})
    local THEME = CONFIG.Theme

    local ConfigFileName = getConfigFileName(CONFIG)
    local ProfileFileName = LIBRARY_FOLDER .. "/" .. tostring(CONFIG.ScriptName or "CustomUILibrary") .. "_profiles.json"
    local SavedConfig = CONFIG.loadSaveConfig and loadSavedConfig(ConfigFileName) or {}
    local RuntimeConfig = {}
    local ControlRegistry = {}
    local ApplyingProfile = false

    local ProfileData = loadSavedConfig(ProfileFileName)
    if type(ProfileData.Profiles) ~= "table" then ProfileData.Profiles = {} end
    ProfileData.LastSelected = tostring(ProfileData.LastSelected or "")
    ProfileData.AutoLoad = ProfileData.AutoLoad == true

    local function getSaved(key, fallback)
        local value = SavedConfig[key]
        if value == nil then return fallback end
        return value
    end

    local function saveValue(key, value)
        RuntimeConfig[key] = value
        if CONFIG.loadSaveConfig and not ApplyingProfile then
            saveConfig(ConfigFileName, RuntimeConfig)
        end
    end

    local function cloneConfig(data)
        local out = {}
        for key, value in pairs(data or {}) do out[key] = value end
        return out
    end

    local function saveProfiles()
        return saveConfig(ProfileFileName, ProfileData)
    end

    local function applyProfile(name)
        local profile = ProfileData.Profiles[name]
        if type(profile) ~= "table" then return false end
        ApplyingProfile = true
        SavedConfig = cloneConfig(profile)
        for key, setter in pairs(ControlRegistry) do
            local value = profile[key]
            if value == nil and string.sub(key, 1, 7) == "Toggle_" then
                value = false
            end
            if value ~= nil then
                RuntimeConfig[key] = value
                pcall(setter, value)
            end
        end
        ApplyingProfile = false
        ProfileData.LastSelected = name
        saveProfiles()
        if CONFIG.loadSaveConfig then
            saveConfig(ConfigFileName, RuntimeConfig)
        end
        return true
    end

    for key, value in pairs(SavedConfig) do
        RuntimeConfig[key] = value
    end

    local ScreenGui = new("ScreenGui", {
        Name = CONFIG.ScriptName,
        ResetOnSpawn = false,
        DisplayOrder = 1000000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = playerGui,
    })

    --==============================================
    -- BOTÃO FLUTUANTE
    --==============================================
    local TOGGLE_W = tonumber(CONFIG.ToggleButtonWidth)  or 115
    local TOGGLE_H = tonumber(CONFIG.ToggleButtonHeight) or 109

    local ToggleButton = new("ImageButton", {
        Parent = ScreenGui,
        Size = UDim2.fromOffset(TOGGLE_W, TOGGLE_H),
        Position = UDim2.new(0, 24, 0.5, -TOGGLE_H / 2),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "",
        ImageTransparency = 1,
        AutoButtonColor = false,
        ZIndex = 100,
        Draggable = true,
        Active = true,
    })

    local OrbitScale
    local ToggleScale = new("UIScale", { Parent = ToggleButton, Scale = 1 })

    local ToggleIcon = new("ImageLabel", {
        Parent = ToggleButton,
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = CONFIG.IconImage,
        ImageColor3 = Color3.fromRGB(255, 255, 255),
        ImageTransparency = 0,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 101,
    })

    --==============================================
    -- ORBE
    --==============================================
    local OrbitController = nil
    local OrbitImageLabel = nil
    if CONFIG.OrbitImage and CONFIG.OrbitEnabled ~= false then
        local radius = tonumber(CONFIG.OrbitRadius) or 60
        local orbitOffsetX = tonumber(CONFIG.OrbitOffsetX) or 0
        local iconSize = tonumber(CONFIG.OrbitIconSize) or 69
        local speed = tonumber(CONFIG.OrbitSpeed) or 3
        if speed <= 0 then speed = 3 end

        local orbitPivot = new("Frame", {
            Parent = ScreenGui,
            Size = ToggleButton.Size,
            Position = ToggleButton.Position,
            AnchorPoint = Vector2.new(0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 102,
            ClipsDescendants = false,
        })

        OrbitScale = new("UIScale", { Parent = orbitPivot, Scale = 1 })

        local orbitIcon = new("ImageLabel", {
            Parent = orbitPivot,
            Size = UDim2.fromOffset(iconSize, iconSize),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, -radius),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = CONFIG.OrbitImage,
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            ImageTransparency = 0,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 103,
        })
        OrbitImageLabel = orbitIcon

        local function syncOrbit()
            orbitPivot.Position = ToggleButton.Position
            orbitPivot.Size = ToggleButton.Size
        end
        syncOrbit()

        local angle = 0
        local connection
        local lastAppliedAngle = -1

        local function updateIconPosition()
            local pivotW = orbitPivot.Size.X.Offset
            local pivotH = orbitPivot.Size.Y.Offset
            if pivotW <= 0 or pivotH <= 0 then
                pivotW = orbitPivot.AbsoluteSize.X
                pivotH = orbitPivot.AbsoluteSize.Y
            end
            local px = pivotW * 0.5 + orbitOffsetX + math.cos(math.rad(angle)) * radius
            local py = pivotH * 0.5 + math.sin(math.rad(angle)) * radius
            orbitIcon.Position = UDim2.fromOffset(px, py)
            orbitIcon.Rotation = 0
        end

        local function startLoop()
            if connection then return end
            connection = RunService.Heartbeat:Connect(function(dt)
                angle = (angle + (360 / speed) * dt) % 360
                if math.abs(angle - lastAppliedAngle) < 0.5 then return end
                lastAppliedAngle = angle
                updateIconPosition()
            end)
        end

        updateIconPosition()
        startLoop()

        orbitPivot:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateIconPosition)
        orbitPivot:GetPropertyChangedSignal("Size"):Connect(updateIconPosition)

        ToggleButton:GetPropertyChangedSignal("Position"):Connect(syncOrbit)
        ToggleButton:GetPropertyChangedSignal("Size"):Connect(function()
            syncOrbit()
            updateIconPosition()
        end)

        OrbitController = {
            sync = syncOrbit,
            destroy = function()
                if connection then connection:Disconnect(); connection = nil end
                if orbitPivot then orbitPivot:Destroy() end
            end,
        }
    end

    -- Janela
    local Main = new("Frame", {
        Parent = ScreenGui,
        Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = THEME.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = true,
        ZIndex = 5,
    })

    -- Outline da janela principal (borda colorida)
    local MainOutline = stroke(Main, THEME.Accent, 2)

    --==============================================
    -- ESCALA
    --==============================================
    local MainScale = new("UIScale", { Parent = Main, Scale = 1 })

    local REFERENCE_SCREEN_WIDTH = tonumber(CONFIG.ReferenceScreenWidth) or 1080

    local viewportConnection
    local cameraConnection

    local function updateLibraryScale()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local screenW = ScreenGui.AbsoluteSize.X
        if screenW <= 0 then screenW = camera.ViewportSize.X end
        if screenW <= 0 then return end
        local scale = screenW / REFERENCE_SCREEN_WIDTH
        scale = math.clamp(scale, 0.3, 2.0)
        MainScale.Scale = scale
        ToggleScale.Scale = scale
        if OrbitScale then OrbitScale.Scale = scale end
    end

    local function bindCurrentCamera()
        if viewportConnection then
            viewportConnection:Disconnect()
            viewportConnection = nil
        end
        local camera = workspace.CurrentCamera
        if camera then
            viewportConnection = camera:GetPropertyChangedSignal("ViewportSize")
                :Connect(updateLibraryScale)
        end
        updateLibraryScale()
    end

    bindCurrentCamera()
    cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera")
        :Connect(bindCurrentCamera)
    ScreenGui:GetPropertyChangedSignal("AbsoluteSize")
        :Connect(updateLibraryScale)

    corner(Main, 14)

    --==============================================
    -- TOPBAR
    --==============================================
    local Topbar = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = THEME.Secondary,
        BorderSizePixel = 0,
    })
    corner(Topbar, 14)

    new("TextLabel", {
        Parent = Topbar,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -120, 1, 0),
        Position = UDim2.fromOffset(24, 0),
        Font = CONFIG.FontBold,
        Text = CONFIG.Title,
        TextColor3 = THEME.Text,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    -- Botões da topbar (hover seguro)
    local function makeTopButton(text, xOffset, size)
        local btn = new("TextButton", {
            Parent = Topbar,
            Size = UDim2.fromOffset(36, 36),
            Position = UDim2.new(1, xOffset, 0, 6),
            BackgroundColor3 = THEME.Tertiary,
            BorderSizePixel = 0,
            Font = CONFIG.FontBold,
            Text = text,
            TextColor3 = THEME.Text,
            TextSize = size or 20,
            AutoButtonColor = false,
            ZIndex = 15,
        })
        corner(btn, 8)

        local hovering = false
        local pressed = false

        btn:SetAttribute("Hovering", false)

        local function refresh()
            if hovering or pressed then
                btn.BackgroundColor3 = THEME.Accent
            else
                btn.BackgroundColor3 = THEME.Tertiary
            end
        end

        btn.MouseEnter:Connect(function()
            hovering = true
            btn:SetAttribute("Hovering", true)
            tween(btn, 0.15, { BackgroundColor3 = THEME.Accent })
        end)
        btn.MouseLeave:Connect(function()
            hovering = false
            btn:SetAttribute("Hovering", false)
            if not pressed then
                tween(btn, 0.15, { BackgroundColor3 = THEME.Tertiary })
            end
        end)
        btn.MouseButton1Down:Connect(function()
            pressed = true
            tween(btn, 0.08, { BackgroundColor3 = THEME.Accent })
        end)
        btn.MouseButton1Up:Connect(function()
            pressed = false
            tween(btn, 0.08, {
                BackgroundColor3 = hovering and THEME.Accent or THEME.Tertiary
            })
        end)

        btn:SetAttribute("RefreshBg", refresh)
        return btn
    end

    local CloseBtn    = makeTopButton("✕", -46, 20)
    local SettingsBtn = makeTopButton("⚙", -90, 22)
    local SearchBtn   = makeTopButton("🔍", -134, 20)
    local ModelBtn    = makeTopButton("🎨", -178, 18)
    ModelBtn.ZIndex = 20

    local TopButtons = { CloseBtn, SettingsBtn, SearchBtn, ModelBtn }

    local ModelDropdown = new("Frame", {
        Parent = Main,
        Size = UDim2.fromOffset(142, 0),
        Position = UDim2.new(1, -190, 0, 46),
        BackgroundColor3 = THEME.Background,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 30,
    })
    corner(ModelDropdown, 8)
    local ModelDropdownStroke = stroke(ModelDropdown, THEME.Stroke, 1)
    padding(ModelDropdown, 6)
    new("UIListLayout", {
        Parent = ModelDropdown,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    local currentModel = SELECTED_MODEL
    local modelItems = {}
    local BackgroundImageLabel = nil

    local function persistModel(model)
        if type(writefile) == "function" then
            ensureFolder()
            pcall(writefile, MODEL_FILE, model)
        end
    end

    -- Referência à paleta atual
    local currentPalette = PALETTES[SELECTED_MODEL] or PALETTES.Isonash

    -- Fábrica de "reaplicador de cores" — cada elemento criado registra
    -- uma função que aplica suas cores a partir de THEME.
    -- Isso garante que ao trocar de modelo, TODOS os elementos são atualizados
    -- imediatamente, não só quando o callback roda.
    local RecolorRegistry = {}

    local function registerRecolor(fn)
        table.insert(RecolorRegistry, fn)
        return fn
    end

    local function applyAllRegisteredRecolors()
        for _, fn in ipairs(RecolorRegistry) do
            pcall(fn)
        end
    end

    -- Registra um objeto com propriedades coloridas baseadas em THEME
    -- Cada entrada: { [instance] = { PropertyName = "ThemeKey" } }
    local ColorBindings = {}
    local function bindColor(instance, bindings)
        table.insert(ColorBindings, { instance = instance, bindings = bindings })
    end

    local function applyAllColorBindings()
        for _, entry in ipairs(ColorBindings) do
            local inst = entry.instance
            if inst and inst.Parent then
                for prop, themeKey in pairs(entry.bindings) do
                    local ok, color = pcall(function() return THEME[themeKey] end)
                    if ok and color then
                        pcall(function() inst[prop] = color end)
                    end
                end
            end
        end
    end

    -- Aplica modelo (com correção total de cores)
    local function applyModel(model)
        if MODEL_ASSETS[model] == nil then return end

        local previousModel = currentModel
        local oldPalette = PALETTES[previousModel] or currentPalette
        local newPalette = PALETTES[model]

        currentModel = model
        SELECTED_MODEL = model
        persistModel(model)

        -- 1) Assets
        local assets = loadModelAssets(model)
        if assets.Icon then
            ToggleIcon.Image = assets.Icon
            CONFIG.IconImage = assets.Icon
        end
        if assets.Background and BackgroundImageLabel then
            BackgroundImageLabel.Image = assets.Background
            CONFIG.BackgroundImage = assets.Background
        end
        if assets.Orbit and OrbitImageLabel then
            OrbitImageLabel.Image = assets.Orbit
            CONFIG.OrbitImage = assets.Orbit
        end

        local missing = (not assets.Icon) or (not assets.Background) or (not assets.Orbit)
        if missing then
            task.delay(1, function()
                if currentModel == model then
                    applyModel(model)
                end
            end)
        end

        -- 2) Atualiza THEME PRIMEIRO
        THEME.Accent     = newPalette.Accent
        THEME.Background = newPalette.Background
        THEME.Secondary  = newPalette.Secondary
        THEME.Tertiary   = newPalette.Tertiary
        THEME.Stroke     = newPalette.Stroke
        currentPalette = newPalette

        -- 3) Recolor via mapa old -> new (elementos que ainda usam cor antiga)
        local replacements = {}
        for key, oldColor in pairs(oldPalette) do
            local newColor = newPalette[key]
            if newColor then
                replacements[oldColor] = newColor
            end
        end

        local function recolor(instance)
            for _, property in ipairs({
                "BackgroundColor3", "TextColor3", "ImageColor3",
                "ScrollBarImageColor3", "Color"
            }) do
                local ok, value = pcall(function() return instance[property] end)
                if ok and typeof(value) == "Color3" then
                    local target = replacements[value]
                    if target then
                        pcall(function() instance[property] = target end)
                    end
                end
            end
        end

        for _, descendant in ipairs(Main:GetDescendants()) do
            if descendant ~= MainOutline then
                recolor(descendant)
            end
        end
        recolor(Main)

        -- 4) Reaplica TODOS os bindings dinâmicos (garante que elementos
        --    que usam THEME.Accent/Tertiary/etc sejam atualizados AGORA)
        applyAllColorBindings()

        -- 5) Outline da janela
        if MainOutline then
            MainOutline.Color = newPalette.Accent
            MainOutline.Thickness = 2
        end

        -- 6) Stroke do dropdown
        if ModelDropdownStroke then
            ModelDropdownStroke.Color = newPalette.Stroke
        end

        -- 7) Reaplica cores dos botões da topbar (respeitando hover)
        for _, btn in ipairs(TopButtons) do
            if btn and btn.Parent then
                local refresh = btn:GetAttribute("RefreshBg")
                if typeof(refresh) == "function" then
                    refresh()
                else
                    local hovering = btn:GetAttribute("Hovering") == true
                    btn.BackgroundColor3 = hovering and THEME.Accent or THEME.Tertiary
                end
            end
        end

        -- 8) Dropdown de modelos
        for _, item in ipairs(modelItems) do
            item.BackgroundColor3 = THEME.Secondary
            item.TextColor3 = THEME.Text
            item.BackgroundTransparency = (item.Name == model) and 0 or 1
        end
    end

    for _, modelName in ipairs({"Isonash", "Malfoid"}) do
        local item = new("TextButton", {
            Parent = ModelDropdown,
            Name = modelName,
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = THEME.Secondary,
            BackgroundTransparency = modelName == currentModel and 0 or 1,
            BorderSizePixel = 0,
            Font = CONFIG.Font,
            Text = "  " .. modelName,
            TextColor3 = THEME.Text,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ZIndex = 31,
        })
        corner(item, 6)
        bindColor(item, { BackgroundColor3 = "Secondary", TextColor3 = "Text" })
        table.insert(modelItems, item)
        item.MouseButton1Click:Connect(function()
            applyModel(modelName)
            ModelDropdown.Visible = false
            tween(ModelDropdown, 0.15, {Size = UDim2.fromOffset(142, 0)})
        end)
    end

    ModelBtn.MouseButton1Click:Connect(function()
        local opening = not ModelDropdown.Visible
        ModelDropdown.Visible = opening
        tween(ModelDropdown, 0.18, {
            Size = UDim2.fromOffset(142, opening and 82 or 0)
        })
    end)

    --==============================================
    -- PAINEL DE PESQUISA
    --==============================================
    local SearchPanel = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, 48),
        BackgroundColor3 = THEME.Secondary,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 8,
    })
    corner(SearchPanel, 0)
    bindColor(SearchPanel, { BackgroundColor3 = "Secondary" })

    local SearchBox = new("TextBox", {
        Parent = SearchPanel,
        Size = UDim2.new(1, -72, 0, 42),
        Position = UDim2.fromOffset(14, 9),
        BackgroundColor3 = THEME.Tertiary,
        BorderSizePixel = 0,
        Font = CONFIG.Font,
        PlaceholderText = "Search functions...",
        PlaceholderColor3 = THEME.SubText,
        Text = "",
        TextColor3 = THEME.Text,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 9,
    })
    corner(SearchBox, 8); padding(SearchBox, 9)
    bindColor(SearchBox, {
        BackgroundColor3 = "Tertiary",
        TextColor3 = "Text",
        PlaceholderColor3 = "SubText",
    })

    local SearchClose = new("TextButton", {
        Parent = SearchPanel,
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(1, -42, 0, 15),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = CONFIG.FontBold,
        Text = "✕",
        TextColor3 = THEME.SubText,
        TextSize = 19,
        AutoButtonColor = false,
        ZIndex = 9,
    })
    bindColor(SearchClose, { TextColor3 = "SubText" })

    --==============================================
    -- SIDEBAR / CONTAINER
    --==============================================
    local SIDEBAR_W = 195
    local Sidebar = new("ScrollingFrame", {
        Parent = Main,
        Size = UDim2.new(0, SIDEBAR_W, 1, -48),
        Position = UDim2.fromOffset(0, 48),
        BackgroundColor3 = THEME.Secondary,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    })
    padding(Sidebar, 9)
    bindColor(Sidebar, {
        BackgroundColor3 = "Secondary",
        ScrollBarImageColor3 = "Accent",
    })
    new("UIListLayout", { Parent = Sidebar, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })

    local Container = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, -SIDEBAR_W, 1, -48),
        Position = UDim2.fromOffset(SIDEBAR_W, 48),
        BackgroundTransparency = 1,
        ZIndex = 0,
    })

    if CONFIG.BackgroundImage then
        BackgroundImageLabel = new("ImageLabel", {
            Parent = Container,
            Size = UDim2.fromOffset(750, 450),
            Position = UDim2.new(0.5, 0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Image = CONFIG.BackgroundImage,
            ImageTransparency = 0.7,
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = 10,
            Active = false,
        })
    end

    -- Aplica modelo salvo (deferido)
    task.defer(function()
        if currentModel ~= "Isonash" then
            applyModel(currentModel)
        end
    end)

    --==============================================
    -- TOGGLE VISIBILIDADE
    --==============================================
    local Open = true
    local function toggleUI()
        Open = not Open
        local targetSize = Open and UDim2.fromOffset(CONFIG.Width, CONFIG.Height) or UDim2.fromOffset(0, 0)
        local targetPos = UDim2.fromScale(0.5, 0.5)
        if Open then
            Main.Visible = true
            tween(Main, 0.25, { Size = targetSize, Position = targetPos })
        else
            tween(Main, 0.25, { Size = targetSize, Position = targetPos })
            task.delay(0.26, function()
                if not Open then Main.Visible = false end
            end)
        end
    end
    CloseBtn.MouseButton1Click:Connect(toggleUI)

    --==============================================
    -- DRAG
    --==============================================
    do
        local pressPos, dragging = nil, false
        ToggleButton.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                pressPos = input.Position; dragging = false
            end
        end)
        ToggleButton.InputChanged:Connect(function(input)
            if pressPos and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
                if (input.Position - pressPos).Magnitude > 10 then dragging = true end
            end
        end)
        ToggleButton.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                if not dragging then toggleUI() end
                pressPos, dragging = nil, false
            end
        end)
    end

    do
        local dragging, dragStart, startPos
        Topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragStart = input.Position; startPos = Main.Position
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                Main.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    --==============================================
    -- ABAS
    --==============================================
    local Tabs = {}

    local function adjustPageOffsets(offset)
        Sidebar.Position = UDim2.fromOffset(0, 48 + offset)
        Sidebar.Size = UDim2.new(0, SIDEBAR_W, 1, -48 - offset)
        Container.Position = UDim2.fromOffset(SIDEBAR_W, 48 + offset)
        Container.Size = UDim2.new(1, -SIDEBAR_W, 1, -48 - offset)
        for _, t in ipairs(Tabs) do
            t.page.Position = UDim2.fromOffset(0, 0)
            t.page.Size = UDim2.fromScale(1, 1)
        end
    end

    local function applySearchFilter(query)
        query = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        local activePage
        for _, t in ipairs(Tabs) do
            if t.page.Visible then activePage = t.page; break end
        end
        if not activePage then return end
        for _, child in ipairs(activePage:GetChildren()) do
            if child:IsA("GuiObject")
                and not child:IsA("UIListLayout")
                and not child:IsA("UIPadding")
                and not child:IsA("UICorner")
                and not child:IsA("UIStroke") then
                local matchText = ""
                if child:IsA("TextLabel") or child:IsA("TextButton") then
                    matchText = child.Text or ""
                elseif child:IsA("Frame") then
                    local label = child:FindFirstChildOfClass("TextLabel")
                        or child:FindFirstChildOfClass("TextButton")
                    if label then matchText = label.Text or "" end
                    if matchText == "" then
                        local box = child:FindFirstChildOfClass("TextBox")
                        if box then matchText = box.Text or "" end
                    end
                end
                if query == "" then
                    child.Visible = true
                else
                    child.Visible = matchText:lower():find(query, 1, true) ~= nil
                end
            end
        end
    end

    local SearchOpen = false
    local SEARCH_HEIGHT = 60

    local function openSearch()
        if SearchOpen then return end
        SearchOpen = true
        SearchPanel.Visible = true
        tween(SearchPanel, 0.2, { Size = UDim2.new(1, 0, 0, SEARCH_HEIGHT) })
        adjustPageOffsets(SEARCH_HEIGHT)
        SearchBox:CaptureFocus()
    end
    local function closeSearch()
        if not SearchOpen then return end
        SearchOpen = false
        tween(SearchPanel, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
        adjustPageOffsets(0)
        task.delay(0.21, function()
            if not SearchOpen then
                SearchPanel.Visible = false
                SearchBox.Text = ""
                applySearchFilter("")
            end
        end)
    end
    SearchBtn.MouseButton1Click:Connect(function()
        if SearchOpen then closeSearch() else openSearch() end
    end)
    SearchClose.MouseButton1Click:Connect(closeSearch)
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        applySearchFilter(SearchBox.Text)
    end)
    SearchBox.FocusLost:Connect(function()
        if SearchBox.Text == "" then applySearchFilter("") end
    end)

    --==============================================
    -- CRIAÇÃO DE ABAS
    --==============================================
    local function CreateTab(name)
        local button = new("TextButton", {
            Parent = Sidebar,
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = THEME.Tertiary,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Font = CONFIG.Font,
            Text = "  " .. name,
            TextColor3 = THEME.SubText,
            TextSize = 19,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
        })
        corner(button, 8)
        bindColor(button, { BackgroundColor3 = "Tertiary" })

        local page = new("ScrollingFrame", {
            Parent = Container,
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = THEME.Accent,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        })
        padding(page, 15)
        bindColor(page, { ScrollBarImageColor3 = "Accent" })
        new("UIListLayout", { Parent = page, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder })

        button.MouseButton1Click:Connect(function()
            for _, t in ipairs(Tabs) do
                t.page.Visible = false
                tween(t.button, 0.15, { BackgroundTransparency = 1, TextColor3 = THEME.SubText })
            end
            page.Visible = true
            tween(button, 0.15, { BackgroundTransparency = 0, TextColor3 = THEME.Text })
            if SearchOpen and SearchBox.Text ~= "" then applySearchFilter(SearchBox.Text) end
        end)

        if #Tabs == 0 then
            page.Visible = true
            button.BackgroundTransparency = 0
            button.TextColor3 = THEME.Text
        end

        table.insert(Tabs, { button = button, page = page })

        local API = {}

        function API.AddSection(title)
            local section = new("Frame", { Parent = page, Size = UDim2.new(1, 0, 0, 33), BackgroundTransparency = 1 })
            local lbl = new("TextLabel", {
                Parent = section, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                Font = CONFIG.FontBold, Text = string.upper(title),
                TextColor3 = THEME.Accent, TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            bindColor(lbl, { TextColor3 = "Accent" })
        end

        function API.AddChannel(title)
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 42),
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8)
            bindColor(frame, { BackgroundColor3 = "Secondary" })
            local bar = new("Frame", {
                Parent = frame, Size = UDim2.new(0, 4, 1, -15),
                Position = UDim2.new(0, 9, 0, 7),
                BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
            })
            bindColor(bar, { BackgroundColor3 = "Accent" })
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1,
                Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(24, 0),
                Font = CONFIG.FontBold, Text = title, TextColor3 = THEME.Text,
                TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
            })
            bindColor(lbl, { TextColor3 = "Text" })
        end

        function API.AddParagraph(title, desc)
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8); padding(frame, 15)
            bindColor(frame, { BackgroundColor3 = "Secondary" })
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            if title and title ~= "" then
                local t = new("TextLabel", {
                    Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
                    Font = CONFIG.FontBold, Text = title, TextColor3 = THEME.Text,
                    TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
                })
                bindColor(t, { TextColor3 = "Text" })
            end
            local d = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                Font = CONFIG.Font, Text = desc or "", TextColor3 = THEME.SubText,
                TextSize = 18, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            })
            bindColor(d, { TextColor3 = "SubText" })
        end

        function API.AddButton(text, callback)
            local btn = new("TextButton", {
                Parent = page, Size = UDim2.new(1, 0, 0, 45),
                BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
                Font = CONFIG.FontBold, Text = text,
                TextColor3 = Color3.new(1, 1, 1), TextSize = 19,
                AutoButtonColor = false,
            })
            corner(btn, 8)
            bindColor(btn, { BackgroundColor3 = "Accent" })
            btn.MouseEnter:Connect(function()
                tween(btn, 0.15, { BackgroundColor3 = THEME.Accent:Lerp(Color3.new(1,1,1), 0.15) })
            end)
            btn.MouseLeave:Connect(function()
                tween(btn, 0.15, { BackgroundColor3 = THEME.Accent })
            end)
            btn.MouseButton1Click:Connect(function()
                if callback then task.spawn(callback) end
            end)
            return btn
        end

        function API.AddToggle(text, default, callback)
            local configKey = "Toggle_" .. tostring(text)
            local fallbackState = type(default) == "boolean" and default or false
            local savedState = SavedConfig[configKey]
            local state = type(savedState) == "boolean" and savedState or fallbackState
            if savedState == false then state = false end
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 45),
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8); padding(frame, 12)
            bindColor(frame, { BackgroundColor3 = "Secondary" })
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1,
                Size = UDim2.new(1, -90, 1, 0),
                Font = CONFIG.Font, Text = text, TextColor3 = THEME.Text,
                TextSize = 19,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            bindColor(lbl, { TextColor3 = "Text" })
            local switch = new("TextButton", {
                Parent = frame, Size = UDim2.fromOffset(60, 30),
                Position = UDim2.new(1, -60, 0.5, -15),
                BackgroundColor3 = state and THEME.Accent or THEME.Tertiary,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false,
            })
            corner(switch, 15)
            -- Registra binding dinâmico: a cor do switch depende do estado
            registerRecolor(function()
                switch.BackgroundColor3 = state and THEME.Accent or THEME.Tertiary
            end)
            local knob = new("Frame", {
                Parent = switch, Size = UDim2.fromOffset(21, 21),
                Position = state and UDim2.new(1, -25, 0.5, -10) or UDim2.fromOffset(5, 5),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            })
            corner(knob, 11)

            RuntimeConfig[configKey] = state
            ControlRegistry[configKey] = function(newValue)
                if type(newValue) ~= "boolean" then return end
                state = newValue
                switch.BackgroundColor3 = state and THEME.Accent or THEME.Tertiary
                knob.Position = state and UDim2.new(1, -25, 0.5, -10) or UDim2.fromOffset(5, 5)
                if callback then pcall(callback, state) end
            end

            switch.MouseButton1Click:Connect(function()
                state = not state
                tween(switch, 0.15, {
                    BackgroundColor3 = state and THEME.Accent or THEME.Tertiary
                })
                tween(knob, 0.15, {
                    Position = state and UDim2.new(1, -25, 0.5, -10) or UDim2.fromOffset(5, 5)
                })
                saveValue(configKey, state)
                if callback then pcall(callback, state) end
            end)

            local validAutoLoadProfile = ProfileData.AutoLoad
                and ProfileData.LastSelected ~= ""
                and type(ProfileData.Profiles[ProfileData.LastSelected]) == "table"

            if CONFIG.loadSaveConfig and not validAutoLoadProfile
                and SavedConfig[configKey] ~= nil and callback then
                local initialState = state
                task.defer(function()
                    if state == initialState then pcall(callback, initialState) end
                end)
            end
        end

        function API.AddInput(text, placeholder, callback)
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 75),
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8); padding(frame, 12)
            bindColor(frame, { BackgroundColor3 = "Secondary" })
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 21),
                Font = CONFIG.FontBold, Text = text, TextColor3 = THEME.Text,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
            })
            bindColor(lbl, { TextColor3 = "Text" })
            local configKey = "Input_" .. tostring(text)
            local box = new("TextBox", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 39),
                BackgroundColor3 = THEME.Tertiary, BorderSizePixel = 0,
                Font = CONFIG.Font, PlaceholderText = placeholder or "Digite...",
                PlaceholderColor3 = THEME.SubText, Text = tostring(getSaved(configKey, "")),
                TextColor3 = THEME.Text, TextSize = 19,
                TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
            })
            corner(box, 8); padding(box, 9)
            bindColor(box, {
                BackgroundColor3 = "Tertiary",
                TextColor3 = "Text",
                PlaceholderColor3 = "SubText",
            })

            RuntimeConfig[configKey] = box.Text
            ControlRegistry[configKey] = function(newValue)
                box.Text = tostring(newValue or "")
                if callback then callback(box.Text) end
            end
            box.FocusLost:Connect(function()
                saveValue(configKey, box.Text)
                if callback then callback(box.Text) end
            end)
            if CONFIG.loadSaveConfig and SavedConfig[configKey] ~= nil and callback then
                task.defer(callback, box.Text)
            end
            return box
        end

        function API.AddSlider(text, min, max, default, callback)
            min, max = min or 0, max or 100
            local configKey = "Slider_" .. tostring(text)
            local value = tonumber(getSaved(configKey, default or min)) or (default or min)
            value = math.clamp(value, min, max)
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 72),
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8); padding(frame, 12)
            bindColor(frame, { BackgroundColor3 = "Secondary" })
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder })
            local header = new("Frame", { Parent = frame, Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1 })
            local lbl = new("TextLabel", {
                Parent = header, BackgroundTransparency = 1, Size = UDim2.new(0.6, 0, 1, 0),
                Font = CONFIG.FontBold, Text = text, TextColor3 = THEME.Text,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
            })
            bindColor(lbl, { TextColor3 = "Text" })
            local valueLbl = new("TextLabel", {
                Parent = header, BackgroundTransparency = 1, Size = UDim2.new(0.4, 0, 1, 0),
                Position = UDim2.new(0.6, 0, 0, 0), Font = CONFIG.Font,
                Text = tostring(value), TextColor3 = THEME.Accent,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Right,
            })
            bindColor(valueLbl, { TextColor3 = "Accent" })
            local bar = new("Frame", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 12),
                BackgroundColor3 = THEME.Tertiary, BorderSizePixel = 0,
            })
            corner(bar, 6)
            bindColor(bar, { BackgroundColor3 = "Tertiary" })
            local fill = new("Frame", {
                Parent = bar, Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
            })
            corner(fill, 6)
            bindColor(fill, { BackgroundColor3 = "Accent" })

            RuntimeConfig[configKey] = value
            ControlRegistry[configKey] = function(newValue)
                value = math.clamp(tonumber(newValue) or min, min, max)
                local rel = (max == min) and 0 or ((value - min) / (max - min))
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valueLbl.Text = tostring(value)
                if callback then callback(value) end
            end

            local dragging = false
            local function update(x)
                local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                value = math.floor(min + (max - min) * rel + 0.5)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valueLbl.Text = tostring(value)
                saveValue(configKey, value)
                if callback then callback(value) end
            end
            bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true; update(input.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                    update(input.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            if CONFIG.loadSaveConfig and SavedConfig[configKey] ~= nil and callback then
                task.defer(callback, value)
            end
        end

        function API.AddDropdown(text, options, default, callback)
            options = options or {}
            local configKey = "Dropdown_" .. tostring(text)
            local selected = getSaved(configKey, default or options[1])
            local open = false
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 78),
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
                ClipsDescendants = false, ZIndex = 2,
            })
            corner(frame, 8); padding(frame, 12)
            bindColor(frame, { BackgroundColor3 = "Secondary" })
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 21),
                Font = CONFIG.FontBold, Text = text, TextColor3 = THEME.Text,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
            })
            bindColor(lbl, { TextColor3 = "Text" })
            local selector = new("TextButton", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 39),
                BackgroundColor3 = THEME.Tertiary, BorderSizePixel = 0,
                Font = CONFIG.Font, Text = "  " .. tostring(selected),
                TextColor3 = THEME.Text, TextSize = 19,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false, ZIndex = 2,
            })
            corner(selector, 8)
            bindColor(selector, { BackgroundColor3 = "Tertiary", TextColor3 = "Text" })

            RuntimeConfig[configKey] = selected
            ControlRegistry[configKey] = function(newValue)
                selected = newValue
                selector.Text = "  " .. tostring(selected)
                if callback then callback(selected) end
            end

            local arrow = new("TextLabel", {
                Parent = selector, BackgroundTransparency = 1,
                Size = UDim2.fromOffset(30, 39), Position = UDim2.new(1, -36, 0, 0),
                Font = CONFIG.FontBold, Text = "▼",
                TextColor3 = THEME.Accent, TextSize = 15,
            })
            bindColor(arrow, { TextColor3 = "Accent" })
            local list = new("Frame", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 0),
                Position = UDim2.new(0, 0, 1, 6),
                BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
                Visible = false, ZIndex = 10, ClipsDescendants = true,
            })
            corner(list, 8); stroke(list, THEME.Stroke); padding(list, 6)
            bindColor(list, { BackgroundColor3 = "Background" })
            new("UIListLayout", { Parent = list, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })
            for _, opt in ipairs(options) do
                local item = new("TextButton", {
                    Parent = list, Size = UDim2.new(1, 0, 0, 36),
                    BackgroundColor3 = THEME.Secondary,
                    BackgroundTransparency = opt == selected and 0 or 1,
                    BorderSizePixel = 0, Font = CONFIG.Font,
                    Text = "  " .. tostring(opt), TextColor3 = THEME.Text,
                    TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false, ZIndex = 11,
                })
                corner(item, 6)
                bindColor(item, { BackgroundColor3 = "Secondary", TextColor3 = "Text" })
                item.MouseEnter:Connect(function()
                    tween(item, 0.1, { BackgroundTransparency = 0 })
                end)
                item.MouseLeave:Connect(function()
                    if opt ~= selected then
                        tween(item, 0.1, { BackgroundTransparency = 1 })
                    end
                end)
                item.MouseButton1Click:Connect(function()
                    selected = opt
                    selector.Text = "  " .. tostring(selected)
                    open = false
                    tween(list, 0.15, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.15, function() list.Visible = false end)
                    frame.Size = UDim2.new(1, 0, 0, 78)
                    saveValue(configKey, selected)
                    if callback then callback(selected) end
                end)
            end
            selector.MouseButton1Click:Connect(function()
                open = not open
                if open then
                    list.Visible = true
                    local target = math.min(#options * 39 + 12, 225)
                    tween(list, 0.2, { Size = UDim2.new(1, 0, 0, target) })
                    frame.Size = UDim2.new(1, 0, 0, 78 + target)
                else
                    tween(list, 0.15, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.15, function() list.Visible = false end)
                    frame.Size = UDim2.new(1, 0, 0, 78)
                end
            end)
            if CONFIG.loadSaveConfig and SavedConfig[configKey] ~= nil and callback then
                task.defer(callback, selected)
            end
        end

        return API
    end

    --==============================================
    -- ABA DE CONFIGURAÇÕES / PERFIS
    --==============================================
    local SettingsAPI = CreateTab("Settings")
    local SettingsTab = Tabs[#Tabs]
    SettingsTab.button.Visible = false

    local ProfileNameBox = SettingsAPI.AddInput("Configuration Name", "Enter a configuration name...", nil)

    local selectedProfile = ProfileData.LastSelected
    local ProfileSelectorFrame = new("Frame", {
        Parent = SettingsTab.page,
        Size = UDim2.new(1, 0, 0, 78),
        BackgroundColor3 = THEME.Secondary,
        BorderSizePixel = 0,
        ZIndex = 20,
    })
    corner(ProfileSelectorFrame, 8); padding(ProfileSelectorFrame, 12)
    bindColor(ProfileSelectorFrame, { BackgroundColor3 = "Secondary" })

    local cfgLbl = new("TextLabel", {
        Parent = ProfileSelectorFrame,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 21),
        Font = CONFIG.FontBold,
        Text = "Configuration",
        TextColor3 = THEME.Text,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 21,
    })
    bindColor(cfgLbl, { TextColor3 = "Text" })

    local ProfileSelector = new("TextButton", {
        Parent = ProfileSelectorFrame,
        Size = UDim2.new(1, 0, 0, 39),
        Position = UDim2.fromOffset(0, 27),
        BackgroundColor3 = THEME.Tertiary,
        BorderSizePixel = 0,
        Font = CONFIG.Font,
        Text = "  " .. (selectedProfile ~= "" and selectedProfile or "No configuration"),
        TextColor3 = THEME.Text,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        ZIndex = 21,
    })
    corner(ProfileSelector, 8)
    bindColor(ProfileSelector, { BackgroundColor3 = "Tertiary", TextColor3 = "Text" })

    local ProfileList = new("Frame", {
        Parent = ProfileSelectorFrame,
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 1, 33),
        BackgroundColor3 = THEME.Background,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 30,
        ClipsDescendants = true,
    })
    corner(ProfileList, 8); stroke(ProfileList, THEME.Stroke); padding(ProfileList, 6)
    bindColor(ProfileList, { BackgroundColor3 = "Background" })
    new("UIListLayout", {
        Parent = ProfileList,
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    local function refreshProfileList()
        for _, child in ipairs(ProfileList:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        local names = {}
        for name in pairs(ProfileData.Profiles) do table.insert(names, name) end
        table.sort(names)
        for _, name in ipairs(names) do
            local item = new("TextButton", {
                Parent = ProfileList,
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = THEME.Secondary,
                BackgroundTransparency = name == selectedProfile and 0 or 1,
                BorderSizePixel = 0,
                Font = CONFIG.Font,
                Text = "  " .. name,
                TextColor3 = THEME.Text,
                TextSize = 18,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                ZIndex = 31,
            })
            corner(item, 6)
            bindColor(item, { BackgroundColor3 = "Secondary", TextColor3 = "Text" })
            item.MouseButton1Click:Connect(function()
                selectedProfile = name
                ProfileSelector.Text = "  " .. name
                ProfileList.Visible = false
                ProfileList.Size = UDim2.new(1, 0, 0, 0)
                ProfileSelectorFrame.Size = UDim2.new(1, 0, 0, 78)
                refreshProfileList()
            end)
        end
    end

    refreshProfileList()

    ProfileSelector.MouseButton1Click:Connect(function()
        if ProfileList.Visible then
            tween(ProfileList, 0.15, { Size = UDim2.new(1, 0, 0, 0) })
            task.delay(0.15, function() ProfileList.Visible = false end)
            ProfileSelectorFrame.Size = UDim2.new(1, 0, 0, 78)
            return
        end
        local count = 0
        for _ in pairs(ProfileData.Profiles) do count += 1 end
        local target = math.min(count * 39 + 12, 225)
        ProfileList.Visible = true
        tween(ProfileList, 0.2, { Size = UDim2.new(1, 0, 0, target) })
        ProfileSelectorFrame.Size = UDim2.new(1, 0, 0, 78 + target)
    end)

    SettingsAPI.AddButton("Create Configuration", function()
        local name = ProfileNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then return end
        ProfileData.Profiles[name] = cloneConfig(RuntimeConfig)
        selectedProfile = name
        ProfileData.LastSelected = name
        saveProfiles()
        ProfileSelector.Text = "  " .. name
        ProfileNameBox.Text = ""
        refreshProfileList()
    end)

    local AutoLoadButton
    AutoLoadButton = SettingsAPI.AddButton(
        ProfileData.AutoLoad and "Auto Load: ON" or "Auto Load: OFF",
        function()
            if selectedProfile == "" then return end
            ProfileData.AutoLoad = not ProfileData.AutoLoad
            ProfileData.LastSelected = selectedProfile
            saveProfiles()
            AutoLoadButton.Text = ProfileData.AutoLoad and "Auto Load: ON" or "Auto Load: OFF"
            if ProfileData.AutoLoad then applyProfile(selectedProfile) end
        end
    )

    SettingsAPI.AddButton("Disable All Settings", function()
        ApplyingProfile = true
        for key, setter in pairs(ControlRegistry) do
            if string.sub(key, 1, 7) == "Toggle_" then
                setter(false)
                RuntimeConfig[key] = false
            end
        end
        ApplyingProfile = false
        if CONFIG.loadSaveConfig then
            saveConfig(ConfigFileName, RuntimeConfig)
        end
    end)

    SettingsAPI.AddButton("Delete Configuration", function()
        if selectedProfile == "" or not ProfileData.Profiles[selectedProfile] then return end
        ProfileData.Profiles[selectedProfile] = nil
        selectedProfile = ""
        ProfileData.LastSelected = ""
        ProfileData.AutoLoad = false
        saveProfiles()
        AutoLoadButton.Text = "Auto Load: OFF"
        ProfileSelector.Text = "  No configuration"
        refreshProfileList()
    end)

    if ProfileData.AutoLoad and selectedProfile ~= "" and ProfileData.Profiles[selectedProfile] then
        local delay = tonumber(CONFIG.AutoLoadDelay) or 3
        task.delay(delay, function()
            if ProfileData.AutoLoad
                and selectedProfile ~= ""
                and ProfileData.Profiles[selectedProfile] then
                applyProfile(selectedProfile)
            end
        end)
    end

    SettingsBtn.MouseButton1Click:Connect(function()
        for _, t in ipairs(Tabs) do
            t.page.Visible = false
            tween(t.button, 0.15, { BackgroundTransparency = 1, TextColor3 = THEME.SubText })
        end
        SettingsTab.page.Visible = true
        if SearchOpen and SearchBox.Text ~= "" then applySearchFilter(SearchBox.Text) end
    end)

    return {
        CreateTab = CreateTab,
        Toggle = toggleUI,
        ScreenGui = ScreenGui,
        Main = Main,
        ToggleButton = ToggleButton,
        ConfigFileName = ConfigFileName,
        ProfileFileName = ProfileFileName,
        SaveConfig = function() return saveConfig(ConfigFileName, RuntimeConfig) end,
        LoadConfig = function()
            SavedConfig = loadSavedConfig(ConfigFileName)
            for key, value in pairs(SavedConfig) do
                RuntimeConfig[key] = value
                local setter = ControlRegistry[key]
                if setter then setter(value) end
            end
            return SavedConfig
        end,
        CreateConfig = function(name)
            name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if name == "" then return false end
            ProfileData.Profiles[name] = cloneConfig(RuntimeConfig)
            ProfileData.LastSelected = name
            return saveProfiles()
        end,
        LoadNamedConfig = function(name) return applyProfile(tostring(name or "")) end,
        DeleteConfig = function(name)
            name = tostring(name or "")
            if not ProfileData.Profiles[name] then return false end
            ProfileData.Profiles[name] = nil
            if ProfileData.LastSelected == name then ProfileData.LastSelected = "" end
            return saveProfiles()
        end,
        GetConfigs = function()
            local names = {}
            for name in pairs(ProfileData.Profiles) do table.insert(names, name) end
            table.sort(names)
            return names
        end,
    }
end

return Build