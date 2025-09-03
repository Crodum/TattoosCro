require "TimedActions/ISBaseTimedAction"

local ETPAddingTattoo = ISBaseTimedAction:derive("ETPAddingTattoo");

function ETPAddingTattoo:isValid() -- Check if the action can be done
  local valid = self.item and true;
  if math.abs(self.character:getX() - self.target:getX()) > 2 or math.abs(self.character:getY() - self.target:getY()) > 2 then
    valid = false;
  end
  return valid;
end

function ETPAddingTattoo:update() -- Trigger every game update when the action is perform
  self.character:faceThisObject(self.target) -- this should make the artist face the person they are working on
  local categoryData = MakeUpDefinitions.categories[self.tattooLocation];
  if not categoryData then return end;
  local modifier = categoryData.tattooModifier or 1;

  if self.target:isLocalPlayer() then
    local bodyPart = self.target:getBodyDamage():getBodyPart(categoryData.bodyPartType);
    bodyPart:setAdditionalPain(bodyPart:getAdditionalPain() + 0.1 * modifier);
  else -- because we can't just modifiy networked characters
    self.painToTransmit = self.painToTransmit + 0.1 * modifier;
  end

end

function ETPAddingTattoo:waitToStart() -- Wait until return false
  self.character:faceThisObject(self.target); -- face target
  return self.character:shouldBeTurning() --wait untill the player is facing the 2nd player
end

function ETPAddingTattoo:start() -- Trigger when the action start
  self:setActionAnim("BlowTorch")
  self:setOverrideHandModels(self.item:getStaticModel(), nil); 
  self.sound = self.character:getEmitter():playSound("NeedleBuzzing")
  local radius = 20 * self.character:getWeldingSoundMod()
  addSound(self.character, self.character:getX(), self.character:getY(), self.character:getZ(), radius, radius)
end

function ETPAddingTattoo:stop() -- Trigger if the action is cancel
	if self.sound then
		self.character:getEmitter():stopSound(self.sound)
		self.sound = nil
	end
    ISBaseTimedAction.stop(self);
end

function ETPAddingTattoo:perform()
  if self.sound then
    self.character:getEmitter():stopSound(self.sound)
    self.sound = nil
end
ISBaseTimedAction.perform(self);
self.item:Use();
  -- EMUU stuff
  if self.target:isLocalPlayer() then
    local item = InventoryItemFactory.CreateItem(self.tattooToApply);
    self.target:setWornItem(self.tattooLocation, item);
    self.target:getInventory():AddItem(item);
  else
    sendClientCommand(self.character, "ElliesTattooParlor", "Apply", {
      actor = self.character:getOnlineID(), target = self.target:getOnlineID(),
      location = self.tattooLocation, tattoo = self.tattooToApply, pain = self.painToTransmit}
    );
  end
end

function ETPAddingTattoo:new(character, otherCharacter, tattooLocation, tattoo, item) -- What to call in you code
  local o = {};
  setmetatable(o, self);
  self.__index = self;
  o.target = otherCharacter;
  o.tattooToApply = tattoo;
  o.tattooLocation = tattooLocation;
  o.character = character;
  o.maxTime = 750; -- Time take by the action
  o.stopOnWalk = true
  o.stopOnRun = true
  o.painToTransmit = 0;
  o.forceProgressBar = true
  o.item = item;
  if o.character:isTimedActionInstant() then o.maxTime = 1; end
  return o;
end

return ETPAddingTattoo;
