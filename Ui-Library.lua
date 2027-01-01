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
    IconImage = nil,
    BackgroundImage = nil,
    OrbitImage = nil,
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
-- MODELOS
--==============================================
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
    ["Chun-Li"] = {
        Icon = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Chun-Li1.png",
        Background = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Chun-Li2.png",
        Orbit = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Chun-Li3.png",
    },
    Astolfo = {
        Icon = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Astolfo1.png",
        Background = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Astolfo2.png",
        Orbit = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Astolfo3.png",
    },
    Tomoko = {
        Icon = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Tomoko1.png",
        Background = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Tomoko2.png",
        Orbit = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Tomoko3.png",
    },
    YoRHa = {
        Icon = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Yorha1.png",
        Background = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Yorha2.png",
        Orbit = "https://raw.githubusercontent.com/SpooferedGuy/UI-Library-Spoof/main/Yorha3.png",
    },
}

-- Accent por modelo (usado pelos modelos "só accent")
local MODEL_ACCENT = {
    Isonash = Color3.fromRGB(220, 50, 50),
    Malfoid = Color3.fromRGB(35, 190, 85),
    ["Chun-Li"] = Color3.fromRGB(35, 120, 220),
    Astolfo = Color3.fromRGB(255, 105, 180),
    Tomoko = Color3.fromRGB(0, 0, 0),
    YoRHa = Color3.fromRGB(255, 255, 255),
}

-- Overrides de paleta completa (Tomoko, YoRHa)
local MODEL_PALETTE_OVERRIDES = {
    Tomoko = {
        Background = Color3.fromRGB(0, 0, 0),
        Secondary  = Color3.fromRGB(0, 0, 0),
        Tertiary   = Color3.fromRGB(20, 20, 20),
        Accent     = Color3.fromRGB(0, 0, 0),
        Text       = Color3.fromRGB(190, 190, 190),
        SubText    = Color3.fromRGB(140, 140, 140),
        Stroke     = Color3.fromRGB(0, 0, 0),
    },
    YoRHa = {
        Background = Color3.fromRGB(255, 255, 255),
        Secondary  = Color3.fromRGB(255, 255, 255),
        Tertiary   = Color3.fromRGB(230, 230, 230),
        Accent     = Color3.fromRGB(255, 255, 255),
        Text       = Color3.fromRGB(0, 0, 0),
        SubText    = Color3.fromRGB(70, 70, 70),
        Stroke     = Color3.fromRGB(0, 0, 0),
    },
}

local MODEL_ORDER = { "Isonash", "Malfoid", "Chun-Li", "Astolfo", "Tomoko", "YoRHa" }

local BASE_THEME = {
    Background = Color3.fromRGB(25, 25, 30),
    Secondary  = Color3.fromRGB(35, 35, 42),
    Tertiary   = Color3.fromRGB(45, 45, 55),
    Text       = Color3.fromRGB(240, 240, 245),
    SubText    = Color3.fromRGB(160, 160, 170),
    Stroke     = Color3.fromRGB(60, 60, 70),
}

--==============================================
-- PERSISTÊNCIA ROBUSTA DO MODELO SELECIONADO
--==============================================
local MODEL_FILE = LIBRARY_FOLDER .. "/selected_model.txt"
local SELECTED_MODEL = "Isonash"

local function persistSelectedModel(model)
    if type(writefile) ~= "function" then return false end
    ensureFolder()
    local ok = pcall(writefile, MODEL_FILE, tostring(model))
    return ok
end

do
    local loaded = nil
    if type(readfile) == "function" and type(isfile) == "function" then
        local ok, savedModel = pcall(function()
            if isfile(MODEL_FILE) then return readfile(MODEL_FILE) end
        end)
        if ok and type(savedModel) == "string" then
            savedModel = savedModel:gsub("^%s+", ""):gsub("%s+$", "")
            if MODEL_ASSETS[savedModel] ~= nil then
                loaded = savedModel
            end
        end
    end

    if loaded then
        SELECTED_MODEL = loaded
    else
        SELECTED_MODEL = "Isonash"
        persistSelectedModel(SELECTED_MODEL)
    end
end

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

--==============================================
-- UTILITÁRIOS DE ARQUIVO
--==============================================
local function removeFile(path)
    if type(delfile) == "function" and type(isfile) == "function" then
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            pcall(delfile, path)
        end
    end
end

local function fileExists(path)
    if type(isfile) ~= "function" then return false end
    local ok, exists = pcall(isfile, path)
    return ok and exists
end

--==============================================
-- CACHE-BUSTING DE ASSETS
--==============================================
local ASSET_STATE_FILE = LIBRARY_FOLDER .. "/model_asset_state.txt"
local currentNonce = nil
local currentDiskModel = nil
-- [FIX] Flag para o Build esperar o retry do loadInitialAssets terminar
local initialAssetsPending = false

local function makeNonce()
    return tostring(os.time()) .. "_" .. tostring(math.random(100000, 999999))
end

local function assetPath(kind, nonce)
    local fileName = string.lower(kind) .. "_" .. nonce .. ".png"
    return LIBRARY_FOLDER .. "/" .. fileName
end

local function readAssetState()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return nil, nil
    end
    local ok, content = pcall(function()
        if isfile(ASSET_STATE_FILE) then return readfile(ASSET_STATE_FILE) end
    end)
    if not ok or type(content) ~= "string" or content == "" then
        return nil, nil
    end
    local model, nonce = content:match("^([^|]+)|(.+)$")
    if not model or not nonce then return nil, nil end
    model = model:gsub("^%s+", ""):gsub("%s+$", "")
    nonce = nonce:gsub("^%s+", ""):gsub("%s+$", "")
    return model, nonce
end

local function writeAssetState(model, nonce)
    if type(writefile) ~= "function" then return end
    ensureFolder()
    pcall(writefile, ASSET_STATE_FILE, tostring(model) .. "|" .. tostring(nonce))
end

local function deleteAssetsForNonce(nonce)
    if not nonce or nonce == "" then return end
    for _, kind in ipairs({"Icon", "Background", "Orbit"}) do
        removeFile(assetPath(kind, nonce))
    end
end

local function hasAssetsOnDisk(model, nonce)
    if not model or not nonce then return false end
    for _, kind in ipairs({"Icon", "Background", "Orbit"}) do
        if not fileExists(assetPath(kind, nonce)) then
            return false
        end
    end
    return true
end

-- [FIX] Retry curto no getcustomasset (pode falhar na 1ª chamada após writefile)
local function readAssetsFromDisk(nonce)
    if not nonce then return nil end
    if type(getcustomasset) ~= "function" then return nil end
    local out = {}
    for _, kind in ipairs({"Icon", "Background", "Orbit"}) do
        local path = assetPath(kind, nonce)
        if not fileExists(path) then return nil end
        local ok, asset = false, nil
        for attempt = 1, 3 do
            ok, asset = pcall(getcustomasset, path)
            if ok and asset then break end
            task.wait(0.1 * attempt)
        end
        if not ok or not asset then return nil end
        out[kind] = asset
    end
    return out
end

local function downloadAssetsForModel(model)
    local assets = MODEL_ASSETS[model]
    if not assets then return nil end

    local nonce = makeNonce()
    local result = { nonce = nonce }
    local allOk = true

    for _, kind in ipairs({"Icon", "Background", "Orbit"}) do
        local url = assets[kind]
        local path = assetPath(kind, nonce)

        local ok, asset = pcall(function()
            local dados = game:HttpGet(toRawGithubUrl(url))
            if type(dados) ~= "string" or #dados == 0 then
                error("Download vazio")
            end
            if dados:sub(1, 1) == "<" then
                error("Não é imagem (HTML)")
            end
            ensureFolder()
            writefile(path, dados)
            -- [FIX] getcustomasset com retry curto
            local asset2 = nil
            for attempt = 1, 3 do
                local ok2, a2 = pcall(getcustomasset, path)
                if ok2 and a2 then asset2 = a2; break end
                task.wait(0.1 * attempt)
            end
            if not asset2 then error("getcustomasset falhou") end
            return asset2
        end)

        if ok and asset then
            result[kind] = asset
        else
            allOk = false
        end
    end

    if not allOk then
        deleteAssetsForNonce(nonce)
        return nil
    end

    writeAssetState(model, nonce)
    return result
end

--==============================================
-- CARGA INICIAL DOS ASSETS COM RETRY
--==============================================
local function loadInitialAssets()
    local savedModel, savedNonce = readAssetState()
    currentDiskModel = savedModel
    currentNonce = savedNonce

    if savedModel == SELECTED_MODEL and savedNonce and hasAssetsOnDisk(savedModel, savedNonce) then
        local fromDisk = readAssetsFromDisk(savedNonce)
        if fromDisk then
            return fromDisk
        end
        -- [FIX] Só deleta se o arquivo realmente não existe (evita race do getcustomasset)
        if not hasAssetsOnDisk(savedModel, savedNonce) then
            deleteAssetsForNonce(savedNonce)
            currentNonce = nil
        end
    end

    local downloaded = downloadAssetsForModel(SELECTED_MODEL)
    if downloaded then
        currentNonce = downloaded.nonce
        currentDiskModel = SELECTED_MODEL
        persistSelectedModel(SELECTED_MODEL)
        return downloaded
    end

    -- [FIX] Marca pending antes de agendar retry
    initialAssetsPending = true
    task.spawn(function()
        for attempt = 1, 5 do
            task.wait(2 * attempt)
            local retry = downloadAssetsForModel(SELECTED_MODEL)
            if retry then
                currentNonce = retry.nonce
                currentDiskModel = SELECTED_MODEL
                persistSelectedModel(SELECTED_MODEL)
                if _G.__SPOOF_UI_APPLY_ASSETS then
                    pcall(_G.__SPOOF_UI_APPLY_ASSETS, retry)
                end
                initialAssetsPending = false
                return
            end
        end
        initialAssetsPending = false
    end)

    return nil
end

local initialAssets = loadInitialAssets()
DEFAULT_CONFIG.IconImage = initialAssets and initialAssets.Icon or nil
DEFAULT_CONFIG.BackgroundImage = initialAssets and initialAssets.Background or nil
DEFAULT_CONFIG.OrbitImage = initialAssets and initialAssets.Orbit or nil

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
-- PERSISTÊNCIA DE CONFIG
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
    -- [FIX] Evita applyModel concorrente
    local applyModelInProgress = false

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

    local function applyInitialTheme()
        local override = MODEL_PALETTE_OVERRIDES[SELECTED_MODEL]
        if override then
            for k, v in pairs(override) do THEME[k] = v end
        else
            for k, v in pairs(BASE_THEME) do THEME[k] = v end
            THEME.Accent = MODEL_ACCENT[SELECTED_MODEL] or MODEL_ACCENT.Isonash
            THEME.Stroke = THEME.Accent
        end
    end
    applyInitialTheme()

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
        BackgroundTransparency = CONFIG.IconImage and 1 or 0.25,
        BackgroundColor3 = CONFIG.IconImage and Color3.new(1, 1, 1) or THEME.Accent,
        BorderSizePixel = 0,
        Image = CONFIG.IconImage or "",
        ImageColor3 = Color3.fromRGB(255, 255, 255),
        ImageTransparency = 0,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 101,
    })
    corner(ToggleIcon, 14)

    --==============================================
    -- ORBE
    --==============================================
    local OrbitController = nil
    local OrbitImageLabel = nil
    if CONFIG.OrbitEnabled ~= false then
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
            Image = CONFIG.OrbitImage or "",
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

    local MainOutline = stroke(Main, THEME.Stroke, 2)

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
    -- REGISTRO DE CORES
    --==============================================
    local ColorRegistry = {}
    local function regColor(instance, property, themeKey)
        table.insert(ColorRegistry, {
            instance = instance,
            property = property,
            themeKey = themeKey,
        })
    end

    local StateRegistry = {}
    local function regState(instance, property, stateFn)
        table.insert(StateRegistry, {
            instance = instance,
            property = property,
            stateFn = stateFn,
        })
    end

    regColor(Main, "BackgroundColor3", "Background")
    regColor(MainOutline, "Color", "Stroke")

    local function applyThemeColors()
        for _, entry in ipairs(ColorRegistry) do
            local inst = entry.instance
            if inst and inst.Parent then
                local color = THEME[entry.themeKey]
                if color then
                    pcall(function() inst[entry.property] = color end)
                end
            end
        end
        for _, entry in ipairs(StateRegistry) do
            local inst = entry.instance
            if inst and inst.Parent then
                local ok, c = pcall(entry.stateFn)
                if ok and c then
                    pcall(function() inst[entry.property] = c end)
                end
            end
        end
    end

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
    regColor(Topbar, "BackgroundColor3", "Secondary")

    local titleLbl = new("TextLabel", {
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
    regColor(titleLbl, "TextColor3", "Text")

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

        btn.MouseEnter:Connect(function()
            hovering = true
            tween(btn, 0.15, { BackgroundColor3 = THEME.Accent })
        end)
        btn.MouseLeave:Connect(function()
            hovering = false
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

        regState(btn, "BackgroundColor3", function()
            if hovering or pressed then
                return THEME.Accent
            else
                return THEME.Tertiary
            end
        end)
        regColor(btn, "TextColor3", "Text")

        return btn
    end

    local CloseBtn    = makeTopButton("\u{2715}", -46, 20)
    local SettingsBtn = makeTopButton("\u{2699}", -90, 22)
    local SearchBtn   = makeTopButton("\u{1F50D}", -134, 20)
    local ModelBtn    = makeTopButton("\u{1F3A8}", -178, 18)
    ModelBtn.ZIndex = 20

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
    regColor(ModelDropdown, "BackgroundColor3", "Background")
    regColor(ModelDropdownStroke, "Color", "Stroke")
    new("UIListLayout", {
        Parent = ModelDropdown,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    local currentModel = SELECTED_MODEL
    local modelItems = {}
    local BackgroundImageLabel = nil

    --==============================================
    -- APLICA ASSETS NA UI
    --==============================================
    local function applyAssetsToUI(assets)
        if not assets then return end
        if assets.Icon then
            ToggleIcon.Image = assets.Icon
            ToggleIcon.BackgroundTransparency = 1
            ToggleIcon.BackgroundColor3 = Color3.new(1, 1, 1)
            CONFIG.IconImage = assets.Icon
        end
        if assets.Background and BackgroundImageLabel then
            BackgroundImageLabel.Image = assets.Background
            BackgroundImageLabel.ImageTransparency = 0.7
            CONFIG.BackgroundImage = assets.Background
        end
        if assets.Orbit and OrbitImageLabel then
            OrbitImageLabel.Image = assets.Orbit
            CONFIG.OrbitImage = assets.Orbit
        end
    end

    _G.__SPOOF_UI_APPLY_ASSETS = applyAssetsToUI

    local function applyModel(model)
        if MODEL_ASSETS[model] == nil then return end
        -- [FIX] Evita execução concorrente
        if applyModelInProgress then return end
        applyModelInProgress = true

        currentModel = model
        SELECTED_MODEL = model
        persistSelectedModel(model)

        local savedModel, savedNonce = readAssetState()
        local assets = nil

        if savedModel == model and savedNonce and hasAssetsOnDisk(savedModel, savedNonce) then
            assets = readAssetsFromDisk(savedNonce)
            if assets then
                currentNonce = savedNonce
                currentDiskModel = savedModel
            else
                -- [FIX] Só deleta se realmente não existe no disco
                if not hasAssetsOnDisk(savedModel, savedNonce) then
                    deleteAssetsForNonce(savedNonce)
                    currentNonce = nil
                end
            end
        end

        if not assets then
            -- [FIX] Só baixa se o disco não tem os arquivos
            local savedModel2, savedNonce2 = readAssetState()
            local diskHas = savedModel2 == model and savedNonce2 and hasAssetsOnDisk(savedModel2, savedNonce2)
            if not diskHas then
                local downloaded = downloadAssetsForModel(model)
                if downloaded then
                    local oldNonce = currentNonce
                    if oldNonce and oldNonce ~= downloaded.nonce then
                        task.spawn(function()
                            deleteAssetsForNonce(oldNonce)
                        end)
                    end
                    currentNonce = downloaded.nonce
                    currentDiskModel = model
                    assets = downloaded
                end
            else
                -- [FIX] Arquivos existem no disco mas getcustomasset falhou: retry de leitura
                task.defer(function()
                    task.wait(0.2)
                    local retryRead = readAssetsFromDisk(savedNonce2)
                    if retryRead then
                        currentNonce = savedNonce2
                        currentDiskModel = model
                        applyAssetsToUI(retryRead)
                        if currentModel == model then
                            applyThemeColors()
                        end
                    end
                end)
            end
        end

        applyAssetsToUI(assets)

        if not assets then
            task.delay(1.5, function()
                if currentModel == model then
                    local retry = downloadAssetsForModel(model)
                    if retry then
                        local oldNonce = currentNonce
                        if oldNonce and oldNonce ~= retry.nonce then
                            task.spawn(function()
                                deleteAssetsForNonce(oldNonce)
                            end)
                        end
                        currentNonce = retry.nonce
                        currentDiskModel = model
                        applyAssetsToUI(retry)
                    end
                end
            end)
        end

        local override = MODEL_PALETTE_OVERRIDES[model]
        if override then
            for k, v in pairs(override) do THEME[k] = v end
        else
            for k, v in pairs(BASE_THEME) do THEME[k] = v end
            THEME.Accent = MODEL_ACCENT[model] or MODEL_ACCENT.Isonash
            THEME.Stroke = THEME.Accent
        end

        applyThemeColors()

        if not CONFIG.IconImage then
            ToggleIcon.BackgroundColor3 = THEME.Accent
        end

        for _, item in ipairs(modelItems) do
            item.BackgroundTransparency = (item.Name == model) and 0 or 1
        end

        applyModelInProgress = false
    end

    for _, modelName in ipairs(MODEL_ORDER) do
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
        regColor(item, "BackgroundColor3", "Secondary")
        regColor(item, "TextColor3", "Text")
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
        local height = #MODEL_ORDER * 38 + 8
        tween(ModelDropdown, 0.18, {
            Size = UDim2.fromOffset(142, opening and height or 0)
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
    regColor(SearchPanel, "BackgroundColor3", "Secondary")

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
    regColor(SearchBox, "BackgroundColor3", "Tertiary")
    regColor(SearchBox, "TextColor3", "Text")
    regColor(SearchBox, "PlaceholderColor3", "SubText")

    local SearchClose = new("TextButton", {
        Parent = SearchPanel,
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(1, -42, 0, 15),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = CONFIG.FontBold,
        Text = "\u{2715}",
        TextColor3 = THEME.SubText,
        TextSize = 19,
        AutoButtonColor = false,
        ZIndex = 9,
    })
    regColor(SearchClose, "TextColor3", "SubText")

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
    regColor(Sidebar, "BackgroundColor3", "Secondary")
    regColor(Sidebar, "ScrollBarImageColor3", "Accent")
    new("UIListLayout", { Parent = Sidebar, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })

    local Container = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, -SIDEBAR_W, 1, -48),
        Position = UDim2.fromOffset(SIDEBAR_W, 48),
        BackgroundTransparency = 1,
        ZIndex = 0,
    })

    -- [FIX] SEMPRE cria o BackgroundImageLabel, mesmo sem imagem ainda
    BackgroundImageLabel = new("ImageLabel", {
        Parent = Container,
        Size = UDim2.fromOffset(750, 450),
        Position = UDim2.new(0.5, 0, 0, 0),
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundTransparency = 1,
        Image = CONFIG.BackgroundImage or "",
        ImageTransparency = CONFIG.BackgroundImage and 0.7 or 1,
        ScaleType = Enum.ScaleType.Stretch,
        ZIndex = 10,
        Active = false,
    })

    -- [FIX] Espera o retry do loadInitialAssets terminar antes de aplicar o modelo
    task.defer(function()
        if initialAssetsPending then
            local waited = 0
            while initialAssetsPending and waited < 30 do
                task.wait(0.5)
                waited += 0.5
            end
        end
        applyModel(currentModel)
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
        local isActive = false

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

        regState(button, "BackgroundColor3", function()
            return THEME.Tertiary
        end)
        regState(button, "TextColor3", function()
            return isActive and THEME.Text or THEME.SubText
        end)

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
        regColor(page, "ScrollBarImageColor3", "Accent")
        new("UIListLayout", { Parent = page, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder })

        button.MouseButton1Click:Connect(function()
            for _, t in ipairs(Tabs) do
                t.isActive = false
                t.page.Visible = false
                tween(t.button, 0.15, {
                    BackgroundTransparency = 1,
                    TextColor3 = THEME.SubText,
                })
            end
            isActive = true
            page.Visible = true
            tween(button, 0.15, {
                BackgroundTransparency = 0,
                TextColor3 = THEME.Text,
            })
            if SearchOpen and SearchBox.Text ~= "" then applySearchFilter(SearchBox.Text) end
        end)

        if #Tabs == 0 then
            isActive = true
            page.Visible = true
            button.BackgroundTransparency = 0
            button.TextColor3 = THEME.Text
        end

        table.insert(Tabs, { button = button, page = page, isActive = isActive })

        local API = {}

        function API.AddSection(title)
            local section = new("Frame", { Parent = page, Size = UDim2.new(1, 0, 0, 33), BackgroundTransparency = 1 })
            local lbl = new("TextLabel", {
                Parent = section, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                Font = CONFIG.FontBold, Text = string.upper(title),
                TextColor3 = THEME.Accent, TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            regColor(lbl, "TextColor3", "Accent")
        end

        function API.AddChannel(title)
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 42),
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8)
            regColor(frame, "BackgroundColor3", "Secondary")
            local bar = new("Frame", {
                Parent = frame, Size = UDim2.new(0, 4, 1, -15),
                Position = UDim2.new(0, 9, 0, 7),
                BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
            })
            regColor(bar, "BackgroundColor3", "Accent")
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1,
                Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(24, 0),
                Font = CONFIG.FontBold, Text = title, TextColor3 = THEME.Text,
                TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
            })
            regColor(lbl, "TextColor3", "Text")
        end

        function API.AddParagraph(title, desc)
            local frame = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = THEME.Secondary, BorderSizePixel = 0,
            })
            corner(frame, 8); padding(frame, 15)
            regColor(frame, "BackgroundColor3", "Secondary")
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            if title and title ~= "" then
                local t = new("TextLabel", {
                    Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
                    Font = CONFIG.FontBold, Text = title, TextColor3 = THEME.Text,
                    TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left,
                })
                regColor(t, "TextColor3", "Text")
            end
            local d = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                Font = CONFIG.Font, Text = desc or "", TextColor3 = THEME.SubText,
                TextSize = 18, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            })
            regColor(d, "TextColor3", "SubText")
        end

        function API.AddButton(text, callback)
            local btn = new("TextButton", {
                Parent = page, Size = UDim2.new(1, 0, 0, 45),
                BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
                Font = CONFIG.FontBold, Text = text,
                TextColor3 = THEME.Text, TextSize = 19,
                AutoButtonColor = false,
            })
            corner(btn, 8)
            regColor(btn, "BackgroundColor3", "Accent")
            regState(btn, "TextColor3", function()
                local accent = THEME.Accent
                local lum = 0.299 * accent.R + 0.587 * accent.G + 0.114 * accent.B
                if lum > 0.5 then
                    return THEME.Text
                else
                    return Color3.new(1, 1, 1)
                end
            end)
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
            regColor(frame, "BackgroundColor3", "Secondary")
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1,
                Size = UDim2.new(1, -90, 1, 0),
                Font = CONFIG.Font, Text = text, TextColor3 = THEME.Text,
                TextSize = 19,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            regColor(lbl, "TextColor3", "Text")
            local switch = new("TextButton", {
                Parent = frame, Size = UDim2.fromOffset(60, 30),
                Position = UDim2.new(1, -60, 0.5, -15),
                BackgroundColor3 = state and THEME.Accent or THEME.Tertiary,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false,
            })
            corner(switch, 15)
            regState(switch, "BackgroundColor3", function()
                return state and THEME.Accent or THEME.Tertiary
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
            regColor(frame, "BackgroundColor3", "Secondary")
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 21),
                Font = CONFIG.FontBold, Text = text, TextColor3 = THEME.Text,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
            })
            regColor(lbl, "TextColor3", "Text")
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
            regColor(box, "BackgroundColor3", "Tertiary")
            regColor(box, "TextColor3", "Text")
            regColor(box, "PlaceholderColor3", "SubText")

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
            regColor(frame, "BackgroundColor3", "Secondary")
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder })
            local header = new("Frame", { Parent = frame, Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1 })
            local lbl = new("TextLabel", {
                Parent = header, BackgroundTransparency = 1, Size = UDim2.new(0.6, 0, 1, 0),
                Font = CONFIG.FontBold, Text = text, TextColor3 = THEME.Text,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
            })
            regColor(lbl, "TextColor3", "Text")
            local valueLbl = new("TextLabel", {
                Parent = header, BackgroundTransparency = 1, Size = UDim2.new(0.4, 0, 1, 0),
                Position = UDim2.new(0.6, 0, 0, 0), Font = CONFIG.Font,
                Text = tostring(value), TextColor3 = THEME.Accent,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Right,
            })

            local function getSliderValueColor()
                if SELECTED_MODEL == "Tomoko" then
                    return Color3.fromRGB(160, 160, 160)
                elseif SELECTED_MODEL == "YoRHa" then
                    return Color3.fromRGB(0, 0, 0)
                end
                return THEME.Accent
            end
            regState(valueLbl, "TextColor3", getSliderValueColor)

            local bar = new("Frame", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 12),
                BackgroundColor3 = THEME.Tertiary, BorderSizePixel = 0,
            })
            corner(bar, 6)
            regColor(bar, "BackgroundColor3", "Tertiary")
            local fill = new("Frame", {
                Parent = bar, Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
            })
            corner(fill, 6)
            regColor(fill, "BackgroundColor3", "Accent")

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
            regColor(frame, "BackgroundColor3", "Secondary")
            new("UIListLayout", { Parent = frame, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            local lbl = new("TextLabel", {
                Parent = frame, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 21),
                Font = CONFIG.FontBold, Text = text, TextColor3 = THEME.Text,
                TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
            })
            regColor(lbl, "TextColor3", "Text")
            local selector = new("TextButton", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 39),
                BackgroundColor3 = THEME.Tertiary, BorderSizePixel = 0,
                Font = CONFIG.Font, Text = "  " .. tostring(selected),
                TextColor3 = THEME.Text, TextSize = 19,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false, ZIndex = 2,
            })
            corner(selector, 8)
            regColor(selector, "BackgroundColor3", "Tertiary")
            regColor(selector, "TextColor3", "Text")

            RuntimeConfig[configKey] = selected
            ControlRegistry[configKey] = function(newValue)
                selected = newValue
                selector.Text = "  " .. tostring(selected)
                if callback then callback(selected) end
            end

            local arrow = new("TextLabel", {
                Parent = selector, BackgroundTransparency = 1,
                Size = UDim2.fromOffset(30, 39), Position = UDim2.new(1, -36, 0, 0),
                Font = CONFIG.FontBold, Text = "\u{25BC}",
                TextColor3 = THEME.Accent, TextSize = 15,
            })
            regColor(arrow, "TextColor3", "Accent")

            local list = new("ScrollingFrame", {
                Parent = frame, Size = UDim2.new(1, 0, 0, 0),
                Position = UDim2.new(0, 0, 1, 6),
                BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
                Visible = false, ZIndex = 10, ClipsDescendants = true,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = THEME.Accent,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
            })
            corner(list, 8)
            local listStroke = stroke(list, THEME.Stroke)
            padding(list, 6)
            regColor(list, "BackgroundColor3", "Background")
            regColor(listStroke, "Color", "Stroke")
            regColor(list, "ScrollBarImageColor3", "Accent")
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
                regColor(item, "BackgroundColor3", "Secondary")
                regColor(item, "TextColor3", "Text")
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
                    list.CanvasPosition = Vector2.new(0, 0)
                    local MAX_LIST_HEIGHT = 225
                    local contentHeight = #options * 39 + 12
                    local target = math.min(contentHeight, MAX_LIST_HEIGHT)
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
    regColor(ProfileSelectorFrame, "BackgroundColor3", "Secondary")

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
    regColor(cfgLbl, "TextColor3", "Text")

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
    regColor(ProfileSelector, "BackgroundColor3", "Tertiary")
    regColor(ProfileSelector, "TextColor3", "Text")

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
    corner(ProfileList, 8)
    local profileListStroke = stroke(ProfileList, THEME.Stroke)
    padding(ProfileList, 6)
    regColor(ProfileList, "BackgroundColor3", "Background")
    regColor(profileListStroke, "Color", "Stroke")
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
            regColor(item, "BackgroundColor3", "Secondary")
            regColor(item, "TextColor3", "Text")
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
            t.isActive = false
            t.page.Visible = false
            tween(t.button, 0.15, { BackgroundTransparency = 1, TextColor3 = THEME.SubText })
        end
        SettingsTab.isActive = true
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