local ETPCommandHandler = {
  ServerCommands = {}
};

function ETPCommandHandler.ServerCommands.Apply(args)
  local specificTarget = getPlayerByOnlineID(args.target);
  if not specificTarget then error("Target doesn't exist?") return end
  local previousTattoo = args.location and specificTarget:getWornItem(args.location);
  if previousTattoo then
    specificTarget:removeWornItem(previousTattoo);
    specificTarget:getInventory():Remove(previousTattoo);
  end
  local newTattoo = InventoryItemFactory.CreateItem(args.tattoo);
  specificTarget:setWornItem(args.location, newTattoo);
  specificTarget:getInventory():AddItem(newTattoo);
  if args.pain then
    local categoryData = MakeUpDefinitions.categories[args.location];
    if not categoryData then return end
    local bodyPart = specificTarget:getBodyDamage():getBodyPart(categoryData.bodyPartType);
    bodyPart:setAdditionalPain(bodyPart:getAdditionalPain() + args.pain);
  end
end

function ETPCommandHandler.ServerCommands.Remove(args)
  local specificTarget = getPlayerByOnlineID(args.target);
  if not specificTarget then error("Target doesn't exist?") return end
  local previousTattoo = args.location and specificTarget:getWornItem(args.location);
  if not previousTattoo then print("Tattoo to remove not found"); return end
  specificTarget:removeWornItem(previousTattoo);
  specificTarget:getInventory():Remove(previousTattoo);
  triggerEvent("OnClothingUpdated", specificTarget);
end

function ETPCommandHandler.onClientCommand(Module, Command, playerObj, args)
  if Module ~= "ElliesTattooParlor" then return end
  sendServerCommand(getPlayerByOnlineID(args.target), "ElliesTattooParlor", Command, args);
end

function ETPCommandHandler.onServerCommand(Module, Command, args)
  if Module ~= "ElliesTattooParlor" then return end

  if ETPCommandHandler.ServerCommands[Command] then
    ETPCommandHandler.ServerCommands[Command](args);
  end
end

if isClient() then Events.OnServerCommand.Add(ETPCommandHandler.onServerCommand); end

if isServer() then Events.OnClientCommand.Add(ETPCommandHandler.onClientCommand); end

-- Just in case some other mod wishes to modify stuff.
return ETPCommandHandler;
