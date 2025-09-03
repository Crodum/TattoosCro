require "TimedActions/ISBaseTimedAction"

local ETPRemovingTattoo = ISBaseTimedAction:derive("ETPRemovingTattoo");

function ETPRemovingTattoo:isValid() -- Check if the action can be done
  local valid = self.item and true;
  if math.abs(self.character:getX() - self.target:getX()) > 2 or math.abs(self.character:getY() - self.target:getY()) > 2 then
    valid = false;
  end
  return valid;
end

function ETPRemovingTattoo:update() -- Trigger every game update when the action is perform
  self.character:faceThisObject(self.target) -- this should make the artist face the person they are working on
end

function ETPRemovingTattoo:waitToStart() -- Wait until return false
  self.character:faceThisObject(self.target); -- face target
  return self.character:shouldBeTurning() --wait untill the player is facing the 2nd player
end

function ETPRemovingTattoo:start() -- Trigger when the action start
  self:setActionAnim("MedicalCheck") -- will do a medical check animation for now
  self.character:getEmitter():playSound("Removingsound") -- change my sound to a needle sound
  self.character:faceThisObject(self.target) -- this should make the artist face the person they are working on
  self.character:reportEvent("Apply") -- change this to start after clicking apply
end

function ETPRemovingTattoo:stop() -- Trigger if the action is cancel
  ISBaseTimedAction.stop(self);
end

function ETPRemovingTattoo:perform()
  ISBaseTimedAction.perform(self);
  self.item:Use();
  -- EMUU stuff
  if not isClient() and not isServer() then
    local item = self.target:getWornItem(self.tattooLocation);
    if not item then print("Missing Tattoo to remove"); return end
    self.target:removeWornItem(item);
    self.target:getInventory():Remove(item);
    triggerEvent("OnClothingUpdated", self.target);
  else
    sendClientCommand(self.character, "ElliesTattooParlor", "Remove",
      {actor = self.character:getOnlineID(), target = self.target:getOnlineID(),
      location = self.tattooLocation}
    );
  end
end

function ETPRemovingTattoo:new(character, otherCharacter, tattooLocation, item) -- What to call in you code
  local o = {};
  setmetatable(o, self);
  self.__index = self;
  o.target = otherCharacter;
  o.tattooLocation = tattooLocation;
  o.character = character;
  o.maxTime = 300; -- Time take by the action
  o.stopOnWalk = true
  o.stopOnRun = true
  o.forceProgressBar = true
  o.item = item;
  if o.character:isTimedActionInstant() then o.maxTime = 1; end
  return o;
end

return ETPRemovingTattoo;
