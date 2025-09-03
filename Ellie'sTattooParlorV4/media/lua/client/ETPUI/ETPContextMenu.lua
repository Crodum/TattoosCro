local ETPTattooUI = require("ETPUI/ETPTattooUI");

local ETPContextMenu = {};
function ETPContextMenu.Trigger(item, acid, actor, target)
    local handler = item or InventoryItemFactory.CreateItem("ElliesTattooParlor.FilledTattooNeedle");
    ETPTattooUI:new(handler, item, acid, actor, target);
end

function ETPContextMenu.getOtherPlayer(worldobjects)
  local square = nil;
  for i, v in ipairs(worldobjects) do
      local movingObjects = v:getSquare():getMovingObjects()
      square = v:getSquare();
      for i = 0, movingObjects:size() - 1 do
          local o = movingObjects:get(i)
          if instanceof(o, "IsoPlayer") then
              return o;
          end
      end
  end
  if not square then return end
  for x=square:getX()-1,square:getX()+1 do
      for y=square:getY()-1,square:getY()+1 do
          local sq = getCell():getGridSquare(x,y,square:getZ());
          if sq then
              for i=0,sq:getMovingObjects():size()-1 do
                  local o = sq:getMovingObjects():get(i)
                  if instanceof(o, "IsoPlayer") and (o ~= playerObj) then
                      return o;
                  end
              end
          end
      end
  end
end

function ETPContextMenu.doOptionDescription(playerObj, option, tooltip)
  if not playerObj then return end
  local inv = playerObj:getInventory();
  local item = inv:FindAndReturn("FilledTattooNeedle");
  local acid = inv:FindAndReturn("AcidBrush");
  local description = getText("Tooltip_ETP_TooltipParlor");
  if not item then
    local itemName = InventoryItemFactory.CreateItem("ElliesTattooParlor.FilledTattooNeedle"):getDisplayName();
    description = description .. " <BR> <ORANGE> " .. getText("Tooltip_ETP_MissingToAdd", itemName);
  end
  if not acid then
    local itemName = InventoryItemFactory.CreateItem("ElliesTattooParlor.AcidBrush"):getDisplayName();
    description = description .. " <LINE> <ORANGE> " .. getText("Tooltip_ETP_MissingToRemove", itemName);
  end
  if tooltip then
    tooltip.description = description .. " <BR> <RED> " .. tooltip.description;
  else
    option.toolTip = ISToolTip:new();
    option.toolTip:initialise()
    option.toolTip:setVisible(false)
    option.toolTip.description = description;
  end
end

-- Creating the function for a context menu to populate when clicking on another player.
function ETPContextMenu.createContextMenu(player, context, worldobjects)
    local playerObj = getSpecificPlayer(player)
    local otherPlayer = ETPContextMenu.getOtherPlayer(worldobjects);
    if not otherPlayer then return end;
    -- First a check to assure player is another player.
    local item = playerObj:getInventory():FindAndReturn("FilledTattooNeedle")
    local acid = playerObj:getInventory():FindAndReturn("AcidBrush");
    if otherPlayer and otherPlayer ~= playerObj and not otherPlayer:isAsleep() then
        -- Create an option in the right-click context menu.
        local option = context:addOption(getText("Tooltip_ETP_TattooParlor"), worldobjects, function() ETPContextMenu.Trigger(item, acid, playerObj, otherPlayer) end)
        local description = "";
        -- Distance Check
        if math.abs(playerObj:getX() - otherPlayer:getX()) > 2 or math.abs(playerObj:getY() - otherPlayer:getY()) > 2 then
          description = " <BR> <RED> " .. getText("ContextMenu_GetCloser", "");
          option.notAvailable = true;
        end

        option.toolTip = ISToolTip:new();
        option.toolTip:initialise()
  			option.toolTip:setVisible(false)
        option.toolTip.description = description;
        ETPContextMenu.doOptionDescription(playerObj, option, option.toolTip);
    end



end

Events.OnPreFillWorldObjectContextMenu.Add(ETPContextMenu.createContextMenu)

return ETPContextMenu;
