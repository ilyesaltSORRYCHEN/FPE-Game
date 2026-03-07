--!strict

local ReplicatedStorage = game:GetService('ReplicatedStorage')

local Shared			= ReplicatedStorage.Shared
local Assets			= Shared.Assets
local SharedTypes  = require(Shared.SharedTypes)
local Types		   = require(Shared.Services.StateMachine.Components.Types)
local Functions    = require(Shared.Utilities.Utilities)
local SoundFunctions = require(Shared.Utilities.SoundUtilities)
local Sounds		 = Assets.Actors.Executioners.Kolossos.Sounds
local ActionRemote	 = Shared.Remotes.Action

local FlashObjects = require(Shared.SharedObjects.FlashInfoObjects)

local KolossosStates = {}

local AdaptedStuns : {[any] : any} = {}

local function StopAnimations(Animator : Animator)
	for _, AnimTrack : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
		AnimTrack:Stop()
	end
end

local function AdaptStun(Kolossos : Model, AdaptSound : Sound, StunObject : SharedTypes.StunObject) : (number)
	local AdaptationUi : BillboardGui = Kolossos:FindFirstChildWhichIsA("BillboardGui" , true) :: BillboardGui
	local AdaptTime	   : TextLabel	  = AdaptationUi:FindFirstChild("AdaptTime")	 :: TextLabel
	AdaptationUi.AlwaysOnTop = true
	
	if StunObject.StunName == nil then return StunObject.StunDuration end
	
	Functions.Tween(AdaptationUi, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {ExtentsOffset = Vector3.new(-0.5, 0.9, 0)}, "Play")
	Functions.Tween(AdaptTime, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {TextTransparency = 0}, "Play")
	
	
	local fadeoutadapttime : Tween = 	Functions.Tween(AdaptTime, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {TextTransparency = 1})
	AdaptTime.Text = AdaptedStuns[StunObject.StunName] or StunObject.StunDuration
	
	local AdaptedTime =  math.clamp( math.round((StunObject.StunDuration * 0.7) * 10) / 10, StunObject.StunDuration / 2, StunObject.StunDuration)
	if AdaptedStuns[StunObject.StunName] then 
		AdaptedTime = math.clamp( math.round((AdaptedStuns[StunObject.StunName] * 0.7) * 10) / 10, StunObject.StunDuration / 2, StunObject.StunDuration)
	end
	
	AdaptedStuns[StunObject.StunName] = AdaptedTime :: number
	
	task.delay(0.5, function()
		AdaptTime.Text = AdaptedStuns[StunObject.StunName] :: string
	end)
		
	task.delay(1.1, function()
		Functions.Tween(AdaptationUi, TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ExtentsOffset = Vector3.new(-0.5, 0, 0)}, "Play")
		fadeoutadapttime:Play()
		--AdaptSound:Play()
	end)
	print(AdaptedStuns[StunObject.StunName])
	return AdaptedStuns[StunObject.StunName] :: (number);
end;


local function DisableStates(hum : Humanoid, toggle : boolean, exception : Enum.HumanoidStateType)
	for _, State : Enum.HumanoidStateType in Enum.HumanoidStateType:GetEnumItems() do 
		if State ~= Exception then 
			hum:SetStateEnabled(State, toggle)
		end;
	end;
end;


--Get the states for Kolossos's Statemachine
function KolossosStates.RefreshStates(Data, Statemachine : Types.StateMachine, Character : Model, Animations : AnimationTracks)
	local Hum  : Humanoid = Character:WaitForChild("Humanoid") :: Humanoid
	local Root : BasePart = Character:WaitForChild("HumanoidRootPart") :: BasePart
	local Animator : Animator = Hum:WaitForChild("Animator")

	--Resetting adapted stuns
	AdaptedStuns = {}
	
	local Stunned  : AnimationTrack  = Animations.Stun
	local StunLoop : AnimationTrack  = Animations.StunLoop
	local StunEnd  : AnimationTrack  = Animations.StunEnd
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
		Started = function(StunObject : SharedTypes.StunObject)
			StunLoop:Stop()
			if StunObject.Knockback then 
					Root.AssemblyLinearVelocity =  (-Root.CFrame.LookVector * StunObject.Knockback or 0) * Vector3.new(1, 0.7, 1) 
			end;
			
			Hum.WalkSpeed = 0
			Hum.JumpPower = 0
			Hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
			
			for _, AnimTrack : AnimationTrack in Animator:GetPlayingAnimationTracks() do  
				if AnimTrack.Priority ~= Enum.AnimationPriority.Core and AnimTrack.Priority ~= Enum.AnimationPriority.Idle then
					AnimTrack:Stop()
				end
			end
			
			
			Stunned:Play(0.3, 12)
			Stunned:GetMarkerReachedSignal("Loop"):Once(function()
				if Statemachine:IsState("Stunned") then 
					StunLoop:Play()
				end
			end);

			SoundFunctions.PlaySound(Character.HumanoidRootPart, Sounds.Stuns, true)
			ActionRemote:FireServer("Exe Stun")
		end,
		
		Enter = function(LastState : Types.State, StunObject : SharedTypes.StunObject) : (boolean)
			
			if Statemachine:IsState("Stunned") and not StunObject.ForceStun or not StunObject.StunDuration  then 
				return false :: (boolean);
			end;
			
			
			--TODO : If you're already stunned, add the stun duration divided by 2
			if Statemachine:IsState("Stunned") then 
				Statemachine._duration += (StunObject.StunDuration / 2)
				return false :: (boolean);
			end;
			Statemachine.States["Stunned"].Duration += AdaptStun(Character, Sounds.Adaptation, StunObject)
			return true
			
		end,
		Completed = function()
			Statemachine.States["Stunned"].Duration = 0
			Functions:Flash(Character, FlashObjects["Default Stun Flash"])
			Statemachine:Switch("Idle")
			StunLoop:Stop()
			Hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
			Hum.WalkSpeed = Data.Stats.Speed
			Hum.JumpPower = Data.Stats.JumpPower
			
			
			StunEnd.Priority = Enum.AnimationPriority.Action
			StunEnd:Play(0.1, nil, 1)
			
		end,
		
		Duration = 0
		
			
		},
		{
			Name 	 = "UsingAbility";
			Duration = 0;
			Started = function(Info : SharedTypes.UsingAbilityState)
				if Info and Info.WalkSpeed then return end
				Hum.WalkSpeed = 0
			end,
			Enter   = function(Old_State : Types.State, Info: SharedTypes.UsingAbilityState):boolean
				if  Old_State.Name == "Stunned" or Old_State.Name == "Endlag" then return false end
				
				if Info and Info.WalkSpeed then Hum.WalkSpeed = Info.WalkSpeed end
				
				if Info and Info.PreserveAnimations and typeof(Info.PreserveAnimations) == "function" then 
					Info.PreserveAnimations(Hum:FindFirstChildWhichIsA('Animator') :: Animator)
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
		} 
		
	}
	return States

end



return KolossosStates
