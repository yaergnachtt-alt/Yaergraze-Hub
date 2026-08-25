-- ========================================================
-- Yaergraze Hub - Core / Visual / Fullbright
-- ========================================================

local Lighting = game:GetService("Lighting")

local defaultLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

local function apply(Settings)
    pcall(function()
        local cc = Lighting:FindFirstChild("YG_CC") or Instance.new("ColorCorrectionEffect")
        cc.Name = "YG_CC"
        if Settings.Fullbright then
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.Brightness = 1.8
            Lighting.Ambient = Color3.fromRGB(100, 100, 100)
            Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120)
            cc.Brightness = 0.05
            cc.Contrast = 0.05
            cc.Saturation = 0.15
            cc.Enabled = true
            cc.Parent = Lighting
        else
            Lighting.Brightness = defaultLighting.Brightness
            Lighting.ClockTime = defaultLighting.ClockTime
            Lighting.FogEnd = defaultLighting.FogEnd
            Lighting.Ambient = defaultLighting.Ambient
            Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
            cc.Enabled = false
        end
    end)
end

return {
    Apply = apply
}
