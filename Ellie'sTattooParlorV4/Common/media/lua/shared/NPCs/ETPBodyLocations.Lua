local ETPBodyLocations = {};

function ETPBodyLocations:addTattooLocation(tattooLocation)
  local group = BodyLocations.getGroup("Human");
  local list = getClassFieldVal(group, getClassField(group, 1));
  local tattooItem = group:getOrCreateLocation(tattooLocation);
  list:remove(tattooItem);
  list:add(0, tattooItem);
end

ETPBodyLocations:addTattooLocation("Face_Tattoo", BodyPartType.Head, 1.3);
ETPBodyLocations:addTattooLocation("UpperBody_Tattoo", BodyPartType.Torso_Upper, 1);
ETPBodyLocations:addTattooLocation("LowerBody_Tattoo", BodyPartType.Torso_Lower, 1.2);
ETPBodyLocations:addTattooLocation("LeftArm_Tattoo", BodyPartType.UpperArm_L, 1.1);
ETPBodyLocations:addTattooLocation("RightArm_Tattoo", BodyPartType.UpperArm_R, 1.1);
ETPBodyLocations:addTattooLocation("LeftLeg_Tattoo", BodyPartType.UpperLeg_L, 1);
ETPBodyLocations:addTattooLocation("RightLeg_Tattoo", BodyPartType.UpperLeg_R, 1);
ETPBodyLocations:addTattooLocation("Back_Tattoo", BodyPartType.Torso_Upper, 1);

return ETPBodyLocations;
