-- ========================================================
-- Yaergraze Hub - Core / Gameplay / AutoFishing
-- Support tombol Reel / Gulungan | PC + Mobile
-- ========================================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function start(Settings, isRunning)
    task.spawn(function()
        while isRunning() do
            task.wait(0.025)
            if not Settings.AutoFishingMinigame then continue end

            pcall(function()
                local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
                if not playerGui then return end

                local zones, needles, reelButtons = {}, {}, {}

                for _, screen in pairs(playerGui:GetChildren()) do
                    if not screen:IsA("ScreenGui") or not screen.Enabled then continue end

                    for _, obj in pairs(screen:GetDescendants()) do
                        if not obj:IsA("GuiObject") or not obj.Visible then continue end

                        local size = obj.AbsoluteSize
                        local name = (obj.Name or ""):lower()
                        local text = ""
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                            text = (obj.Text or ""):lower()
                        end

                        -- Zona sukses (bar horizontal)
                        if size.X > 50 and size.X < 550 and size.Y > 4 and size.Y < 70 then
                            table.insert(zones, obj)
                        end

                        -- Jarum (vertikal tipis)
                        if size.X <= 22 and size.Y >= 18 and size.Y <= 160 then
                            table.insert(needles, obj)
                        end

                        -- Tombol Reel / Gulungan
                        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
                            if text:find("gulung") or text:find("reel") or text:find("tarik")
                                or text:find("catch") or name:find("gulung") or name:find("reel")
                                or name:find("tarik") or name:find("catch") or name:find("fish") then
                                table.insert(reelButtons, obj)
                            end
                        end
                    end
                end

                -- Paksa jarum ke tengah zona
                if #needles > 0 and #zones > 0 then
                    table.sort(zones, function(a, b)
                        return a.AbsoluteSize.X > b.AbsoluteSize.X
                    end)
                    local mainZone = zones[1]
                    local zoneCenterX = mainZone.AbsolutePosition.X + (mainZone.AbsoluteSize.X / 2)

                    for _, needle in ipairs(needles) do
                        local parent = needle.Parent
                        if parent and parent:IsA("GuiObject") and parent.AbsoluteSize.X > 10 then
                            local relX = (zoneCenterX - parent.AbsolutePosition.X) / parent.AbsoluteSize.X
                            needle.AnchorPoint = Vector2.new(0.5, needle.AnchorPoint.Y)
                            needle.Position = UDim2.new(
                                math.clamp(relX, 0.01, 0.99), 0,
                                needle.Position.Y.Scale,
                                needle.Position.Y.Offset
                            )
                        else
                            needle.AnchorPoint = Vector2.new(0.5, needle.AnchorPoint.Y)
                            needle.Position = UDim2.new(0.5, 0, needle.Position.Y.Scale, needle.Position.Y.Offset)
                        end
                    end
                end

                -- Auto tekan tombol
                for _, btn in ipairs(reelButtons) do
                    pcall(function()
                        if firesignal then
                            if btn.MouseButton1Click then firesignal(btn.MouseButton1Click) end
                            if btn.Activated then firesignal(btn.Activated) end
                        end
                    end)
                end
            end)
        end
    end)
end

return {
    Start = start
}
