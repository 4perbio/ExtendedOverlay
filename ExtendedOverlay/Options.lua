local addonName, ns = ...

local category

-- The main "Extended Overlay" page holds the general options; Health and Bags are
-- pages (tabs) under it in the AddOns list. Clients without subcategories get
-- everything on the main page.
function ns.RegisterOptions()
    category = Settings.RegisterVerticalLayoutCategory("Extended Overlay")

    local function Page(name)
        if Settings.RegisterVerticalLayoutSubcategory then
            return (Settings.RegisterVerticalLayoutSubcategory(category, name))
        end
        return category
    end

    local function Setting(page, key, name, onChanged)
        local setting = Settings.RegisterAddOnSetting(page, addonName .. "_" .. key, key, ns.db,
            type(ns.defaults[key]), name, ns.defaults[key])
        setting:SetValueChangedCallback(onChanged)
        return setting
    end

    -- General (main page)
    Settings.CreateCheckbox(category,
        Setting(category, "minimapButton", "Show minimap button", function() ns.UpdateMinimapButton() end),
        "Show a button on the minimap that opens these settings. Drag it to move it.")

    -- Health
    local health = Page("Health")
    local function RefreshBars() ns.Refresh() end
    local function HealthCheckbox(key, name, tooltip)
        Settings.CreateCheckbox(health, Setting(health, key, name, RefreshBars), tooltip)
    end

    HealthCheckbox("playerHealth", "Player health", "Always show your health value on the player frame.")
    HealthCheckbox("playerPower", "Player resource", "Always show your mana, energy or rage value on the player frame.")
    HealthCheckbox("targetHealth", "Target health", "Always show your target's health value on the target frame.")
    HealthCheckbox("targetPower", "Target resource", "Always show your target's mana, energy or rage value on the target frame.")

    local function FormatOptions()
        local container = Settings.CreateControlTextContainer()
        container:Add("VALUE", "1234 / 2000")
        container:Add("CURRENT", "1234")
        container:Add("BOTH", "1234 / 2000 (62%)")
        container:Add("PERCENT", "62%")
        return container:GetData()
    end
    local CreateDropdown = Settings.CreateDropdown or Settings.CreateDropDown
    CreateDropdown(health, Setting(health, "format", "Text format", RefreshBars), FormatOptions,
        "How the values are written on the bars.")

    HealthCheckbox("shortNumbers", "Short numbers", "Abbreviate large numbers (12.3k, 1.2m).")
    HealthCheckbox("showShield", "Show shield amount",
        "Show absorb shields next to the current health, e.g. 1234 +300 / 2000.")

    -- Bags
    local bags = Page("Bags")
    local function RefreshBags() ns.RefreshBags() end
    Settings.CreateCheckbox(bags, Setting(bags, "bagCounter", "Bag space", RefreshBags),
        "Show free / total slots of your backpack and bags on the backpack button, e.g. 12/80.")
    Settings.CreateCheckbox(bags, Setting(bags, "reagentBagCounter", "Reagent bag space", RefreshBags),
        "Show free / total slots of your reagent bag on its button, e.g. 20/36.")

    Settings.RegisterAddOnCategory(category)
end

function ns.OpenOptions()
    if category then Settings.OpenToCategory(category:GetID()) end
end

SLASH_EXTENDEDOVERLAY1 = "/eo"
SLASH_EXTENDEDOVERLAY2 = "/extendedoverlay"
SlashCmdList.EXTENDEDOVERLAY = function(msg)
    msg = (msg or ""):lower():match("^%s*(.-)%s*$")
    if msg == "reset" then
        for k, v in pairs(ns.defaults) do ns.db[k] = v end
        ns.Refresh()
        if ns.RefreshBags then ns.RefreshBags() end
        if ns.UpdateMinimapButton then ns.UpdateMinimapButton() end
        print("|cff33ff99Extended Overlay|r: settings reset (reopen the options panel to see them).")
    elseif msg == "debug" then
        ns.Debug()
    elseif msg == "minimap" then
        ns.db.minimapButton = not ns.db.minimapButton
        ns.UpdateMinimapButton()
    else
        ns.OpenOptions()
    end
end
