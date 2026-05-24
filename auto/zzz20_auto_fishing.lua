--[[
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
   ___ __  __ __  __  ___  ___ _____ _   _       ___ ___  ___  ___ ___ 
  |_ _|  \/  |  \/  |/ _ \| _ \_   _/_\ | |     / __/ _ \|   \| __/ __|
   | || |\/| | |\/| | (_) |   / | |/ _ \| |__  | (_| (_) | |) | _|\__ \
  |___|_|  |_|_|  |_|\___/|_|_\ |_/_/ \_\____|  \___\___/|___/|___|___/
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub:  https://github.com/Immortal7795
  Discord: immortal243535

  Description: Auto Fishing (Normal & Bosses) für vBot / OTClientV8
  Version:     1.1.5
]]--
UI.Separator()
local titleLabel = UI.Label("Fishing Normal & Bosses")
if titleLabel then titleLabel:setColor("#FFA500") end
UI.Separator()

local flaskId      = 31350
local escapeDoorId = 1648
local wormId       = 3492

local fishingTiles = {
    normal = {
        [629]  = true, [4596] = true, [4597] = true, [4598] = true,
        [4599] = true, [4600] = true, [4601] = true, [4602] = true, [4603] = true
    },
    boss = { [10592] = true }
}

if not storage.bossesWhitelist then
    storage.bossesWhitelist = {}
    storage.bossesWhitelistText = "Enter boss names (e.g., PK Lord Thor,Tristana)"
end
storage.fishingMode      = storage.fishingMode      or "normal"
storage.bossFishingRodId = storage.bossFishingRodId or 9306
storage.fishingRodId     = storage.fishingRodId     or 3483
storage.configVisible    = storage.configVisible    or false
storage.checkFlask       = storage.checkFlask       or false
storage.enableWhitelist  = storage.enableWhitelist  or false
storage.alertNoWorms     = storage.alertNoWorms     or false

local lastWormAlert = 0

local function splitString(pString, pPattern)
    local result   = {}
    local fpat     = "(.-)" .. pPattern
    local last_end = 1
    local s, e, cap = pString:find(fpat, 1)
    while s do
        if s ~= 1 or cap ~= "" then
            table.insert(result, cap:trim())
        end
        last_end = e + 1
        s, e, cap = pString:find(fpat, last_end)
    end
    if last_end <= #pString then
        local final = pString:sub(last_end):trim()
        if final ~= "" then table.insert(result, final) end
    end
    return result
end

-- Sichtlinien-Check (verhindert "You cannot throw there")
local function canReach(fromPos, toPos)
    local ok, clear = pcall(function() return g_map.isSightClear(fromPos, toPos, false) end)
    if ok then return clear end
    return true
end

-- Sammelt gueltige Tiles und fischt das naechstgelegene erreichbare
local function findAndFishTiles(playerPos)
    local set = (storage.fishingMode == "bosses") and fishingTiles.boss or fishingTiles.normal
    local rodId = (storage.fishingMode == "bosses") and storage.bossFishingRodId or storage.fishingRodId

    local candidates = {}
    for dx = -3, 3 do
        for dy = -3, 3 do
            local tilePos = { x = playerPos.x + dx, y = playerPos.y + dy, z = playerPos.z }
            local tile = g_map.getTile(tilePos)
            if tile then
                local topThing = tile:getTopUseThing() or tile:getTopThing() or tile:getGround()
                if topThing and set[topThing:getId()] then
                    local dist = getDistanceBetween(playerPos, tilePos)
                    if dist <= 7 and canReach(playerPos, tilePos) then
                        candidates[#candidates + 1] = { thing = topThing, dist = dist }
                    end
                end
            end
        end
    end

    table.sort(candidates, function(a, b) return a.dist < b.dist end)
    if candidates[1] then
        g_game.useInventoryItemWith(rodId, candidates[1].thing)
        return true
    end
    return false
end

-- Mode toggle (Normal / Bosses)
local modeButton = UI.createWidget("Button")
if modeButton then
    modeButton:setText(storage.fishingMode == "normal" and "Mode: Normal" or "Mode: Bosses")
    modeButton:setWidth(150)
    modeButton:setColor(storage.fishingMode == "normal" and "#00FFFF" or "#FFFF00")
    modeButton.onMouseRelease = function()
        storage.fishingMode = storage.fishingMode == "normal" and "bosses" or "normal"
        modeButton:setText(storage.fishingMode == "normal" and "Mode: Normal" or "Mode: Bosses")
        modeButton:setColor(storage.fishingMode == "normal" and "#00FFFF" or "#FFFF00")
    end
end

macro(200, "Enable Fishing", function()
    local player = g_game.getLocalPlayer()
    if not player then return end
    local playerPos = player:getPosition()

    if storage.alertNoWorms then
        if not findItem(wormId) then
            if os.time() - lastWormAlert >= 10 then
                say("!worm")
                lastWormAlert = os.time()
            end
        end
    end

    if storage.checkFlask and not findItem(flaskId) then return end

    for _, mob in ipairs(getSpectators()) do
        if mob:isMonster() and getDistanceBetween(playerPos, mob:getPosition()) < 2 then
            if mob:getSkull() == 5 then
                if storage.enableWhitelist then
                    local isWhitelisted = false
                    for _, bossName in ipairs(storage.bossesWhitelist) do
                        if mob:getName():lower():find(bossName, 1, true) then
                            isWhitelisted = true
                            break
                        end
                    end
                    if not isWhitelisted then goto continue_flask end
                end
                g_game.useInventoryItemWith(flaskId, mob)
            end
        end
        ::continue_flask::
    end

    findAndFishTiles(playerPos)
end)

-- Config-Widgets (Sichtbarkeit per Button am Ende)
local configWidgets = {}
local CFG_COLOR = "#C0C0C0"

local function updateConfigVisibility()
    for _, widget in ipairs(configWidgets) do
        if widget and widget.setVisible then
            widget:setVisible(storage.configVisible)
        end
    end
end

-- Normal Fishing Rod
local normalRodLabel = UI.Label("Normal Fishing Rod:")
if normalRodLabel then normalRodLabel:setColor(CFG_COLOR) end
table.insert(configWidgets, normalRodLabel)

local normalRodItem = UI.createWidget("BotItem")
if normalRodItem then
    normalRodItem:setItemId(storage.fishingRodId)
    normalRodItem:setWidth(32)
    normalRodItem:setHeight(32)
    local lockNormalRod = false
    normalRodItem.onItemChange = function(widget)
        if lockNormalRod then return end
        local id = widget:getItemId()
        if id and id > 0 then
            storage.fishingRodId = id
        else
            lockNormalRod = true
            widget:setItemId(storage.fishingRodId)
            lockNormalRod = false
        end
    end
    table.insert(configWidgets, normalRodItem)
end

-- Boss Fishing Rod
local bossRodLabel = UI.Label("Boss Fishing Rod:")
if bossRodLabel then bossRodLabel:setColor(CFG_COLOR) end
table.insert(configWidgets, bossRodLabel)

local bossRodItem = UI.createWidget("BotItem")
if bossRodItem then
    bossRodItem:setItemId(storage.bossFishingRodId)
    bossRodItem:setWidth(32)
    bossRodItem:setHeight(32)
    local lockBossRod = false
    bossRodItem.onItemChange = function(widget)
        if lockBossRod then return end
        local id = widget:getItemId()
        if id and id > 0 then
            storage.bossFishingRodId = id
        else
            lockBossRod = true
            widget:setItemId(storage.bossFishingRodId)
            lockBossRod = false
        end
    end
    table.insert(configWidgets, bossRodItem)
end

-- Boss Whitelist
local sepWhitelist = UI.Separator()
if sepWhitelist then table.insert(configWidgets, sepWhitelist) end

local whitelistLabel = UI.Label("Boss Whitelist:")
if whitelistLabel then whitelistLabel:setColor(CFG_COLOR) end
table.insert(configWidgets, whitelistLabel)

local whitelistEdit = UI.TextEdit(storage.bossesWhitelistText, function(widget, newText)
    storage.bossesWhitelistText = newText:lower()
    storage.bossesWhitelist = splitString(newText:lower(), ",")
end)
table.insert(configWidgets, whitelistEdit)

-- Optionen
local sepChecks = UI.Separator()
if sepChecks then table.insert(configWidgets, sepChecks) end

local function addCheck(text, key)
    local cb = UI.createWidget("CheckBox")
    if cb then
        cb:setText(text)
        cb:setChecked(storage[key])
        cb:setMarginTop(2)
        cb.onCheckChange = function(widget, checked) storage[key] = checked end
        table.insert(configWidgets, cb)
    end
end

addCheck("Check for Flask", "checkFlask")
addCheck("Enable Boss Whitelist", "enableWhitelist")
addCheck("Buy Worms", "alertNoWorms")

-- Config-Button ganz unten
local configToggleButton = UI.createWidget("Button")
if configToggleButton then
    configToggleButton:setText("--- Config ---")
    configToggleButton:setWidth(150)
    configToggleButton:setColor("#FFA500")
    configToggleButton.onMouseRelease = function()
        storage.configVisible = not storage.configVisible
        updateConfigVisibility()
    end
end

updateConfigVisibility()