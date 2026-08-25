-- ========================================================
-- Yaergraze Hub - Core / Security / AntiAdmin + Spectator
-- Tornado & Revive Safe
-- ========================================================

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

local ADMIN_GROUP_ID = 129325464
local MIN_STAFF_RANK = 2
local SPECTATOR_HEIGHT = 360
local SPECTATOR_HOLD_TIME = 12.0
local MAX_SPEED_ALLOWED = 2.8
local FALLING_RESET_VELOCITY = -15

local adminCache = {}
local scanQueue = {}
local spectatorSuspects = {}
local isScanningAdmins = false
local isRunning = true

local function cleanAllTraces(parentGui, lootCache, characterCache)
    pcall(function()
        if parentGui then
            for _, child in ipairs(parentGui:GetChildren()) do
                if child.Name:sub(1, 3) == "YG_" then
                    child:Destroy()
                end
            end
        end
        if lootCache then
            for _, item in pairs(lootCache) do
                if item.Highlight then item.Highlight:Destroy() end
                if item.Tag then item.Tag:Destroy() end
                if item.Tag2 then item.Tag2:Destroy() end
            end
        end
        if characterCache then
            for _, item in pairs(characterCache) do
                if item.Highlight then item.Highlight:Destroy() end
                if item.Tag then item.Tag:Destroy() end
            end
        end
        spectatorSuspects = {}
    end)
end

local function triggerAdminSafety(targetPlayer, reason, Settings, parentGui, lootCache, characterCache)
    if not isRunning then return end
    if Settings.AntiAdmin then
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "⚠️ STAFF DETECTED",
                Text = string.format("%s (%s)", targetPlayer.DisplayName or targetPlayer.Name, reason),
                Duration = 8
            })
        end)
    end
    if Settings.AutoKickAdmin then
        isRunning = false
        cleanAllTraces(parentGui, lootCache, characterCache)
        task.wait(0.15)
        LocalPlayer:Kick("\n[Protection Guard]\nSecurity disconnect: " .. targetPlayer.Name .. " (" .. reason .. ")")
    end
end

local function processAdminQueue(Settings, parentGui, lootCache, characterCache)
    if isScanningAdmins then return end
    isScanningAdmins = true
    task.spawn(function()
        while #scanQueue > 0 and isRunning do
            local player = table.remove(scanQueue, 1)
            if player and player.Parent and player ~= LocalPlayer then
                local uid = player.UserId
                if game.CreatorType == Enum.CreatorType.User and uid == game.CreatorId then
                    triggerAdminSafety(player, "Game Owner", Settings, parentGui, lootCache, characterCache)
                    break
                end
                if ADMIN_GROUP_ID > 0 and not adminCache[uid] then
                    local success, rank = pcall(function()
                        return player:GetRankInGroup(ADMIN_GROUP_ID)
                    end)
                    adminCache[uid] = success and rank or 0
                    if success and rank >= MIN_STAFF_RANK then
                        local role = "Staff"
                        pcall(function() role = player:GetRoleInGroup(ADMIN_GROUP_ID) end)
                        triggerAdminSafety(player, string.format("Staff [%s - Rank %d]", role, rank), Settings, parentGui, lootCache, characterCache)
                        break
                    end
                end
            end
            task.wait(0.4)
        end
        isScanningAdmins = false
    end)
end

local function queuePlayerForScan(player, Settings, parentGui, lootCache, characterCache)
    if not player or player == LocalPlayer then return end
    if adminCache[player.UserId] and adminCache[player.UserId] >= MIN_STAFF_RANK then
        triggerAdminSafety(player, "Cached Staff", Settings, parentGui, lootCache, characterCache)
        return
    end
    table.insert(scanQueue, player)
    processAdminQueue(Settings, parentGui, lootCache, characterCache)
end

local function startSpectatorLoop(Settings, parentGui, lootCache, characterCache)
    task.spawn(function()
        while isRunning do
            task.wait(1.5)
            if not (Settings.SpectatorDetection and Settings.AntiAdmin) then
                spectatorSuspects = {}
                continue
            end
            pcall(function()
                local now = tick()
                local stillSuspect = {}
                for _, player in ipairs(Players:GetPlayers()) do
                    if player == LocalPlayer then continue end
                    local char = player.Character
                    if not char then
                        spectatorSuspects[player.UserId] = nil
                        continue
                    end
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if not hrp or not hum or hum.Health <= 0 then
                        spectatorSuspects[player.UserId] = nil
                        continue
                    end
                    if char:FindFirstChildWhichIsA("Tool") then
                        spectatorSuspects[player.UserId] = nil
                        continue
                    end
                    local y = hrp.Position.Y
                    local vel = hrp.AssemblyLinearVelocity or hrp.Velocity or Vector3.zero
                    if vel.Y < FALLING_RESET_VELOCITY then
                        spectatorSuspects[player.UserId] = nil
                        continue
                    end
                    if y > SPECTATOR_HEIGHT and vel.Magnitude < MAX_SPEED_ALLOWED then
                        local data = spectatorSuspects[player.UserId]
                        if not data then
                            spectatorSuspects[player.UserId] = { firstSeen = now }
                            stillSuspect[player.UserId] = true
                        else
                            if now - data.firstSeen >= SPECTATOR_HOLD_TIME then
                                triggerAdminSafety(player, "Spectator / Freecam", Settings, parentGui, lootCache, characterCache)
                                spectatorSuspects[player.UserId] = nil
                                break
                            else
                                stillSuspect[player.UserId] = true
                            end
                        end
                    else
                        spectatorSuspects[player.UserId] = nil
                    end
                end
                for uid in pairs(spectatorSuspects) do
                    if not stillSuspect[uid] then
                        spectatorSuspects[uid] = nil
                    end
                end
            end)
        end
    end)
end

local function init(Settings, parentGui, lootCache, characterCache)
    for _, p in ipairs(Players:GetPlayers()) do
        queuePlayerForScan(p, Settings, parentGui, lootCache, characterCache)
    end
    Players.PlayerAdded:Connect(function(p)
        queuePlayerForScan(p, Settings, parentGui, lootCache, characterCache)
    end)
    Players.PlayerRemoving:Connect(function(p)
        adminCache[p.UserId] = nil
        spectatorSuspects[p.UserId] = nil
    end)
    startSpectatorLoop(Settings, parentGui, lootCache, characterCache)
end

return {
    Init = init,
    CleanTraces = cleanAllTraces,
    SetRunning = function(v) isRunning = v end
}
