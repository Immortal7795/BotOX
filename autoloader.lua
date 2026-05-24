setDefaultTab("A")
local configName = modules.game_bot.contentsPanel.config:getCurrentOption().text

local configFiles = g_resources.listDirectoryFiles("/bot/" .. configName .. "/auto", true, false)

for i, file in ipairs(configFiles) do
  local ext = file:split(".")
  if ext[#ext]:lower() == "ui" or ext[#ext]:lower() == "otui" then
    g_ui.importStyle(file)
  end
end

for i, file in ipairs(configFiles) do
  local ext = file:split(".")
  if ext[#ext]:lower() == "lua" then
   	loadScript(file)
  end
end

local function loadScript(name)
  return dofile("/Custom/" .. name .. ".lua")
end