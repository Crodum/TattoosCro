require("ISUI/ISInventoryPaneContextMenu");
local ETPContextMenu = require("ETPUI/ETPContextMenu");

local original = ISInventoryPaneContextMenu.doMakeUpMenu;

function ISInventoryPaneContextMenu.doMakeUpMenu(context, makeup, playerObj)
  original(context, makeup, playerObj);
  -- Get the option created by the original
  local type = makeup:getMakeUpType();
  if type ~= "Tattoo" and type ~= "TattooRemoval" then
    return
  end
  local option = context.options[context.numOptions-1];
  option.name = getText("Tooltip_ETP_TattooParlor")
  ETPContextMenu.doOptionDescription(playerObj, option, option.toolTip);
  local inv = playerObj:getInventory();
  local item = playerObj:getInventory():FindAndReturn("FilledTattooNeedle")
  local acid = playerObj:getInventory():FindAndReturn("AcidBrush");
  option.onSelect = function() ETPContextMenu.Trigger(item, acid, playerObj, playerObj) end
end
