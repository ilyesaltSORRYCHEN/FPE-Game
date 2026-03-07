--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local UserInputService  = game:GetService('UserInputService')
local Players		    = game:GetService('Players')

local ActorFolder	= script.Parent.Parent

local SharedTypes  		 = require(game.ReplicatedStorage.Shared.SharedTypes)
local CharacterServices  = require(ReplicatedStorage.Shared.Assets.Actors.CharacterUtils.CharacterKitServices)
local EggmanData		 = require(ActorFolder.Modules.EggmanData)
local Flashes			 = EggmanData.Flashes

local Utilities			 = CharacterServices.Utilities
local SoundUtilities	 = CharacterServices.SoundUtilities
local Action			 = CharacterServices.Action
local BetterAnimate		 = CharacterServices.BetterAnimate

local Plr			= Players.LocalPlayer :: Player
local PlrGui		= Plr:WaitForChild('PlayerGui')

local Sounds		= ActorFolder.Sounds
local Vfx			= ActorFolder.Vfx
local ShieldSounds  = Sounds.Shield
local JetpackSounds = Sounds["Jetpack Boost"]

local DoubleJump 	= Sounds.Passives["Double Jump"]



local JetpackBoost  = JetpackSounds.Whirl

local ShieldEffect  = Vfx.Shield.Shield
local ShieldStart	= ShieldSounds.Use
local ShieldVoiceline		= ShieldSounds.Voiceline
local ShieldEnd		= ShieldSounds.End


---Reference to table.find function for faster access.
local find 		   : Find = table.find :: Find

---Humanoid states
local jumpingstate : Enum.HumanoidStateType, runningstate : Enum.HumanoidStateType = Enum.HumanoidStateType.Jumping, Enum.HumanoidStateType.Running
local _doublejumpstates = {--"Jumping", 
	"Freefall"
}


local EggmanMoveset = {}



--[[
	Start function to start passives and whatnot, for eggman it'd be his double jump.. and uhh
	yeah.
	I'm gonna blow my brains out.
]]
function EggmanMoveset.Start(Actor : SharedTypes.Actor<EggAnims>, CharacterData ) : (RBXScriptConnection)
	local Eggman 			    = Actor.Rig
	local Root		 : BasePart = Eggman:FindFirstChild("HumanoidRootPart") :: BasePart
	local Hum 		 : Humanoid = Eggman:FindFirstChild("Humanoid") :: Humanoid
	
	---boolean to keep track of if eggman is able to jump.
	local canjump : boolean, hasdoublejump : boolean = (false), (false)
	
	
	---input/humanoid state connections.
	local _stateConnection	   : RBXScriptConnection
	local _doubleJumpInputConn : RBXScriptConnection
	
	
	_stateConnection = Hum.StateChanged:Connect(function(_, new : Enum.HumanoidStateType)
		---pretty straightforward, if we're jumping lets 
		if find(_doublejumpstates, new.Name) then 
			canjump = true
		else 
			canjump = false
		end;
	end)
	
	_doubleJumpInputConn = UserInputService.InputBegan:Connect(function(inp : InputObject)
		if (inp.KeyCode == Enum.KeyCode.Space) :: boolean and canjump then 
			---playing sounds, firing replication request to the server
			Action:FireServer("Double Jump")
			SoundUtilities.PlaySound(Root, DoubleJump, true)
			
			---jump state handling.
			Hum:SetStateEnabled(jumpingstate, true)
			Hum:ChangeState(jumpingstate)
			Hum:SetStateEnabled(jumpingstate, false)
		end;
	end)

	
	return _stateConnection :: (RBXScriptConnection)
end;

--[[
	Eggman's jetpack boost
	@param Actor - the client's actor. dear god am i gonna have to put this everytime?
	@param CooldownObject - A cooldown.. object.
]]
EggmanMoveset["Jetpack Boost"] = function(Actor : SharedTypes.Actor<EggAnims>, CooldownObject : SharedTypes.CooldownObject, DefaultDuration : number)
	local StateMachine : SurvivorStateMachine = Actor.StateMachine :: SurvivorStateMachine
	if StateMachine:IsState("UsingAbility") then 
		return;
	end;
	
	local Animations	= Actor.AnimationTracks
	local Eggman 			    = Actor.Rig
	local Root		 : BasePart = Eggman:FindFirstChild("HumanoidRootPart") :: BasePart
	local Hum 		 : Humanoid = Eggman:FindFirstChild("Humanoid") :: Humanoid
	StateMachine:Switch("UsingAbility", EggmanData.AbilityStates["Jetpack Boost"])
	SoundUtilities.PlaySound(Root, JetpackBoost, true)
	
	Utilities:Flash(Eggman, Flashes["Jetpack Boost"])
	task.delay(0.15, function()
		Utilities:Flash(Eggman, Flashes["Jetpack Boost"])
	end)
	BetterAnimate.Scale = 14
	BetterAnimate:SetTracks("Walk", Animations.Jetpack.Walk)
	BetterAnimate:SetTracks("Idle", Animations.Jetpack.Idle)

end;

--[[
	Eggman's shield ability.
	@param Actor - Client's actor.
]]
EggmanMoveset["Energy Shield"] = function(Actor : SharedTypes.Actor<EggAnims>, CooldownObject : SharedTypes.CooldownObject, DefaultDuration : number)
	local StateMachine : SurvivorStateMachine = Actor.StateMachine :: SurvivorStateMachine
	if StateMachine:IsState("UsingAbility") then 
		return;
	end;
	
	local Eggman 			    = Actor.Rig
	local Root		 : BasePart = Eggman:FindFirstChild("HumanoidRootPart") :: BasePart
	local Hum 		 : Humanoid = Eggman:FindFirstChild("Humanoid") :: Humanoid
	local NewShieldEffect	 	= ShieldEffect:Clone()
	NewShieldEffect.Parent 		= Root	
	Action:FireServer("Shield")
	SoundUtilities.PlaySound(Root, ShieldStart, true)
	SoundUtilities.PlaySound(Root, ShieldVoiceline, true)
end;

EggmanMoveset["Counter Land"] = function(Actor : SharedTypes.Actor<EggAnims>)
	local Eggman	   : Model 				  = Actor.Rig
	local Root		   : BasePart 			  = Eggman:FindFirstChild("HumanoidRootPart") :: BasePart
	local ShieldEffect : Attachment			  = Root:FindFirstChild("Shield") :: Attachment
	local Hit 		   : ParticleEmitter	  = ShieldEffect:FindFirstChild("Hit") :: Attachment
	Hit.Enabled = true
	task.delay(0.25, function()
		Hit.Enabled = false
		for _, Thing in ShieldEffect:GetChildren() do 
			if Thing:IsA('ParticleEmitter') then 
				Thing.Rate = 0
			end;
		end;
		task.wait(0.3)
		ShieldEffect:Destroy()
	end)
end;


EggmanMoveset["Shield End"] = function(Actor : SharedTypes.Actor<EggAnims>)
	local StateMachine : SurvivorStateMachine = Actor.StateMachine :: SurvivorStateMachine
	local Eggman	   : Model 				  = Actor.Rig
	local Root		   : BasePart 			  = Eggman:FindFirstChild("HumanoidRootPart") :: BasePart
	local ShieldEffect : Attachment			  = Root:FindFirstChild("Shield") :: Attachment
	
	
	ShieldEffect:Destroy()
	SoundUtilities.PlaySound(Root, ShieldEnd, true)
	Utilities:Flash(Eggman, Flashes["Energy Shield"])
	task.delay(0.2, function()
		Utilities:Flash(Eggman, Flashes["Energy Shield"])
		task.wait(0.3)
		ShieldEffect:Destroy()
	end)
	
	for _, Thing in ShieldEffect:GetChildren() do 
		if Thing:IsA('ParticleEmitter') then 
			Thing.Rate = 0
		end;
	end;
end;

type EggAnims			  = "Hitted" | "Revive" | "Roll" | "Jetpack" | "Default"
type Find<T = number> 	  = (Table : {[T] : any}, Val : any) -> (number)
type SurvivorStateMachine = SharedTypes.DefaultSurvivorStateMachine

---im foaming at the mouth.
return EggmanMoveset
