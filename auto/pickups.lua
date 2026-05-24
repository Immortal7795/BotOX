--[[
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
   ___ __  __ __  __  ___  ___ _____ _   _       ___ ___  ___  ___ ___ 
  |_ _|  \/  |  \/  |/ _ \| _ \_   _/_\ | |     / __/ _ \|   \| __/ __|
   | || |\/| | |\/| | (_) |   / | |/ _ \| |__  | (_| (_) | |) | _|\__ \
  |___|_|  |_|_|  |_|\___/|_|_\ |_/_/ \_\____|  \___\___/|___/|___|___/
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub:  https://github.com/Immortal7795
  Discord: immortal243535

  Description: pickup items around you, based on a list of item ids and a range to check for items. You can also set it up to pickup items directly to your containers.
  Version:     1.0.1
]]--

storage.pickupItems = storage.pickupItems or {}
storage.pickupCheckPos = storage.pickupCheckPos or 10

if type(storage.pickupItems) ~= "table" or #storage.pickupItems == 0 then
  storage.pickupItems = {{id = 36081}}
end

g_ui.importStyleFromString([[
PickupSettings < MainWindow
  !text: tr('Pickup Settings')
  color: #00FFFF
  size: 220 200
  @onEscape: self:hide()

  UILabel
    anchors.top: parent.top
    anchors.left: parent.left
    text: Check Range (SQM):
    margin-top: 5

  BotTextEdit
    id: checkPos
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 3

  UILabel
    anchors.top: prev.bottom
    anchors.left: parent.left
    text: Items to Pick Up:
    margin-top: 10

  BotContainer
    id: itemsList
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: close.top
    margin-top: 3
    margin-bottom: 5

  Button
    id: close
    size: 60 21
    !text: tr('Close')
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    @onClick: self:getParent():hide()
]])

local ui = setupUI([[
Panel
  height: 19

  BotSwitch
    id: title
    anchors.top: parent.top
    anchors.left: parent.left
    text-align: center
    width: 130
    !text: tr('Pickup Items')

  Button
    id: setup
    anchors.top: prev.top
    anchors.left: prev.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
    text: Setup
]])

storage.pickupEnabled = storage.pickupEnabled or false
ui.title:setOn(storage.pickupEnabled)
ui.title.onClick = function(widget)
  storage.pickupEnabled = not storage.pickupEnabled
  widget:setOn(storage.pickupEnabled)
end

ui.setup.onClick = function()
  local w = UI.createWindow('PickupSettings')

  w.checkPos:setText(tostring(storage.pickupCheckPos))
  w.checkPos.onTextChange = function(_, text)
    storage.pickupCheckPos = tonumber(text) or 10
  end

  UI.Container(function(_, items)
    storage.pickupItems = items
  end, true, nil, w.itemsList)

  w.itemsList:setItems(storage.pickupItems)

  w:show()
  w:raise()
  w:focus()
end

macro(500, function()
  if not storage.pickupEnabled then return end
  if #storage.pickupItems == 0 then return end

  local ids = {}
  for _, item in ipairs(storage.pickupItems) do
    table.insert(ids, item.id)
  end

  local range = storage.pickupCheckPos
  for x = -range, range do
    for y = -range, range do
      local tile = g_map.getTile({x = posx() + x, y = posy() + y, z = posz()})
      if tile then
        for _, item in pairs(tile:getThings()) do
          if table.find(ids, item:getId()) then
            for _, container in pairs(getContainers()) do
              g_game.move(item, container:getSlotPosition(container:getItemsCount()), item:getCount())
            end
          end
        end
      end
    end
  end
end)