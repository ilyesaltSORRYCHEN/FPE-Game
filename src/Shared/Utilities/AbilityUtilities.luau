--!strict

local Players    = game:GetService('Players')
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local UserInputService  = game:GetService('UserInputService')

---Dependencies
local Utilities = require(script.Parent.Utilities)
const CONSTANTS = require(ReplicatedStorage.Shared.Constants)


---Cached functions
---local cframeNew = CFrame.new

--[[
	Library of some ability utilties.
	
	author: @cpuregister (@chenerations on cord)
]]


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




---Destroy function for velocityconnections
local function VelocityConnectionDestroy(self : VelocityConnection)
	self._vectorforce:Destroy()
	self._attachment:Destroy()
	self._conn:Disconnect()
end;

--[[

]]
function AbilityUtilities.DashVelocity(root : BasePart, VelocityType : VelocityType, VelocityForce : number, duration : number?) : (VelocityConnection)
	duration = duration or 9999
	local _velocityconn : RBXScriptConnection?
	local camera		= workspace.CurrentCamera :: Camera
	local attachment	= Utilities.Make("Attachment", {Parent = root}) :: Attachment
	local linearVelocity 	= Utilities.Make("LinearVelocity", {Parent = root, Attachment0 = attachment, Enabled = true}) 	:: LinearVelocity
	linearVelocity.MaxForce = math.huge
	linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	
	local self : VelocityConnection = {
		Destroy 	 = VelocityConnectionDestroy;
		_vectorforce = linearVelocity;
		_attachment  = attachment;
		_conn		 = _velocityconn :: RBXScriptConnection
	}

	local now = workspace:GetServerTimeNow()
	_velocityconn = RunService.Heartbeat:Connect(function(a0: number) 
		if ((workspace:GetServerTimeNow() - now) > duration :: number) then 
			self:Destroy()
			return;
		end;
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			root.CFrame =	CFrame.lookAt(root.Position, root.Position + camera.CFrame.LookVector * Vector3.new(1, 0, 1))
		end;
		
		linearVelocity.LineDirection = root.CFrame.LookVector
		linearVelocity.LineVelocity  = VelocityForce * CONSTANTS["Server Settings"].VELOCITY_SCALING
	end)
	
	self._conn = _velocityconn

	return self 
end;


type VelocityConnection = {
	Destroy 	 : (self : VelocityConnection) -> ();
	_vectorforce : LinearVelocity;
	_attachment  : Attachment;
	_conn 		 : RBXScriptConnection
} 
type VelocityType = "Follow Camera" | "Follow Mouse" | "Omnidirectional Follow Mouse" | "Omnidirectional Follow Camera";

return AbilityUtilities
