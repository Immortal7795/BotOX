-- load all otui files, order doesn't matter
local configName = modules.game_bot.contentsPanel.config:getCurrentOption().text

local configFiles = g_resources.listDirectoryFiles("/bot/" .. configName .. "/vBot", true, false)
for i, file in ipairs(configFiles) do
  local ext = file:split(".")
  if ext[#ext]:lower() == "ui" or ext[#ext]:lower() == "otui" then
    g_ui.importStyle(file)
  end
end

local function loadScript(name)
  return dofile("/vBot/" .. name .. ".lua")
end

-- here you can set manually order of scripts
-- libraries should be loaded first
local luaFiles = {
  "main",
  "items",
  "vlib",
  "new_cavebot_lib",
  "configs", -- do not change this and above
  "extras",
  "cavebot",
  "playerlist",
  "BotServer",
  "alarms",
  "Conditions",
  "Equipper",
  "pushmax",
  "combo",
  "HealBot",
  "new_healer",
  "AttackBot", -- last of major modules
  "ingame_editor",
  "Dropper",
  "Containers",
  "quiver_manager",
  "quiver_label",
  "tools",
  "antiRs",
  "depot_withdraw",
  "eat_food",
  "equip",
  "exeta",
  --"analyzer",
  "spy_level",
  "supplies",
  "depositer_config",
  "npc_talk",
  "xeno_menu",
  "hold_target",
  "cavebot_control_panel"
}

for i, file in ipairs(luaFiles) do
  loadScript(file)
end

setDefaultTab("Main")
UI.Separator()
UI.Label("Private Scripts:")
UI.Separator()
local panelName = "tcOxyBuffPanel"
if not storage[panelName] then
  storage[panelName] = {
    [name()] = {
      vocId = 1
    }
  }
end
if not storage[panelName][name()] then
  storage[panelName][name()] = {
    vocId = 1
  }
end

local config = storage[panelName][name()]

local buff_data = {
  [1] = { -- sorc
    utito = "magic",
    recovery = "mage",
    party = "utori",
  },
  [2] = { -- druid
    utito = "magic",
    recovery = "mana",
    party = "utura",
  },
  [3] = { -- paladin
    utito = "tempo san",
    recovery = "divine",
    party = "utamo",
  },
  [4] = { -- knight
    utito = "tempo",
    recovery = "exura",
    party = "utito",
  },
}

local buffCast = setupUI([[
Panel
  height: 150
  layout:
    type: verticalBox
    fit-children: true
  Label
    text: Buffs
    text-align: center
    margin-top: 6
  ComboBox
    id: playerVoc
    height: 20
    margin: 3
    @onSetup: |
      self:addOption("Sorcerer", 1)
      self:addOption("Druid", 2)
      self:addOption("Paladin", 3)
      self:addOption("Knight", 4)
]])

local utito_type = buff_data[config.vocId].utito
local recovery_type = buff_data[config.vocId].recovery
local party_type = buff_data[config.vocId].party

buffCast.playerVoc:setCurrentIndex(config.vocId)
buffCast.playerVoc.onOptionChange = function(widget)
  config.vocId = widget:getCurrentOption().data
  utito_type = buff_data[config.vocId].utito
  recovery_type = buff_data[config.vocId].recovery
  party_type = buff_data[config.vocId].party
end

local function spellCast(spell)
  if TargetBot then
    TargetBot.saySpell(spell)
  else
    say(spell)
  end
end

utitoCast = macro(9000, "Utito", function()
  if isInPz() then return end
  spellCast("utito " .. utito_type)
end, buffCast)

recoveryCast = macro(14000, "Recovery", function()
  if isInPz() then return end
  spellCast(recovery_type .. ' bless "' .. name())
end, buffCast)

partyCast = macro(100, "Party Buff", function()
  if isInPz() or not player:isPartyMember() then return end
  spellCast(party_type .. ' mas sio')
  delay(120000)
end, buffCast)
UI.Separator()
