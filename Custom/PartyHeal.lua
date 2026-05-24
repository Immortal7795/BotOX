--[[
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
   ___ __  __ __  __  ___  ___ _____ _   _       ___ ___  ___  ___ ___ 
  |_ _|  \/  |  \/  |/ _ \| _ \_   _/_\ | |     / __/ _ \|   \| __/ __|
   | || |\/| | |\/| | (_) |   / | |/ _ \| |__  | (_| (_) | |) | _|\__ \
  |___|_|  |_|_|  |_|\___/|_|_\ |_/_/ \_\____|  \___\___/|___/|___|___/
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub:  https://github.com/Immortal7795
  Discord: immortal243535

  Description: Party Healing with Sio, ingame trashhold and spell configurable.
  Version:     1.0.0
]]--

local FriendHealLabel = UI.Label("Party Healing")
FriendHealLabel:setColor("#00EEE2")

local stName = "PartyHealSpell_Config"
local SET = storage[stName] or {}
storage[stName] = SET
for k, v in pairs({ Enabled = false, Spell = "exura sio", MinHP = 70 }) do
  if SET[k] == nil then SET[k] = v end
end

local panelVisible = false

local uiRow = setupUI([[
Panel
  height: 19

  BotSwitch
    id: title
    anchors.top: parent.top
    anchors.left: parent.left
    width: 130
    text-align: center
    !text: tr('Heal Spell')

  Button
    id: setup
    anchors.top: prev.top
    anchors.left: prev.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
    text: Setup
]])

local uiPanel = setupUI([[
Panel
  height: 75

  Label
    id: lblSpell
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 4
    margin-left: 4
    text: Spell:
    color: #f0a030

  BotTextEdit
    id: spellInput
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2
    margin-left: 4
    margin-right: 4
    height: 17

  Label
    id: lblMin
    anchors.top: prev.bottom
    anchors.left: parent.left
    margin-top: 6
    margin-left: 4
    text: HP% below (cast):
    color: #f0a030

  BotTextEdit
    id: minInput
    anchors.top: prev.bottom
    anchors.left: parent.left
    width: 60
    margin-top: 2
    margin-left: 4
    height: 17

]])
uiPanel:setVisible(false)

-- init UI values
uiPanel.spellInput:setText(SET.Spell)
uiPanel.minInput:setText(tostring(SET.MinHP))

-- callbacks
uiRow.title:setOn(SET.Enabled)
uiRow.title.onClick = function(widget)
  SET.Enabled = not widget:isOn()
  widget:setOn(SET.Enabled)
end

uiRow.setup.onClick = function()
  panelVisible = not panelVisible
  uiPanel:setVisible(panelVisible)
  uiRow.setup:setText(panelVisible and "Close" or "Setup")
end

uiPanel.spellInput.onTextChange = function(_, text)
  SET.Spell = text
end

uiPanel.minInput.onTextChange = function(_, text)
  SET.MinHP = tonumber(text) or SET.MinHP
end

-- macro
macro(250, function()
  if not storage[stName] then return end
  local S = storage[stName]
  if not S.Enabled then return end
    for _, creature in ipairs(g_map.getSpectators(player:getPosition(), false)) do
        if creature:isPlayer() and creature:isPartyMember() and creature:getName() ~= player:getName() and creature:getHealthPercent() <= S.MinHP then
            g_game.talk(S.Spell .. " \"" .. creature:getName() .. "\"")
        end
    end
end)

UI.Separator()