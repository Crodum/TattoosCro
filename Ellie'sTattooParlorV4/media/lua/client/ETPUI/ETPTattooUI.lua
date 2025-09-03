local AddTattooAction = require("TimedActions/ETPAddingTattoo");
local RemoveTattooAction = require("TimedActions/ETPRemovingTattoo");

local EMUU = ISMakeUpUI:derive("ElliesTattooUI");

function EMUU:updateDesc()
  local desc = SurvivorFactory:CreateSurvivor();
  desc:setForename("ElliesTattoo");
  desc:setSurname("ParlorDummy");
  local f = self.target:isFemale();
  desc:setFemale(f);

  local v = desc:getHumanVisual();
  local tv = self.target:getHumanVisual();
  v:setSkinTextureIndex(tv:getSkinTextureIndex());
  v:setBeardModel(tv:getBeardModel());
  v:setBeardColor(tv:getBeardColor());
  v:setHairModel(tv:getHairModel());
  v:setHairColor(tv:getHairColor());

  if self.target:isLocalPlayer() then
    -- Local player, we do it like makeup does
    local wornItems = self.target:getWornItems();
    for i=0, wornItems:size()-1 do
      local item = wornItems:get(i):getItem();
      if luautils.stringEnds(item:getBodyLocation(), "_Tattoo") then
        desc:setWornItem(item:getBodyLocation(), item);
      end
    end
  else
    -- Not a local player, so we need a different approach!
    local targetItemVisuals = self.target:getItemVisuals();
    for i=0, targetItemVisuals:size()-1 do
      local itemVisual = targetItemVisuals:get(i);
      local scriptItem = itemVisual:getScriptItem();
      local bodyLocation = scriptItem:getBodyLocation();
      if bodyLocation and luautils.stringEnds(bodyLocation, "_Tattoo") then
        local item = InventoryItemFactory.CreateItem(itemVisual:getItemType());
        if item then
          desc:setWornItem(bodyLocation, item);
        end
      end
    end
  end


  self.desc = desc;
  return desc;
end

function EMUU:new(handler, item, acid, actor, target)
  local o = ISMakeUpUI.new(self, 0, 0, handler, actor);
  o.actor = actor;
  o.target = target;
  o.needle = item;
  o.acid = acid;
  o:updateDesc();
  o:initialise();
  o:addToUIManager();
  -- Enable Controller
  if JoypadState.players[o.playerNum+1] then
    o.prevFocus = JoypadState.players[o.playerNum+1].focus;
    JoypadState.players[o.playerNum+1].focus = o;
  end
  return o;
end

function EMUU:updateAvatar()
  if self.needsUpdateAvatar then self.avatarPanel:setSurvivorDesc(self.desc); end
end

function EMUU:onSelectMakeUp()
  self.add.enable = false;
  local selected = self.comboMakeup.options[self.comboMakeup.selected].data;
  if not selected then return; end
  local makeup = InventoryItemFactory.CreateItem(selected.item);
  self.previousMakeUp = self.desc:getWornItem(makeup:getBodyLocation());
  self.desc:setWornItem(makeup:getBodyLocation(), makeup);
  self.makeUpSelected = makeup;
  -- TODO: check if we need to remove the previous tattoo first
  if self.needle then
    self.add.enable = true;
    self.add.tooltip = nil;
  else
    self.add.tooltip = getText("Tooltip_ETP_MissingToRemove", self.item:getDisplayName());
  end
  self.needsUpdateAvatar = true;
end

function EMUU:displayBodyPart(cat)
  if cat then
    self.avatarPanel:setDirection(IsoDirections.S);
    if cat.avatarDirection then
      self.avatarPanel:setDirection(cat.avatarDirection);
    else
      self.avatarPanel:setDirection(IsoDirections.S);
    end
  end
  return ISMakeUpUI.displayBodyPart(self, cat);
end

function EMUU:initRemoveMakeUpCombo()
  self.remove.enable = false;
  self.removeMakeupCombo:clear();
  self.removeMakeupCombo.selected = 1;
  self.removeMakeupCombo.disabled = true;
  self.removeMakeupCombo:addOptionWithData(getText("IGUI_SelectMakeUp"), nil);
  for i=0, self.desc:getWornItems():size()-1 do
    local item = self.desc:getWornItems():get(i):getItem();
    if luautils.stringEnds(item:getBodyLocation(), "_Tattoo") then
      for _,makeup in ipairs(MakeUpDefinitions.makeup) do
        if makeup.item == item:getFullType() then
          local name = getText("MakeUpType_" .. makeup.name);
          self.removeMakeupCombo:addOptionWithData(name, {item=item, makeup=makeup});
          break;
        end
      end
    end
  end
  if #self.removeMakeupCombo.options > 1 then
    self.removeMakeupCombo.disabled = false;
  end
  self.removeMakeupCombo:setWidthToOptions(120);
end

function EMUU:reinit()
  if self.makeUpSelected then
    self.desc:setWornItem(self.makeUpSelected:getBodyLocation(), nil);
    self.makeUpSelected = nil;
  end
  if self.previousMakeUp then
    self.desc:setWornItem(self.previousMakeUp:getBodyLocation(), self.previousMakeUp);
  end
  self:reinitCombos();
  self.needsUpdateAvatar = true;
  self.needsUpdateLayout = true;
end

-- in the ParlorISMakeUpUI.lua
function EMUU:onApplyMakeUp()
  if not self.makeUpSelected then return end
  ISTimedActionQueue.add(AddTattooAction:new(self.actor, self.target,
    self.location.options[self.location.selected].data.category,
    self.comboMakeup.options[self.comboMakeup.selected].data.item,
    self.needle
  ));
  self:removeFromUIManager();
end

function EMUU:onRemoveMakeUp()
  local selected = self.removeMakeupCombo.options[self.removeMakeupCombo.selected].data;
  if not selected then return end
  ISTimedActionQueue.add(
    RemoveTattooAction:new(self.actor, self.target,
      selected.item:getBodyLocation(),
      self.acid
    )
  );
  self:removeFromUIManager(); -- we close ui for now
end

function EMUU:onSelectLocation()
  -- remove previous selected makeup
	if self.makeUpSelected then
		self.desc:setWornItem(self.makeUpSelected:getBodyLocation(), self.previousMakeUp);
		self.needsUpdateAvatar = true;
		self.makeUpSelected = nil;
	end
	self.comboMakeup:clear();
	self.comboMakeup.selected = 1;
	local selected = self.location.options[self.location.selected].data;
	-- selected the default "Select a body location" option
	if not selected then
		self.comboMakeup.disabled = true;
		self:displayBodyPart(nil);
		self.comboMakeup:addOption(getText("IGUI_SelectBodyLocation"));
		self.comboMakeup:setWidthToOptions(120);
		return;
	end

	self:displayBodyPart(selected);
	-- do the makeup combo depending on item used to make makeup
	self.comboMakeup:addOption(getText("IGUI_SelectMakeUp"));
	for i,v in ipairs(MakeUpDefinitions.makeup) do
		if v.category == selected.category and v.makeuptypes[self.item:getMakeUpType()] then
			local name = getText("MakeUpType_" .. v.name)
			self.comboMakeup:addOptionWithData(name, v);
		end
	end
	self.comboMakeup.selected = 1;
	self.comboMakeup.disabled = false;
	self.comboMakeup:setWidthToOptions(120);
end

function EMUU:update()
  -- TODO: check distance between character and target?
  if math.abs(self.actor:getX() - self.target:getX()) > 2 or math.abs(self.actor:getY() - self.target:getY()) > 2 then
    return self:close();
  end
  ISCollapsableWindowJoypad.update(self);
  self:updateAvatar();
  if self.needsUpdateLayout then
    self.needsUpdateLayout = false;
    self:updateLayout();
  end
end

function EMUU:close()
  -- return to previous controller focus
  if JoypadState.players[self.playerNum+1] then
    setJoypadFocus(self.playerNum, self.prevFocus);
  end
  self:removeFromUIManager();
end

function EMUU:onSelectRemoveMakeUp()
  ISMakeUpUI.onSelectRemoveMakeUp(self);
  if self.acid then
    self.remove.enable = true;
    self.remove.tooltip = nil;
  else
    self.remove.enable = false;
    local ttitem = InventoryItemFactory.CreateItem("ElliesTattooParlor.AcidBrush"):getDisplayName();
    self.remove.tooltip = getText("Tooltip_ETP_MissingToRemove", ttitem);
  end
end

function EMUU:createChildren()
	local res = ISMakeUpUI.createChildren(self);
	self.location.onChange = self.onSelectLocation;
	self.comboMakeup.onChange = self.onSelectMakeUp;
	self.add.onclick = self.onApplyMakeUp;
	self.removeMakeupCombo.onChange = self.onSelectRemoveMakeUp;
	self.remove.onclick = self.onRemoveMakeUp;
	self.avatarPanel:setSurvivorDesc(self.desc);
	return res;
end

return EMUU;
