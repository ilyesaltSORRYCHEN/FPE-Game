--!strict
local Players = game:GetService('Players')
local AbilityUtilities = {}

--[[
	Keeps a character constrained to a bone, with an optional given offset.
]]
function AbilityUtilities.KeepCharacterConstrained(AttackerBone : Bone,
	Victim : Model,
	Offset : CFrame
) : (RigidConstraint?)
	local VictimRoot : BasePart = Victim:FindFirstChild("HumanoidRootPart", true) :: BasePart
	local VictimHum  : Humanoid = Victim:FindFirstChildWhichIsA("Humanoid", true) :: Humanoid
	
	if not VictimRoot then
		return nil;
	end; 
	local AttackerPlayer : Player? = Players:GetPlayerFromCharacter(AttackerBone:FindFirstAncestorOfClass("Model")) :: Player?
	
	--Creating instances.
	local AttackerRoot = AttackerPlayer.Character:FindFirstChild("HumanoidRootPart")
	local AttackerHum : Humanoid = AttackerPlayer.Character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	
	
	AttackerRoot:SetNetworkOwner(nil)
	VictimRoot:SetNetworkOwner(nil)
	VictimHum.PlatformStand = true
	
	Victim.HumanoidRootPart.Anchored = true
	task.wait(0.025)
	Victim.HumanoidRootPart.Anchored = false
	AttackerHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	task.delay(0.3, function()
	
		--[[
			Alternatively, we can keep network owner to nil.
		]]
		AttackerRoot:SetNetworkOwner(AttackerPlayer)
		AttackerHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	end)
	VictimRoot.Massless = true
	
	local RigidConst : RigidConstraint = Instance.new("RigidConstraint")
	local Att1 : Attachment, Att2 : Attachment = Instance.new("Attachment"), Instance.new("Attachment")

	--Setting offsets & parenting.
	Att1.CFrame *=  Offset
	Att1.Parent =   AttackerBone;
	Att2.Parent =   VictimRoot
	
	--Setting attachments
	RigidConst.Attachment0 = Att1; 
	RigidConst.Attachment1 = Att2
	
	RigidConst.Parent = VictimRoot;

	--return the rigid constraint.
	return RigidConst :: (RigidConstraint);
end;


--TODO : Finish
function AbilityUtilities.SetVelocity(Character : Model, VelocityType : VelocityType)
	
	
end;



type VelocityType = "";

return AbilityUtilities
