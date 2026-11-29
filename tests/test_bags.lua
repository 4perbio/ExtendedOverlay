local T = ...
local mock = require("wow_mock")
local test, eq, truthy, falsy = T.test, T.eq, T.truthy, T.falsy

local function loggedIn(opts)
    local env = mock.new(opts)
    mock.login(env)
    return env
end

test("bag counters are on by default", function()
    local env = loggedIn()
    eq(ExtendedOverlayDB.bagCounter, true)
    eq(ExtendedOverlayDB.reagentBagCounter, true)
end)

test("backpack button shows free / total of the backpack and bags", function()
    local env = loggedIn()
    eq(mock.bagText(env, "bagCounter"), "12/36")
end)

test("reagent bag button shows free / total of the reagent bag", function()
    local env = loggedIn()
    eq(mock.bagText(env, "reagentBagCounter"), "30/36")
end)

test("counter is drawn above the button", function()
    local env = loggedIn()
    for _, f in ipairs(env.frames) do
        if f.parent == env.bagButtons.bagCounter then
            truthy(f.allPoints == env.bagButtons.bagCounter, "covers the button")
            truthy(f.level > env.bagButtons.bagCounter.level, "above the button")
        end
    end
end)

test("counts update on BAG_UPDATE_DELAYED", function()
    local env = loggedIn()
    env.bags[1].free = 2
    env.bags[5].free = 29
    mock.fire(env, "BAG_UPDATE_DELAYED")
    eq(mock.bagText(env, "bagCounter"), "6/36")
    eq(mock.bagText(env, "reagentBagCounter"), "29/36")
end)

test("full bags are shown in red", function()
    local env = loggedIn()
    env.bags[0].free, env.bags[1].free = 0, 0
    mock.fire(env, "BAG_UPDATE_DELAYED")
    eq(mock.bagText(env, "bagCounter"), "|cffff4040" .. "0/36|r")
end)

test("no reagent bag equipped: no reagent counter", function()
    local env = mock.new()
    env.bags[5] = nil
    mock.login(env)
    falsy(mock.bagText(env, "reagentBagCounter"))
    eq(mock.bagText(env, "bagCounter"), "12/36")
end)

test("unchecking a bag option hides that counter immediately", function()
    local env = loggedIn()
    env.settings.bagCounter:SetValue(false)
    falsy(mock.bagText(env, "bagCounter"))
    eq(mock.bagText(env, "reagentBagCounter"), "30/36", "the other one stays")
    env.settings.reagentBagCounter:SetValue(false)
    falsy(mock.bagText(env, "reagentBagCounter"))
    env.settings.bagCounter:SetValue(true)
    eq(mock.bagText(env, "bagCounter"), "12/36")
end)

test("saved opt-out is respected at login", function()
    local env = loggedIn({ savedDB = { bagCounter = false } })
    falsy(mock.bagText(env, "bagCounter"))
    eq(mock.bagText(env, "reagentBagCounter"), "30/36")
end)

test("Blizzard's own backpack count is muted while ours is shown", function()
    local env = loggedIn()
    local count = env.bagButtons.bagCounter.Count
    eq(count:GetAlpha(), 0)
    env.settings.bagCounter:SetValue(false)
    eq(count:GetAlpha(), 1)
end)

test("works with the old container globals", function()
    local env = loggedIn({ bagAPI = "legacy" })
    eq(mock.bagText(env, "bagCounter"), "12/36")
    eq(mock.bagText(env, "reagentBagCounter"), "30/36", "reagent bag id falls back to 5")
end)

test("no container API: nothing shown, nothing breaks", function()
    local env = loggedIn({ bagAPI = "none" })
    falsy(mock.bagText(env, "bagCounter"))
    eq(#env.printed, 0)
end)

test("no bag buttons: nothing breaks", function()
    local env = loggedIn({ noBagButtons = true })
    truthy(mock.visibleText(env, "playerHealth"), "health text still works")
end)

test("/eo reset turns the bag counters back on", function()
    local env = loggedIn({ savedDB = { bagCounter = false, reagentBagCounter = false } })
    mock.slash(env, "reset")
    eq(mock.bagText(env, "bagCounter"), "12/36")
    eq(mock.bagText(env, "reagentBagCounter"), "30/36")
end)

test("/eo debug reports the bag counters", function()
    local env = loggedIn()
    mock.slash(env, "debug")
    local all = table.concat(env.printed, "\n")
    truthy(all:find("bagCounter: shown %(12/36%)"), all)
    truthy(all:find("reagentBagCounter: shown %(30/36%)"), all)
end)

---------------------------------------------------------------------------
-- Rename notice
---------------------------------------------------------------------------
test("first run without settings explains the rename once", function()
    local env = loggedIn()
    eq(#env.popups, 1)
    local text = env.popups[1].text
    truthy(text:find("AlwaysOnDisplay", 1, true) and text:find("Extended Overlay", 1, true), "names old and new")
    truthy(text:find("defaults", 1, true), "says the settings were reset")
    truthy(text:find("/eo", 1, true), "says how to open the settings")
    mock.fire(env, "PLAYER_ENTERING_WORLD")
    eq(#env.popups, 1, "not shown again on the next loading screen")
end)

test("no notice when settings already exist", function()
    local env = loggedIn({ savedDB = { playerHealth = true } })
    eq(#env.popups, 0)
end)

test("without popups the notice goes to chat", function()
    local env = mock.new()
    StaticPopup_Show = nil
    mock.login(env)
    truthy(env.printed[1] and env.printed[1]:find("now called Extended Overlay", 1, true), env.printed[1])
end)
