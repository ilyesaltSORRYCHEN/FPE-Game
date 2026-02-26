--!strict
local AbilityHelper = {}

--[[
	Keeps a character constrained to a bone, with an optional given offset.
]]
function AbilityHelper.KeepCharacterConstrained(AttackerBone : Bone,
	Victim : Model,
	Offset : CFrame
) : (RigidConstraint?)
	local VictimRoot : BasePart = Victim:FindFirstChild("HumanoidRootPart", true) :: BasePart
	
	if not VictimRoot then
		return nil;
	end; 
	
	local RigidConst : RigidConstraint = Instance.new("RigidConstraint")
	local Att1 : Attachment, Att2 : Attachment = Instance.new("Attachment"), Instance.new("Attachment")
	
	Att1.CFrame *=  Offset
	Att1.Parent = AttackerBone;
	Att2.Parent = VictimRoot
	
	RigidConst.Attachment0 = Att1; 
	RigidConst.Attachment1 = Att2
	
	RigidConst.Parent = VictimRoot;
	
	return RigidConst :: (RigidConstraint);
end;



return AbilityHelper
