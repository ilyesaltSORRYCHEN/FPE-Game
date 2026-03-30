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
	
	local AttackerChar : Model = AttackerBone:FindFirstAncestorOfClass("Model")   :: Model
	local VictimRoot : BasePart = Victim:FindFirstChild("HumanoidRootPart", true) :: BasePart
	local VictimHum  : Humanoid = Victim:FindFirstChildWhichIsA("Humanoid", true) :: Humanoid

	if not VictimRoot then
		return nil;
	end; 
	
	local AttackerPlayer : Player = Players:GetPlayerFromCharacter(AttackerChar) :: Player

	--Creating instances.
	local AttackerRoot: BasePart = AttackerChar:FindFirstChild("HumanoidRootPart") :: BasePart
	local AttackerHum : Humanoid = AttackerChar:FindFirstChild("Humanoid") 		   :: Humanoid

	
	AttackerRoot:SetNetworkOwner(nil)
	VictimRoot:SetNetworkOwner(nil)
	VictimHum.PlatformStand = true

	VictimRoot.Anchored = true
	task.wait(0.025)
	VictimRoot.Anchored = false
	AttackerHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)

	task.delay(0.3, function()
		---Alternatively, we can keep network owner to nil.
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
function AbilityUtilities.SetVelocity(Character : Model, VelocityType : VelocityType, VelocityForce : number)


end;



type VelocityType = "Follow Camera" | "Follow Mouse";

return AbilityUtilities
