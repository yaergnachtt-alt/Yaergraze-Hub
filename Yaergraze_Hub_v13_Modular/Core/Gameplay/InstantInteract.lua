-- ========================================================
-- Yaergraze Hub - Core / Gameplay / InstantInteract
-- ========================================================

local Workspace = game:GetService("Workspace")

local promptOriginalTimes = {}

local function isLootPrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    local cur = prompt.Parent
    while cur and cur ~= Workspace do
        if cur:IsA("Tool") then return true end
        cur = cur.Parent
    end
    local act = (prompt.ActionText or ""):lower()
    local obj = (prompt.ObjectText or ""):lower()
    if act:find("open") or act:find("loot") or act:find("search") or act:find("take")
        or act:find("collect") or act:find("pick") or act:find("equip")
        or obj:find("barrel") or obj:find("chest") or obj:find("crate")
        or obj:find("box") or obj:find("drum") or obj:find("loot") then
        return true
    end
    return false
end

local function shouldInstant(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    if isLootPrompt(prompt) then return false end
    local act = (prompt.ActionText or ""):lower()
    local obj = (prompt.ObjectText or ""):lower()
    if act:find("close") or act:find("shut") then return false end
    if act:find("revive") or act:find("help") or act:find("carry") or act:find("pick up")
        or act:find("angkat") or act:find("tolong")
        or obj:find("revive") or obj:find("body") or obj:find("corpse")
        or obj:find("ragdoll") or obj:find("downed") then
        return false
    end
    return true
end

local function applyInstantInteract(Settings)
    pcall(function()
        for _, prompt in pairs(Workspace:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") then
                if Settings.InstantInteract and shouldInstant(prompt) then
                    if not promptOriginalTimes[prompt] then
                        promptOriginalTimes[prompt] = prompt.HoldDuration
                    end
                    prompt.HoldDuration = 0
                elseif promptOriginalTimes[prompt] then
                    prompt.HoldDuration = promptOriginalTimes[prompt]
                    promptOriginalTimes[prompt] = nil
                end
            end
        end
    end)
end

local function start(Settings, isRunning)
    task.spawn(function()
        while isRunning() do
            if Settings.InstantInteract then
                applyInstantInteract(Settings)
            end
            task.wait(1.2)
        end
    end)

    Workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("ProximityPrompt") and Settings.InstantInteract and isRunning() and shouldInstant(obj) then
            task.delay(0.05, function()
                pcall(function()
                    if not promptOriginalTimes[obj] then
                        promptOriginalTimes[obj] = obj.HoldDuration
                    end
                    obj.HoldDuration = 0
                end)
            end)
        end
    end)
end

local function restoreAll()
    for prompt, original in pairs(promptOriginalTimes) do
        if prompt and prompt.Parent then
            prompt.HoldDuration = original
        end
    end
    promptOriginalTimes = {}
end

return {
    Start = start,
    Apply = applyInstantInteract,
    Restore = restoreAll
}
