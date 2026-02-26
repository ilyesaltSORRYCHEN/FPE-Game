--!strict
type SonicAnimations = "Run" | "Walk" | "Fall" | "Idle" | "Dodge1" | "Dodge2" | "Dropkick" | "Hitted" | "Jump" | "Roll" | "Strangled" | "Brake" | "Dash" | "Peelout"

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService		= game:GetService('RunService')

local Shared			= ReplicatedStorage.Shared

local SharedTypes		= require(Shared.SharedTypes)
local SoundUtilities	= require(Shared.Assets.Actors.Components.SoundUtilities)
local Utilities			= require(Shared.Libraries.Utilities)
local Movement			= require(Shared.Assets.Actors.Components.Movement)
local FlashObjects		= require(Shared.SharedObjects.FlashInfoObjects)

local Plr				= game.Players.LocalPlayer :: Player
local Cam				= workspace.CurrentCamera
local ActionRemote		= Shared.Remotes.Action

local SonicMoveset = {}

local SpindashSpeed = 80
local PeeloutSpeed  = 160

--Self explanatory. Toggles sonic's dropdash effect.
local function ToggleDropdashEffect(DropdashEffect : BasePart, Enable : boolean) : ()
	local Transparency : number = Enable and 0 or 1
	DropdashEffect.Transparency = Transparency
	
	for _, Effect : BasePart | ParticleEmitter in DropdashEffect:GetDescendants() do 
		if Effect:IsA("BasePart") then 
			Effect.Transparency = Transparency
		elseif Effect:IsA("Trail") then 
			Effect.Enabled = Enable
		end;
	end;
end;


local function _velocityhandler(Root : BasePart, Velocity : BodyVelocity, RaycastParams : RaycastParams, speed : number, OnHit : (Hit : BasePart | Instance) -> ())
	
	local result = workspace:Raycast(Root.Position, Root.CFrame.LookVector * 2, RaycastParams)
	
	
	--and part is to satisfy strict flag.
	if result ~= nil and result.Instance.Parent then
		if result.Instance.Parent:IsA("Model") and result.Instance.Parent ~= workspace and result.Instance.Parent:FindFirstChildWhichIsA("Humanoid") and OnHit then 
			OnHit(result.Instance)
		else 
			Velocity.Velocity = Vector3.zero
		end;
	else 
		Velocity.Velocity   = Root.CFrame.LookVector * speed
	end;
end;

--Toggle sonic being invisible without making the dropdash/peelout effect invisible
local function ToggleSonicVisibility(Sonic : Model, Enable : boolean) : ()
	local Transparency : number = Enable and 0 or 1

	for _, Limb : BasePart | ParticleEmitter in Sonic:GetDescendants() do 
		if Limb:IsA("BasePart") and not Limb.Name:find("Spin") and not Limb.Name:find("Root") and not Limb.Name:find("Waist") then 
			Limb.Transparency = Transparency
		end;
	end;
end;

local function SetPeeloutEffects(Sonic : Model, VfxFolder : Folder, toggle : boolean)
	if toggle then 
		for _, Thing in VfxFolder:GetChildren() do 
			Thing.Parent = Sonic.PrimaryPart
		end;
	elseif Sonic.PrimaryPart then
		for _, Thing in Sonic.PrimaryPart:GetDescendants() do 
			if Thing.Name:find("Peelout") then 
				Thing.Parent = VfxFolder
			end;
		end;
	end;
end;

--[[
	Sonic's spindash! I FUCKING HATE SONIC.
	@param Actor - The actor.
	@param CooldownObject - Dropdash's cooldown object.
	@param _defaultcooldown- Dropdash's default cooldown.
]]
SonicMoveset["Sonic Spindash"] = function(Actor : SharedTypes.Actor<SonicAnimations>,
	CooldownObject  					  : SharedTypes.CooldownObject, 
	_defaultcooldown 					  : number
)
	local StateMachine = Actor.StateMachine
	local Character	   = Actor.Rig :: any
	local SpindashSound : Sound = Actor.Folder.Sounds.SpindashPlaceholder :: Sound
	local DropdashEffect 	: BasePart	= Character:FindFirstChild("Spindash", true) :: BasePart
	local Hum  : Humanoid = Character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	local Root : BasePart = Character.PrimaryPart :: BasePart
	local MainConnection : RBXScriptConnection
	local Velocity:BodyVelocity 		= Utilities.Make("BodyVelocity", {Parent = Root, MaxForce = Vector3.new(90000, 0, 90000) * 500}) :: BodyVelocity
	
	
	
	--Method calls, setting cooldowns and making the sonic jump.
	
	if Hum:GetState() ~= Enum.HumanoidStateType.Jumping and Hum:GetState() ~= Enum.HumanoidStateType.Freefall  then
		Hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end;
	
	Utilities:Flash(Character, FlashObjects["Sonic Flash"])
	CooldownObject:SetTimer(_defaultcooldown)
	SoundUtilities.PlaySound(Root, SpindashSound, true)
	
	local HumStateConnection : RBXScriptConnection?

	local raycastParams = RaycastParams.new()
	
	raycastParams.FilterDescendantsInstances = {Character}
	
	local DropdashHits  = 0
	local CanDropdashHit = true
	local now = workspace:GetServerTimeNow()
	
	
	HumStateConnection =  Hum.StateChanged:Connect(function(_ : Enum.HumanoidStateType, New : Enum.HumanoidStateType)
		if New ~= Enum.HumanoidStateType.Landed then return end
			StateMachine:Switch("UsingAbility", {AbilityDuration = 7, PreserveAnimations = false})
			ToggleSonicVisibility(Character, false)
			ToggleDropdashEffect(DropdashEffect, true)

			MainConnection = RunService.RenderStepped:Connect(function()
				if not StateMachine:IsState("UsingAbility") and MainConnection then Actor.StateMachine:Switch("Idle")  Velocity:Destroy() MainConnection:Disconnect() return end

				_velocityhandler(Root, Velocity, raycastParams, SpindashSpeed, function(Hit : Instance)
					if workspace:GetServerTimeNow() - now < 0.5 then return end
					now = workspace:GetServerTimeNow()
					
					if DropdashHits == 3 then 
						Actor.StateMachine:Switch("Idle")  Velocity:Destroy() MainConnection:Disconnect()
					end
					
					if CanDropdashHit then 
						DropdashHits += 1
						ActionRemote:FireServer("Sonic Dropdash Hit", Hit, DropdashHits)
					end
					
				end)
				
				if Cam then 
					Root.CFrame  	= CFrame.lookAt(Root.Position, Root.Position + (Cam.CFrame.LookVector * Vector3.new(1, 0, 1))) :: CFrame
				end
			end)
			
			
			if HumStateConnection then 
				HumStateConnection:Disconnect()
			end
			
			StateMachine.OnSwitched:Once(function()
				ToggleDropdashEffect(DropdashEffect, false)
				ToggleSonicVisibility(Character, true)
			end)
	end)
end


SonicMoveset["Peelout"] = function(Actor : SharedTypes.Actor<SonicAnimations>,
	CooldownObject  					  : SharedTypes.CooldownObject, 
	_defaultcooldown )
	CooldownObject:SetTimer(25)
	local StateMachine  = Actor.StateMachine
	local ActorFolder	= Actor.Folder			:: any
	local Animations	= Actor.AnimationTracks
	
	local Character 	= Actor.Rig				:: any
	local Root 		    = Character.PrimaryPart :: BasePart

	local Hum	: Humanoid = Character:FindFirstChildWhichIsA("Humanoid") :: Humanoid
	
	local SpindashSound : Sound = ActorFolder.Sounds.SpindashPlaceholder :: Sound
	local PeeloutAnim   : AnimationTrack = Animations.Peelout			 
	local BrakeAnim     : AnimationTrack = Animations.Brake
	PeeloutAnim.Priority = Enum.AnimationPriority.Action2
	local MainConnection: RBXScriptConnection?
	SoundUtilities.PlaySound(Root, SpindashSound, true)

	
	PeeloutAnim:Play(0.25, 3, 1)
	StateMachine:Switch("UsingAbility", {AbilityDuration = 2, PreserveAnimations = true})
	Utilities:Flash(Character, FlashObjects["Sonic Flash"])

	StateMachine.OnSwitched:Wait()
	local Velocity:BodyVelocity 		= Utilities.Make("BodyVelocity", {Parent = Root, MaxForce = Vector3.new(90000, 0, 90000) * 500}) :: BodyVelocity
	StateMachine:Switch("UsingAbility", {AbilityDuration = 7, PreserveAnimations = true})
	SetPeeloutEffects(Character, ActorFolder.Vfx.Peelout, true)
	
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {Character}

	MainConnection = RunService.RenderStepped:Connect(function(_ : number)
		
		if not StateMachine:IsState("UsingAbility") and MainConnection then
			--Play the braking sound
			SoundUtilities.PlaySound(Root, ActorFolder.Sounds.Peelout.Brake, true) 
			
			--Stopping the peelout animation and switching to the brake animation, since its looped lets make it stop playing after a certain amount of time.
			PeeloutAnim:Stop()  BrakeAnim:Play(0.2, 12, 1) 
			
			task.delay(BrakeAnim.Length * 2, function()
				BrakeAnim:Stop(0.3)
			end)
			
			SetPeeloutEffects(Character, ActorFolder.Vfx.Peelout, false)
			
			--Returning to idle state and destroying velocities/connections.
			Actor.StateMachine:Switch("Idle") Velocity:Destroy() MainConnection:Disconnect() 
			return
		end
		
		_velocityhandler(Root, Velocity, raycastParams, PeeloutSpeed, function(TeammateRoot : BasePart | Instance)
			
			
		end)

		if Cam then 
			Root.CFrame  	= CFrame.lookAt(Root.Position, Root.Position + (Cam.CFrame.LookVector * Vector3.new(1, 0, 1))) :: CFrame
		end
	end)

		
	
	
end


function SonicMoveset.Start(Actor : SharedTypes.Actor<string>)
	local Character = Actor.Rig
	local DropdashEffect 	: BasePart	= Character:FindFirstChild("Spindash") :: BasePart? or Actor.Folder.Vfx.Spindash:Clone() :: BasePart DropdashEffect.Parent = Character
	local rotationvalue : number = 0
	local Root			: BasePart = Character.PrimaryPart :: BasePart
	local Weld			: Weld  = Utilities.Make("Weld", {Part0 = DropdashEffect, Part1 = Root, Parent = Root}) :: Weld
	ToggleDropdashEffect(DropdashEffect, false)

	
	
	
	RunService.RenderStepped:Connect(function()
		Weld.C0 = CFrame.Angles(rotationvalue, 0, 0)
		rotationvalue += 0.25
	end)	

	Movement.FootstepSounds(Actor.AnimationTracks.Peelout, Actor.Folder.Sounds.Footsteps, Actor.Rig.HumanoidRootPart)
end


return SonicMoveset