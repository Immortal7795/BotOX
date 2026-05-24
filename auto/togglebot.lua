--[[
 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
   ___ __  __ __  __  ___  ___ _____ _   _       ___ ___  ___  ___ ___ 
  |_ _|  \/  |  \/  |/ _ \| _ \_   _/_\ | |     / __/ _ \|   \| __/ __|
   | || |\/| | |\/| | (_) |   / | |/ _ \| |__  | (_| (_) | |) | _|\__ \
  |___|_|  |_|_|  |_|\___/|_|_\ |_/_/ \_\____|  \___\___/|___/|___|___/
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub:  https://github.com/Immortal7795
  Discord: immortal243535

  Description: OTCv8 separate icons - CaveBot & TargetBot on/off
  Version:     1.2.0
]]--

local cavebot_icon   = 3079    
local targetbot_icon = 666   

addIcon("cavebot", { item = cavebot_icon, switchable = true }, function(widget, enabled)
  if enabled then CaveBot.setOn() else CaveBot.setOff() end
  info(enabled and "CaveBot ON" or "CaveBot OFF")
end)

addIcon("targetbot", { item = targetbot_icon, switchable = true }, function(widget, enabled)
  if enabled then TargetBot.setOn() else TargetBot.setOff() end
  info(enabled and "TargetBot ON" or "TargetBot OFF")
end)