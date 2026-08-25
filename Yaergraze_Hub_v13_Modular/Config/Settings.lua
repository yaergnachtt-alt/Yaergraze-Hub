-- ========================================================
-- Yaergraze Hub - Config / Settings
-- ========================================================

local Settings = {
    InstantInteract     = true,
    AutoFishingMinigame = true,
    SpeedBoost          = false,
    InfiniteJump        = false,
    AutoSejajarRakit    = true,
    AutoSejajarPintu    = true,
    CustomDisplayName   = "",
    LootESP             = true,
    EnemyESP            = true,
    HealthBar           = true,
    Fullbright          = true,
    AntiAFK             = true,
    AntiAdmin           = true,
    AutoKickAdmin       = true,
    SpectatorDetection  = true,
    AutoSave            = true,
    AutoReExecute       = true
}

local configFile = "Yaergraze_RustyRaft_Best.json"

local function loadSettings()
    pcall(function()
        if readfile and isfile and isfile(configFile) then
            local HttpService = game:GetService("HttpService")
            local saved = HttpService:JSONDecode(readfile(configFile))
            for k, v in pairs(saved) do
                if Settings[k] ~= nil then
                    Settings[k] = v
                end
            end
        end
    end)
end

local function saveSettings()
    if writefile and Settings.AutoSave then
        pcall(function()
            local HttpService = game:GetService("HttpService")
            writefile(configFile, HttpService:JSONEncode(Settings))
        end)
    end
end

loadSettings()

return {
    Settings = Settings,
    Save = saveSettings,
    Load = loadSettings,
    ConfigFile = configFile
}
