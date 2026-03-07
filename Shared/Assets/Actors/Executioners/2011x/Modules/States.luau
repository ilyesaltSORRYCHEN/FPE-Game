--!strict

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Shared			= ReplicatedStorage.Shared


local CharacterServices = require(Shared.Assets.Actors.CharacterUtils.CharacterKitServices)
local SharedTypes    = require(Shared.SharedTypes)
local Types		     = require(Shared.Services.StateMachine.Components.Types)
local FlashObjects   = require(Shared.SharedObjects.FlashInfoObjects)

local Functions      = CharacterServices.Utilities
local SoundFunctions = CharacterServices.SoundUtilities

local Sounds		 = Shared.Assets.Actors.Executioners["2011x"].Sounds

local _11xstates = {}


local function StopAnimations(Animator : Animator)
	for _, AnimTrack : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
		AnimTrack:Stop()
	end;
end;

--Get the states for 11x's Statemachine
function _11xstates.RefreshStates(Data, Statemachine : Types.StateMachine, Character : {HumanoidRootPart : BasePart, Humanoid : Humanoid}, Animations : AnimationTracks)
	local Hum 	   : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid
	local Animator : Animator = Hum:WaitForChild("Animator")	   :: Animator

	local Stunned  : AnimationTrack  = Animations.StunStart
	local StunLoop : AnimationTrack  = Animations.StunLoop
	local StunEnd  : AnimationTrack  = Animations.StunEnd
	StunLoop.Looped = true
	Stunned.Priority = Enum.AnimationPriority.Action StunLoop.Priority = Enum.AnimationPriority.Action StunEnd.Priority = Enum.AnimationPriority.Action
	


	local IDLE_ANIMATION 	 : AnimationTrack		= Animations.Idle
	local LastWalkSpeedTween : Tween?

	local States = {
		{
			["Name"] = "Idle";
			["Enter"] = function(Old_State : Types.State) : (boolean)
				if Old_State.Name == "Idle" then
					return false :: (boolean); 
				end;

				return true :: (boolean);
			end;

			["Started"] = function()

				if Animations.Jump and Animations.Jump.IsPlaying then Animations.Jump:Stop() end

				Hum.JumpPower = Data.Stats.JumpPower
				Hum.WalkSpeed = Data.Stats.Speed

			end;

			["Duration"] = 0
		};
		{
			Name = "Stunned",
			Started = function(StunObject : SharedTypes.StunObject, Info : {PreserveAnimations : boolean})
				Hum.WalkSpeed = 0
				Hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
				
				for _, AnimTrack : AnimationTrack in Animator:GetPlayingAnimationTracks() do  
					if AnimTrack.Priority ~= Enum.AnimationPriority.Core and AnimTrack.Priority ~= Enum.AnimationPriority.Idle then
						AnimTrack:Stop()
					end
				end
				Stunned:Play(0.3, 12)
				SoundFunctions.PlaySound(Character.HumanoidRootPart, Sounds.Stuns, true)
				
				Stunned:GetMarkerReachedSignal("Loop"):Once(function()
					if Statemachine:IsState("Stunned") then 
						Stunned:Stop()
						StunLoop:Play();
					end
				end);
			end,

			Enter = function(LastState : Types.State, StunObject : SharedTypes.StunObject) : (boolean)
				if Statemachine:IsState("Stunned") and not StunObject.ForceStun or not StunObject.StunDuration  then 
					return false :: (boolean);
				end;


				--TODO : If you're already stunned, add the stun duration divided by 2
				if Statemachine:IsState("Stunned") then 
					Statemachine.States["Stunned"].Duration += (StunObject.StunDuration / 2)
					return false :: (boolean);
				end;
				Statemachine.States["Stunned"].Duration += StunObject.StunDuration
				return true

			end,
			Completed = function()
				Statemachine.States["Stunned"].Duration = 0
				Functions:Flash(Character, FlashObjects["Default Stun Flash"])
				Statemachine:Switch("Idle")
				StunLoop:Stop()
				Stunned:Stop()
				Hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				Hum.WalkSpeed = Data.Stats.Speed

				StunEnd.Priority = Enum.AnimationPriority.Action
				StunEnd:Play(0.1, nil, 1)
			end,

			Duration = 0


		},
		{
			Name 	 = "UsingAbility";
			Duration = 0;
			Started = function(Info : UsingAbilityStateInfo)
				if Info and Info.WalkSpeed then return end
				Hum.WalkSpeed = 0
			end,
			Enter   = function(Old_State : Types.State, Info: UsingAbilityStateInfo?):boolean
				if Old_State.Name == "UsingAbility" or Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then return false end

				if Info and Info.WalkSpeed then Hum.WalkSpeed = Info.WalkSpeed end

				if Info and Info.PreserveAnimations and typeof(Info.PreserveAnimations) == "function" then 
					Info.PreserveAnimations(Hum:FindFirstChildWhichIsA('Animator'))
				end

				if not Info or not Info.PreserveAnimations then
					for _, Anim : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
						Anim:Stop()
					end

				end

				Statemachine.States["UsingAbility"].Duration = Info and Info.AbilityDuration or 0
				return true
			end,

			Completed = function()
				Statemachine:Switch("Idle")
			end,
		} ,

	}
	return States

end



return _11xstates
