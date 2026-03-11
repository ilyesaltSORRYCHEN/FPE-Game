--!strict
export type AnimationNames  = "Idle" | "Run" | "Walk" | "Jump" | "Fall"
export type AnimationTracks = {[AnimationNames | any] : AnimationTrack | any}

local Actor = {
	["Keybinds"]	= {};
	["Connections"] = {};
	["States"] = {};
	["AnimationTracks"] = {};
}

local Players 		 	= game:GetService("Players")
local RunService 		= game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService 		= game:GetService('RunService')
local UserInputService  = game:GetService("UserInputService")

local Shared			= ReplicatedStorage.Shared
--im good

local Remotes 		= ReplicatedStorage:FindFirstChild("Remotes")


local MenuModules = script.Parent:FindFirstChild("Menus")

local Libraries = Shared.Libraries
local Assets 	= Shared.Assets

local ActorsFolder = Assets.Actors
local SoundsFolder = Assets.Sounds

local Components = ActorsFolder.Components


--Dependencies/Components for actors to function correctly.
local Services			 = require(ActorsFolder.CharacterUtils.CharacterKitServices)


local State			=  Services.State
local Replicator	=  Services.Replicator
local Action		=  Services.Action
local ActorHandler  =  Shared.Remotes.ActorHandler

local StateMachineModule = require(Shared.Services.StateMachine.StateMachine)
local SharedTypes		 = require(Shared.SharedTypes)

local StateObjectHelper	 = Services.StateObjectHelpers

local Utilities			 = Services.Utilities
local SoundUtils		 = Services.SoundUtilities

local Signal			 = Services.Signal

local Movement 			 = Services.Movement
local HumanoidSounds	 = Services.HumanoidSounds

local BetterAnimate		 = Services.BetterAnimate 

local Player 		= Players.LocalPlayer :: Player
local PlayerGui	    = Player.PlayerGui
local CurrentCamera = workspace.CurrentCamera  :: Camera
local ActorIconCache = {}
Actor.AnimationTracks[Player] = {}


--Gui instances.
local GameUI 		= PlayerGui:WaitForChild("GameUI")
local GameUiFrame   = GameUI:WaitForChild("Game")					
local Abilities 	= GameUiFrame:WaitForChild("Abilities")    :: Frame
local AbilityIcons = Abilities:WaitForChild("Bar")
local EmotesUi	  : Frame = GameUiFrame:WaitForChild("Emotes") :: Frame

local DEFAULT_WALK_ANIMATION_SCALE : number = 8.0

--[[
Returns whether a given animation with the same name is playing.
]]
local function IsAnimPlaying(Animator : Animator, Name : string) : (boolean)
	for _, Track : AnimationTrack in Animator:GetPlayingAnimationTracks() do 
		if Track.Name == Name then 
			return true :: (boolean);
		end;
	end;
	
	return false :: (boolean);
end;


--[[
	Returns a character's data, if it is found in the cache, then that result will be returned.
	@param Name - The name of the character.
]]
function Actor.GetActorDataFromName(Name : SharedTypes.CharacterName, Data : "Icon" | "Type" ) : (string?)
	local ActorFolder : Folder? = ActorsFolder:FindFirstChild(Name, true) :: Folder?
	if not ActorFolder then 
		return nil;
	end;
	
	
	if ActorIconCache[Name] and Data == "Icon" then 
		return ActorIconCache[Name] :: (string)
	end;
	local ActorDataModule = require(ActorFolder:FindFirstChild("Modules")[`{Name}Data`])
	if Data == "Type" then 
		return ActorFolder.Parent.Name
	end;
	
	if ActorDataModule then 
		local ActorTypeFolder = Utilities.FindFirstAncestorWhoseNameIs(ActorFolder.Modules[`{Name}Data`], "Executioners") or Utilities.FindFirstAncestorWhoseNameIs(ActorFolder.Modules[`{Name}Data`], "Survivors")
		local RequestedData : string = if Data == "Icon" then ActorDataModule.Icon else ActorTypeFolder.Name
		
		ActorIconCache[Name] = (RequestedData :: string)
		return RequestedData :: string
	end; 
end;


--Initialize actor listeners.
function Actor.Init()
	Actor.Connections[Player.UserId] = {}
	
	--Main connection for switching characters.
	ActorHandler.OnClientEvent:Connect(function(Instruction : string, NewActor : SharedTypes.ServerActor)
		if Instruction == "ActorAdded" then
			
			task.spawn(function()
				print(NewActor.Player, Players.LocalPlayer)
				if NewActor.Player == Players.LocalPlayer then
					if not Actor.Connections[Player.UserId] then 
						Actor.Connections[Player.UserId] = {}
					end
					
					local Modules = NewActor.Folder.Modules
					Abilities.Visible = true
					Utilities.DisconnectConnections(Actor.Connections[Player.UserId])
					
					if Actor.Cooldowns then
						for _, CooldownObject in Actor.Cooldowns do 
							CooldownObject:Freeze()
							CooldownObject.CooldownIcon.Visible = false
						end
					end
					
					
					Actor.Cooldowns					 = {} :: {[string] : boolean}
					
						
					for _, Emote : Instance in EmotesUi:GetChildren() do 
						if not Emote:IsA("ImageButton") then continue end 
						Emote.Visible = false
					end
						
					local ShowEmoteUi : Tween = Utilities.Tween(EmotesUi, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.5, 0.9)})
					local HideEmoteUi : Tween = Utilities.Tween(EmotesUi, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.5, 1.1)})
					table.insert(Actor.Connections[Player.UserId], HideEmoteUi.Completed:Connect(function()
						EmotesUi.Visible = false
					end))

					local Character = NewActor.Rig
					
					local States    = Modules:FindFirstChild("States") and require(Modules.States) :: any or require(Services.DefaultStatesFolder[NewActor.Type])  :: any 
					local Abilities = require(Modules.Moveset) :: any
					local Data		= require(Modules[`{NewActor.Name}Data`])	   :: any
					local Sounds 	= NewActor.Folder:FindFirstChild("Sounds")
					
					Actor.Data 		= Data
					local Hum : Humanoid, Root : BasePart = Character:WaitForChild("Humanoid") :: Humanoid, Character.PrimaryPart or Character:WaitForChild('HumanoidRootPart') :: BasePart
					local Animator : Animator = Hum:WaitForChild('Animator') :: Animator

					local StateMachine = StateMachineModule.New()
					local AnimTracks = Actor.LoadAnimations(Player, Animator, NewActor.Folder:FindFirstChild("Animations"))
					local Cooldowns = Actor.Cooldowns
					local CanJump   = true
					local Now		= workspace:GetServerTimeNow()
					local WalkingAnimTrack : AnimationTrack = AnimTracks.Default and AnimTracks.Default.Walk or AnimTracks.Walk :: AnimationTrack
					WalkingAnimTrack.Looped = true

					Actor.StateMachine = StateMachine
					Actor.Folder	  = NewActor.Folder
					Actor.Rig		  = Character
					Actor.AnimationTracks = AnimTracks :: any
					Actor.Type		= NewActor.Type
					CurrentCamera.CameraSubject = Hum
					
					
					if Sounds and Sounds:FindFirstChild("Land") then
						HumanoidSounds.Start(Hum, Root, {
							["Land"] = Sounds.Land;
							["Jump"] = Sounds.Jump;
						})
					else 
						HumanoidSounds.Start(Hum, Root, {
							["Land"] = Assets.Sounds.SFX.DefaultMovement.Land;
							["Jump"] = Assets.Sounds.SFX.DefaultMovement.Jump;
						})
					end
					
					
					--Handling jump cooldowns.
					local jumpCooldown = 2 
					local canJump 	   = true


					table.insert(Actor.Connections[Player.UserId], Hum.Jumping:Connect(function(active)
						if active and canJump then
							canJump = false

							-- disable jumping
							Hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false) 

							task.wait(jumpCooldown)

							-- re-enable jumping
							Hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) 
							canJump = true
						end
					end))
					
					
					--Handling movement sounds (ie : footsteps, Jump/Land sounds)
					Movement.SprintHandler(StateMachine :: SharedTypes.StateMachine, Character, {
						["Sprint"] = AnimTracks.Default and AnimTracks.Default.Run or AnimTracks.Run;
 					}
					, Sounds.Footsteps, Data)
					
					
					if AnimTracks.Walk then
						table.insert(Actor.Connections[Player.UserId], WalkingAnimTrack:GetMarkerReachedSignal("step"):Connect(function() 
							if not IsAnimPlaying(Animator, "Run") and not IsAnimPlaying(Animator, "ChargeRun") and not IsAnimPlaying(Animator, "ImpaleRun") and Hum:GetState() ~= Enum.HumanoidStateType.Physics then 
								SoundUtils.PlaySound(Root, Actor.Folder.Sounds.Footsteps, true)
							end;							
						end))
						table.insert(Actor.Connections[Player.UserId], WalkingAnimTrack:GetMarkerReachedSignal("Step"):Connect(function()
							if not IsAnimPlaying(Animator, "Run") and not IsAnimPlaying(Animator, "ChargeRun") and not IsAnimPlaying(Animator, "ImpaleRun") and Hum:GetState() ~= Enum.HumanoidStateType.Physics then
								SoundUtils.PlaySound(Root, Actor.Folder.Sounds.Footsteps, true)
							end;
						end))
					end;
					
					
					--Lets also initialize the character's core animations.
					BetterAnimate:Init(Character, {
						["Walk"] = {WalkingAnimTrack, Enum.AnimationPriority.Core};
						["Idle"] = {AnimTracks.Default and AnimTracks.Default.Idle or AnimTracks.Idle, Enum.AnimationPriority.Core};
						["Jump"] = {AnimTracks.Jump, Enum.AnimationPriority.Core};
						["Fall"]     = {AnimTracks.Fall, Enum.AnimationPriority.Core}
						
					}, 10)
					
					if Data.Stats["Walk Animation Scale"] then 
						BetterAnimate:SetScale(Data.Stats["Walk Animation Scale"])
					else 
						BetterAnimate:SetScale(DEFAULT_WALK_ANIMATION_SCALE)
					end;
					
					
					--If the actor is an executioner/EXE, lets add an OnStunned Signal, and lets make it so they can stun themselves by pressing T (TODO: self-stunning for debug only!)
					if NewActor.Type == "Executioner" or NewActor.Type == "Executioners" then 
						Actor.OnStunned = Signal.new()
						
						Actor.Connections[Player.UserId]["Self-Stun Testing Input"] = UserInputService.InputBegan:Connect(function(inp, gpe)
							if gpe then return end 
							if inp.KeyCode == Enum.KeyCode.T then 
								Actor.StateMachine:Switch("Stunned", {StunDuration = 3, StunName = "Test Stun", ForceStun = true, Knockback = 30})
							end
							
						end)
						
					else 
						--If its a survivor, lets add the Rolling.
						Actor.Connections[Player.UserId]["Roll"] = Movement.RollHandler(Actor :: any) :: any
						
					end;
					
					table.insert(Actor.Connections[Player.UserId], UserInputService.InputBegan:Connect(function(Input : InputObject, gpe : boolean)
						if gpe then 
							return;
						end;
						
						if Input.KeyCode == Enum.KeyCode.B then 
							
							if EmotesUi.Visible then 
								HideEmoteUi:Play() 
								
							elseif not EmotesUi.Visible then
								EmotesUi.Visible  = true
								ShowEmoteUi:Play()
								
							end;
						end;
						
					end))
					
					
					StateMachine:CreateStates(States.RefreshStates(Data, StateMachine, NewActor.Rig, Actor.AnimationTracks, NewActor.Data), "Idle")
					
					
					
					Actor.Connections[Player.UserId]["Statemachine Runtime"] = RunService.RenderStepped:Connect(function()
						StateMachine:Update()
					end)
					
			
					
					Actor.ListenForServerStates(StateMachine :: SharedTypes.StateMachine, NewActor :: SharedTypes.Actor<string>)
					Actor.RefreshCooldowns(NewActor, Data, Cooldowns, AbilityIcons :: {[string] : Instance})
					Actor.RefreshEmotes(Actor :: SharedTypes.Actor<string>, Data, EmotesUi :: {[string] : ImageButton})
					Actor.RefreshAbilityInputs(Abilities, Data)
					
					--Finally, starting abilities.
					Actor.Connections[Player.UserId]["Serer Action Listener"] = Action.OnClientEvent:Connect(function(AbilityName : string, ...)
						if Abilities[AbilityName] then 
							Abilities[AbilityName](Actor, ...)
						end
					end)
					
					if Abilities.Start :: (any) -> (any) then 
						local AbilityConnections = Abilities.Start(Actor, Data.Skills) :: {RBXScriptConnection}
						Actor.Connections[Player.UserId]["Ability Passive"] = AbilityConnections :: any
					end
				end
			end)
		elseif Instruction == "ActorRemoved" and NewActor.Player == Player then
			task.spawn(function()
				Actor:Destroy(NewActor.Player)
			end)
		end
	end)
end


--Start listening for server state switch requests.
function Actor.ListenForServerStates(StateMachine : SharedTypes.StateMachine<string>, NewActor : SharedTypes.ServerActor)
	table.insert(Actor.Connections[Player.UserId], State.OnClientEvent:Connect(function(StateName : string,  StateInfo : {[any] : any}, From : BasePart?)
		if StateName == "Stunned" and NewActor.Type == "Executioner" then 
			StateInfo.PreserveAnimations =  StateObjectHelper.UsingAbilityPreserveAnims
			Actor.OnStunned:Fire(From, StateInfo)
			return;
		end;

		StateMachine:Switch(StateName, StateInfo)
	end))
end;


--Destroy the actor.
function Actor.Destroy(_, Player : Player)
	
	Utilities.DisconnectConnections(Actor.Connections[Player.UserId :: number] :: {RBXScriptConnection})
	Abilities.Visible = false
	if Actor.Keybinds then
		for _, Keybind in Actor.Keybinds do
		end
		table.clear(Actor.Keybinds)
	end
	if Actor.StateMachine then
		Actor.StateMachine:Destroy()
	end
	Actor.AnimationTracks[Player] = {}
	table.clear(Actor.Connections)
end


--[[
	Load animations into the animation track hash table.
	@param Animator - The character's Animator.
	@param Animations - The folder of animation instances to load.
	@return Returns the animation tracks.
]]
function Actor.LoadAnimations(Player : Player, Animator : Animator, Animations : Folder) : (AnimationTracks)
	
	
	for _, Animation : Animation in Animations:GetChildren() do 
		
		if Animation:IsA("Folder") then 
			Actor.AnimationTracks[Player][Animation.Name] = {}
			for _, Anim in Animation:GetChildren() do 
				Actor.AnimationTracks[Player][Animation.Name][Anim.Name] = Animator:LoadAnimation(Anim :: any)
			end
			continue
		end
		
		if not Animation:IsA("Animation") or Animation.AnimationId == "" then continue end
		local LoadAnimation = Animator:LoadAnimation(Animation)
		Actor.AnimationTracks[Player][Animation.Name] = LoadAnimation :: any
	end;

	return Actor.AnimationTracks[Player] :: (AnimationTracks);
end;



--[[
	Refreshes the input connections for ability inputs.
	Should only be called once per actor session.
]]
function Actor.RefreshAbilityInputs(Abilities : any, Data : any, ForcedSkillSet) : ()
	if Actor.Connections[Player.UserId]["Ability Input Connection"] then
		Actor.Connections[Player.UserId]["Ability Input Connection"]:Disconnect()
	end;
	local AbilityInputConnection : RBXScriptConnection = UserInputService.InputBegan:Connect(function(inp , gpe)
		if gpe then return end
		
		for Index, Skill : {Keybind : Enum.KeyCode, Id : string, Name : string} in ForcedSkillSet or Data.Skills do
			if inp.KeyCode == Skill.Keybind and Abilities[Skill.Id] then 
				if Data.Cooldowns[Skill.Id]:IsActive() then return end
				local ReturnConnection : RBXScriptConnection? =  Abilities[Skill.Id](Actor, Data.Cooldowns[Skill.Id], Skill.Cooldown)

				if ReturnConnection then 
					table.insert(Actor.Connections[Player.UserId], ReturnConnection)
				end;
				
			end;
		end;
	end)
	
	Actor.Connections[Player.UserId]["Ability Input Connection"] =  AbilityInputConnection
end;


--[[
	Refreshes cooldowns.
]]
function Actor.RefreshCooldowns(NewActor : any, Data : any, Cooldowns : any, AbilityIcons : {[string] : Instance}, _forcedskillset)
	for _, CooldownObject in NewActor.Cooldowns do 
		CooldownObject:Freeze()
		CooldownObject.CooldownIcon.Visible = false
	end
	--Initializing the cooldown objects
	for Index, Skill : {Keybind : Enum.KeyCode, Id : string, Name : string} in _forcedskillset or Data.Skills do
		local AbilityIcon  : any = AbilityIcons[Index] :: any
		if not Data.Cooldowns[Skill.Id] then
			continue;
		end;
		Data.Cooldowns[Skill.Id].CooldownIcon = AbilityIcons[Index]
		
		AbilityIcon.ABName.Text = Skill.Name
		AbilityIcon.Num.Text = Skill.Keybind.Name
		AbilityIcon.Visible = true

		--Setting the color of the ability icons.
		if NewActor.Type == "Survivor" then 
			AbilityIcon.ImageColor3 	  = Color3.new(0, 1, 1)
			AbilityIcon.Num.TextColor3	  = Color3.new(0, 1, 1)
			AbilityIcon.Time.TextColor3   = Color3.new(0, 1, 1)
			AbilityIcon.ABName.TextColor3 = Color3.new(0, 1, 1)
		else 
			AbilityIcon.Time.TextColor3   = Color3.new(1, 0, 0)
			AbilityIcon.ImageColor3 	  = Color3.new(0.54902, 0, 0)
			AbilityIcon.Num.TextColor3    = Color3.new(1, 0, 0)
			AbilityIcon.ABName.TextColor3 = Color3.new(1, 0, 0)
		end

		Data.Cooldowns[Skill.Id]:Unfreeze()

		table.insert(Cooldowns, Data.Cooldowns[Skill.Id])
	end
end;

local NumKeys = {
	[0]= "Zero";
	[1] = "One";
	[2] = "Two";
	[3] = "Three";
	[4] = "Four";
}


--Converts a number input to a number.
local function NumberToNumberInput(Num : number) : (string)
	if NumKeys[Num] then 
		return NumKeys[Num] :: (string);
	end;
	return '' :: (string);
end;



--[[
	Refreshes the actor's emotes.
	@param NewActor - The actor.
	@param Data		- The characterss' data.
	@param EmoteUi	- The emote gui.
]]
function Actor.RefreshEmotes(NewActor : SharedTypes.Actor<string>, Data, EmoteUi)
	local CharactersEmotes : {[string] : SharedTypes.AmbiguousEmoteObject<string>} = Data.Emotes
	if not CharactersEmotes then return end
	
	for Index : number, EmoteObject : SharedTypes.AmbiguousEmoteObject<string> in CharactersEmotes do 
		local EmoteIcon : any = EmoteUi[Index] :: any
		if not EmoteIcon then return end
		EmoteIcon.outline.emotename.Text = EmoteObject.Name
		EmoteIcon.icon.Image = EmoteObject.Icon
		EmoteIcon.Visible = true
		
		table.insert(NewActor.Connections[Player.UserId :: any] :: {RBXScriptConnection},
		
			UserInputService.InputBegan:Connect(function(Inp : InputObject, gpe)
				if gpe then
					return;
				end;
			
				if Inp.KeyCode.Name == NumberToNumberInput(Index :: any) and  EmoteUi.Visible  then 
					EmoteObject.Play(Actor :: SharedTypes.Actor<string>)
				end;
			
		end)
		)
	end;
end;


return Actor