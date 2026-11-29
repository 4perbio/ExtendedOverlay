local addonName, ns = ...

-- "free/total" slot counters drawn on the bag bar buttons:
--   backpack button     -> the backpack plus the equipped bags
--   reagent bag button  -> the reagent bag, when one is equipped

local FULL_COLOR = "|cffff4040%s|r"

local function ReagentBagID()
    return (Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5
end

ns.bagCounters = {
    {
        key = "bagCounter",
        button = function() return _G.MainMenuBarBackpackButton end,
        bags = function()
            local list = {}
            for bag = 0, NUM_BAG_SLOTS or 4 do list[#list + 1] = bag end
            return list
        end,
    },
    {
        key = "reagentBagCounter",
        button = function() return _G.CharacterReagentBag0Slot end,
        bags = function() return { ReagentBagID() } end,
    },
}

-- C_Container on modern clients, the old globals elsewhere; 0 when unavailable.
local function ContainerCall(name, bag)
    local fn = (C_Container and C_Container[name]) or _G[name]
    if not fn then return 0 end
    local ok, n = pcall(fn, bag)
    if ok and type(n) == "number" then return n end
    return 0
end

-- Blizzard's own free-slot count on the backpack, muted while ours is shown.
local function SetBlizzardCountAlpha(button, alpha)
    local name = button.GetName and button:GetName()
    for _, fs in ipairs({ button.Count, name and _G[name .. "Count"] }) do
        if fs and fs.SetAlpha then fs:SetAlpha(alpha) end
    end
end

local function Setup(c)
    if c.overlay then return true end
    local button = c.button()
    if not button then return false end
    c.btn = button
    local overlay = CreateFrame("Frame", nil, button)
    overlay:SetAllPoints(button)
    overlay:SetFrameLevel(button:GetFrameLevel() + 5)
    local text = overlay:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    text:SetPoint("BOTTOM", overlay, "BOTTOM", 0, 2)
    c.overlay, c.text = overlay, text
    return true
end

local function UpdateCounter(c)
    if not ns.db[c.key] then
        c.overlay:Hide()
        SetBlizzardCountAlpha(c.btn, 1)
        return "disabled"
    end
    local free, total = 0, 0
    for _, bag in ipairs(c.bags()) do
        total = total + ContainerCall("GetContainerNumSlots", bag)
        free = free + ContainerCall("GetContainerNumFreeSlots", bag)
    end
    if total <= 0 then
        c.overlay:Hide()
        SetBlizzardCountAlpha(c.btn, 1)
        return "no bag"
    end
    local text = free .. "/" .. total
    if free <= 0 then text = string.format(FULL_COLOR, text) end
    c.text:SetText(text)
    c.overlay:Show()
    SetBlizzardCountAlpha(c.btn, 0)
    return "shown (" .. free .. "/" .. total .. ")"
end

function ns.RefreshBags()
    if not ns.db then return end
    for _, c in ipairs(ns.bagCounters) do
        if Setup(c) then
            local ok, status = pcall(UpdateCounter, c)
            if ok then
                c.status = status
            else
                c.overlay:Hide()
                SetBlizzardCountAlpha(c.btn, 1)
                c.status = "error: " .. tostring(status)
            end
        else
            c.status = "button not found"
        end
    end
end

function ns.DebugBags(p)
    ns.RefreshBags()
    p("C_Container: " .. tostring(C_Container ~= nil) .. ", reagent bag id: " .. tostring(ReagentBagID()))
    for _, c in ipairs(ns.bagCounters) do
        p(c.key .. ": " .. tostring(c.status or "not updated"))
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
-- Guarded in case this client doesn't have the event.
pcall(f.RegisterEvent, f, "BAG_UPDATE_DELAYED")
pcall(f.RegisterEvent, f, "BAG_UPDATE")
f:SetScript("OnEvent", function() ns.RefreshBags() end)
