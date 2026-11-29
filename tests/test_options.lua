local T = ...
local mock = require("wow_mock")
local test, eq, truthy, falsy = T.test, T.eq, T.truthy, T.falsy

local function loggedIn(opts)
    local env = mock.new(opts)
    mock.login(env)
    return env
end

test("registers the Extended Overlay category", function()
    local env = loggedIn()
    eq(env.category.name, "Extended Overlay")
    truthy(env.registeredCategory == env.category, "category added to the AddOns list")
end)

test("registers one setting per option, bound to the saved variables", function()
    local env = loggedIn()
    local n = 0
    for key, default in pairs(env.ns.defaults) do
        if key ~= "minimapAngle" then  -- set by dragging, not in the panel
            local s = env.settings[key]
            truthy(s, "setting for " .. key)
            eq(s.variable, "ExtendedOverlay_" .. key)
            truthy(s.tbl == ExtendedOverlayDB, key .. " bound to the DB")
            eq(s.varType, type(default), key .. " type")
            eq(s.default, default, key .. " default")
            truthy(s.cb, key .. " has a change callback")
            n = n + 1
        end
    end
    eq(n, 10)
    falsy(env.settings.minimapAngle, "angle is not a panel setting")
end)

test("checkboxes for the boolean options, dropdown for format", function()
    local env = loggedIn()
    local kinds = {}
    for _, c in ipairs(env.controls) do kinds[c.setting.key] = c end
    for _, key in ipairs({ "playerHealth", "playerPower", "targetHealth", "targetPower", "shortNumbers", "minimapButton", "showShield", "bagCounter", "reagentBagCounter" }) do
        eq(kinds[key].kind, "checkbox", key)
        truthy(kinds[key].tooltip, key .. " tooltip")
    end
    local dd = kinds.format
    eq(dd.kind, "dropdown")
    eq(#dd.options, 4)
    local values = {}
    for _, o in ipairs(dd.options) do values[o.value] = o.label end
    truthy(values.BOTH and values.VALUE and values.CURRENT and values.PERCENT, "all four formats offered")
    eq(dd.options[1].value, "VALUE", "default listed first")
end)

test("unchecking a setting hides its text immediately", function()
    local env = loggedIn()
    truthy(mock.visibleText(env, "playerHealth"))
    env.settings.playerHealth:SetValue(false)
    falsy(mock.visibleText(env, "playerHealth"))
    env.settings.playerHealth:SetValue(true)
    eq(mock.visibleText(env, "playerHealth"), "1234 / 2000")
end)

test("changing the format updates the text immediately", function()
    local env = loggedIn()
    env.settings.format:SetValue("PERCENT")
    eq(mock.visibleText(env, "playerHealth"), "62%")
end)

test("/eo opens the options panel", function()
    local env = loggedIn()
    mock.slash(env, "")
    eq(env.opened[1], 4242)
end)

test("/eo reset restores defaults and refreshes", function()
    local env = loggedIn({ savedDB = { playerHealth = false, format = "PERCENT" } })
    falsy(mock.visibleText(env, "playerHealth"))
    mock.slash(env, "  RESET ")
    eq(ExtendedOverlayDB.playerHealth, true)
    eq(ExtendedOverlayDB.format, "VALUE")
    eq(mock.visibleText(env, "playerHealth"), "1234 / 2000")
    eq(#env.opened, 0, "reset does not open the panel")
    truthy(env.printed[1] and env.printed[1]:find("reset"), "confirmation printed")
end)

local function pageOf(env)
    local pages = {}
    for _, c in ipairs(env.controls) do pages[c.setting.key] = c.category end
    return pages
end

test("health options on a Health tab, bag options on a Bags tab", function()
    local env = loggedIn()
    local health, bags = env.subcategories.Health, env.subcategories.Bags
    truthy(health and health.parent == env.category, "Health is under Extended Overlay")
    truthy(bags and bags.parent == env.category, "Bags is under Extended Overlay")
    eq(env.subcategories[1].name, "Health", "Health tab comes first")
    local pages = pageOf(env)
    for _, key in ipairs({ "playerHealth", "playerPower", "targetHealth", "targetPower", "format", "shortNumbers", "showShield" }) do
        truthy(pages[key] == health, key .. " on the Health tab")
        truthy(env.settings[key].category == health, key .. " registered on the Health tab")
    end
    for _, key in ipairs({ "bagCounter", "reagentBagCounter" }) do
        truthy(pages[key] == bags, key .. " on the Bags tab")
    end
    truthy(pages.minimapButton == env.category, "minimap button on the main page")
end)

test("without subcategory support every option lands on the main page", function()
    local env = loggedIn({ noSubcategories = true })
    for key, page in pairs(pageOf(env)) do truthy(page == env.category, key) end
end)
