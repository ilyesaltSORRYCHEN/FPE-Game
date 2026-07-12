--!strict

local Players    = game:GetService('Players')
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local UserInputService  = game:GetService('UserInputService')

---Dependencies
local Utilities 	 = require(script.Parent.Utilities)
local SoundUtilities = require(script.Parent.SoundUtilities)
const CONSTANTS 	 = require(ReplicatedStorage.Shared.Constants)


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
function AbilityUtilities.KeepCharacterConstrained(attackerBone : Bone,
	victim : Model,
	offset : CFrame
) : (RigidConstraint?)

	local attackerChar : Model = attackerBone:FindFirstAncestorOfClass("Model")   :: Model ---TODO: This is ass.
	local victimRoot : BasePart = victim:FindFirstChild("HumanoidRootPart", true) :: BasePart
	local victimHum  : Humanoid = victim:FindFirstChildWhichIsA("Humanoid", true) :: Humanoid

	if not victimRoot then
		return nil;
	end; 

	local attackerPlayer : Player = Players:GetPlayerFromCharacter(attackerChar) :: Player
	local attackerRoot: BasePart = attackerChar:FindFirstChild("HumanoidRootPart") :: BasePart
	local attackerHum : Humanoid = attackerChar:FindFirstChild("Humanoid") 		   :: Humanoid


	attackerRoot:SetNetworkOwner(nil)
	victimRoot:SetNetworkOwner(nil)
	victimHum.PlatformStand = true

	---yeah we have to pull this bs or the victim's character
	---spams a running animation at high speed. GREAT IDE GUYS.
	victimRoot.Anchored = true
	task.wait(0.025)
	victimRoot.Anchored = false
	attackerHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)

	task.delay(0.3, function()
		---Alternatively, we can keep network owner to nil.
		attackerRoot:SetNetworkOwner(attackerPlayer)
		attackerHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	end)

	victimRoot.Massless = true

	local RigidConst : RigidConstraint = Instance.new("RigidConstraint")
	local Att1 : Attachment, Att2 : Attachment = Instance.new("Attachment"), Instance.new("Attachment")

	--Setting offsets & parenting.
	Att1.CFrame *=  offset
	Att1.Parent =   attackerBone;
	Att2.Parent =   victimRoot

	--Setting attachments
	RigidConst.Attachment0 = Att1; 
	RigidConst.Attachment1 = Att2

	RigidConst.Parent = victimRoot;

	--return the rigid constraint.
	return RigidConst :: (RigidConstraint);
end;




const HEALING_FLASH = {
	Color = {
		Fill    = Color3.new(0, 1, 0.117647);
		Outline = Color3.new(1, 1, 1)
	};
	Tween = {
		FadeTime = 1
	};
	Transparency = {
		Fill    = 0;
		Outline = 0
	}
};

--[[
	Function used to heal a player/character.
]]
function AbilityUtilities.Heal(victim : Model, healAmount : number, healSound : Sound)
	victim	  = if victim:IsA("Player") then victim.Character :: Model else victim :: Model
	---healSound = healSound or defaultsound :: Sound
	local hum = victim:FindFirstChildWhichIsA("Humanoid")
	local root= victim:FindFirstChild("HumanoidRootPart") :: BasePart

	if hum then
		Utilities:Flash(victim, HEALING_FLASH)
		SoundUtilities.PlaySound(root, healSound, true)
		local healedAmount = math.min(healAmount, hum.MaxHealth - hum.Health)
		hum.Health = math.min(hum.Health + healAmount, hum.MaxHealth)
		return healedAmount
	end
	return 0
end;




---Destroy function for velocityconnections
local function VelocityConnectionDestroy(self : VelocityConnection)
	self._vectorforce:Destroy()
	self._attachment:Destroy()
	self._conn:Disconnect()
end;
--[[
	The general velocity used for abilities.
]]
function AbilityUtilities.DashVelocity(root : BasePart, VelocityType : VelocityType, VelocityForce : number, duration : number?, decay : boolean?) : (VelocityConnection)
	duration = duration or 9999
	local _velocityconn : RBXScriptConnection?
	local camera		= workspace.CurrentCamera :: Camera
	local attachment	= Utilities.Make("Attachment", {Parent = root}) :: Attachment
	local linearVelocity 	= Utilities.Make("LinearVelocity", {Parent = root, Attachment0 = attachment, Enabled = true}) 	:: LinearVelocity
	linearVelocity.MaxForce = math.huge
	linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Line

	local drag = 1
	local now = workspace:GetServerTimeNow()
	local self : VelocityConnection = {
		Destroy 	 = VelocityConnectionDestroy;
		_vectorforce = linearVelocity;
		_attachment  = attachment;
		_conn		 = _velocityconn :: RBXScriptConnection
	}
	_velocityconn = RunService.PreSimulation:Connect(function(dt: number) 
		if ((workspace:GetServerTimeNow() - now) > duration :: number) then 
			self:Destroy()
			return;
		end;
		if decay then 
			drag += .55
		end;
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			root.CFrame =	CFrame.lookAt(root.Position, root.Position + camera.CFrame.LookVector * Vector3.new(1, 0, 1))
		end;
		local FinalVelocity = (VelocityForce * CONSTANTS["Server Settings"].VELOCITY_SCALING - (decay and drag or 0))
		FinalVelocity *= 0.9 ^ (dt * 60)
		linearVelocity.LineDirection = root.CFrame.LookVector
		linearVelocity.LineVelocity  = FinalVelocity

	end)
	self._conn = _velocityconn

	return self 
end;


--[[
	Checks if a target instance is a player or not
	@params TargetInstance Instance
	@return boolean
]]
function AbilityUtilities.CheckIfInstanceIsPlayer(TargetInstance: Instance): boolean
	if TargetInstance:IsA("BasePart") then
		local Character = TargetInstance:FindFirstAncestorOfClass("Model") :: Model
		if not Character then return false end

		local Player = Players:GetPlayerFromCharacter(Character) :: Player
		if Player then
			return true
		end
	end
	return false
end


function AbilityUtilities.CheckIfInstanceHasHumanoid(TargetInstance: Instance): boolean
	local Character = TargetInstance:FindFirstAncestorOfClass("Model") :: Model
	if not Character then return false end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	if Humanoid then return true end
	return false
end

--[[
	Get the closest player from a root part under MaxDistance studs
	@params Root BasePart
	@params MaxDistance number
	@return Player?
]]
function AbilityUtilities.GetClosestPlayerFromRootPart(Root : BasePart, MaxDistance : number): Player?
	local ClosestPlayer = nil :: Player?
	local ClosestDistance = MaxDistance

	for _, Player in Players:GetPlayers() do
		local Character = Player.Character :: Model
		local CurrentPlayerRoot = Character:FindFirstChild("HumanoidRootPart") :: BasePart

		if CurrentPlayerRoot and CurrentPlayerRoot ~= Root then
			local Distance = (Root.Position - CurrentPlayerRoot.Position).Magnitude

			if Distance < ClosestDistance then
				ClosestDistance = Distance
				ClosestPlayer = Player
			end
		end
	end

	return ClosestPlayer
end


--[[
	Get the closest players from a root part under MaxDistance studs
	@params Root BasePart
	@params MaxDistance number
	@return {Player}
]]
function AbilityUtilities.GetClosePlayersFromRootPart(Root : BasePart, MaxDistance : number): {Player}
	local PlayerList = {} :: {Player}

	for _, Player in Players:GetPlayers() do
		local Character = Player.Character :: Model
		local CurrentPlayerRoot = Character:FindFirstChild("HumanoidRootPart") :: BasePart

		if CurrentPlayerRoot and CurrentPlayerRoot ~= Root then
			local Distance = (Root.Position - CurrentPlayerRoot.Position).Magnitude

			if Distance < MaxDistance then
				table.insert(PlayerList, Player)
			end
		end
	end

	return PlayerList
end


--[[
	Get the distance between a player and a root part
	@params Root BasePart
	@params TargetPlayer Player
	@return number
]]
function AbilityUtilities.GetDistanceBetweenPlayerFromRootPart(Root : BasePart, TargetPlayer : Player): number
	local Character = TargetPlayer.Character :: Model
	local CurrentPlayerRoot = Character:FindFirstChild("HumanoidRootPart") :: BasePart

	return (Root.Position - CurrentPlayerRoot.Position).Magnitude
end


--[[
	Get the velocity from a root part
	@params Root BasePart
	@params IgnoredSource string?
	@return Vector3
]]
function AbilityUtilities.GetCurrentVelocity(Root : BasePart, IgnoredSource: string?): Vector3
	local Character = Root.Parent
	if not Character then
		return Vector3.zero
	end

	local Velocity = Vector3.zero
	for _, Object in ipairs(Character:GetDescendants()) do
		local Source = Object:GetAttribute("MovementSource")
		if Source and Source == IgnoredSource then continue end

		if Object:IsA("BodyVelocity") then
			Velocity += Object.Velocity

		elseif Object:IsA("LinearVelocity") and Object.Enabled then
			Velocity += Object.VectorVelocity
		end
	end

	return Velocity
end


type BeamData = {
	Width0: number,
	Width1: number,
	Origin: BasePart,
	Target: BasePart,
	Textures: string,
	TexturesMode: Enum.TextureMode,
	TextureLength : number,
	TextureSpeed : number
}

function AbilityUtilities.CreateBeamVFX(beamData: BeamData) : Beam
	local Beam = Instance.new("Beam")
	Beam.Enabled = true
	Beam.Transparency = NumberSequence.new(0)
	Beam.Width0 = beamData.Width0
	Beam.Width1 = beamData.Width1
	Beam.Brightness = 10
	Beam.LightEmission = 1
	Beam.LightInfluence = 0
	Beam.Parent = beamData.Origin
	Beam.Color = ColorSequence.new(Color3.fromRGB(0, 216, 25))
	Beam.Texture = beamData.Textures
	Beam.TextureMode = beamData.TexturesMode
	Beam.TextureLength = beamData.TextureLength
	Beam.TextureSpeed = beamData.TextureSpeed
	Beam.FaceCamera = true
	Beam.Attachment0 = Instance.new("Attachment", beamData.Origin)
	Beam.Attachment1 = Instance.new("Attachment", beamData.Target)

	return Beam
end


type ParticleEmitterData = {
	Brightness : number,
	Textures: string,
	Rate: number,
	Speed: NumberRange,
	Lifetime : NumberRange,
	Parent : any,
	ZOffset : number
}

function AbilityUtilities.CreateParticleEmitterVFX(ParticleEmitterData: ParticleEmitterData) : ParticleEmitter
	local ParticleEmitter = Instance.new("ParticleEmitter")
	ParticleEmitter.Enabled = true
	ParticleEmitter.Color = ColorSequence.new(Color3.fromRGB(0, 216, 25))
	ParticleEmitter.Brightness = ParticleEmitterData.Brightness
	ParticleEmitter.LightEmission = 1
	ParticleEmitter.LightInfluence = 0
	ParticleEmitter.Orientation = Enum.ParticleOrientation.FacingCamera
	ParticleEmitter.Texture = ParticleEmitterData.Textures
	ParticleEmitter.Transparency = NumberSequence.new(0)
	ParticleEmitter.Lifetime = ParticleEmitterData.Lifetime
	ParticleEmitter.Rate = ParticleEmitterData.Rate
	ParticleEmitter.Speed = ParticleEmitterData.Speed
	ParticleEmitter.ZOffset = ParticleEmitterData.ZOffset
	ParticleEmitter.EmissionDirection = Enum.NormalId.Top
	ParticleEmitter.SpreadAngle = Vector2.new(0, 0)
	ParticleEmitter.Parent = ParticleEmitterData.Parent

	return ParticleEmitter
end


type VelocityConnection = {
	Destroy 	 : (self : VelocityConnection) -> ();
	read _vectorforce : LinearVelocity;
	read _attachment  : Attachment;
	_conn 		 : RBXScriptConnection
} 
export type VelocityType = "Follow Camera" | "Follow Mouse" | "Omnidirectional Follow Mouse" | "Omnidirectional Follow Camera";

return AbilityUtilities
