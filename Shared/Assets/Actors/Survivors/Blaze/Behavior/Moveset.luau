type animnames = "Idle" | "Run" | "Walk" | "Roll" | "Jump" | "Fall"

local ReplicatedStorage   = game:GetService('ReplicatedStorage')
local RunService		  = game:GetService('RunService')

local Shared			  = ReplicatedStorage.Shared
local Assets 			  = Shared.Assets
local Remotes			  = Shared.Remotes

local SharedStates		  = require(Assets.Actors.Components.StateHelpers)
local SharedFlashObjects  = require(Shared.SharedObjects.FlashInfoObjects)

local SharedTypes		  = require(Shared.SharedTypes)
local Utilities	  	 	  = require(Shared.Libraries.Utilities)

local ActionRemote	 	  = Remotes:FindFirstChild("Action")

local BlazeMoveset = {}

local Inf = math.huge

BlazeMoveset["Sol Kick"] = function(Actor : SharedTypes.Actor<animnames>, 
	AbilityCooldown : SharedTypes.CooldownObject,
	DefaultCooldown : number
)
	local AnimationTracks : AnimationTrack = Actor.AnimationTracks
	local Character : Model = Actor.Rig
	local RootPart : BasePart = Character:WaitForChild("HumanoidRootPart")
	local Sounds = Actor.Folder.Sounds
	local Humanoid = Character:WaitForChild("Humanoid")
	
	local ForwardVelocity = Instance.new("BodyVelocity")
	ForwardVelocity.Parent = Character.PrimaryPart
	ForwardVelocity.MaxForce = Vector3.new(1000000, 80000, 1000000)
	ForwardVelocity.Velocity = (RootPart.CFrame.LookVector + Vector3.new(0, 1, 0)) * 50
	ForwardVelocity.P = 2500
	
	task.delay(0.3, function()
		ForwardVelocity:Destroy()
	end)
end

BlazeMoveset["Sol Boost"] = function(Actor : SharedTypes.Actor<animnames>, 
	AbilityCooldown : SharedTypes.CooldownObject,
	DefaultCooldown : number
)
	local AnimationTracks : AnimationTrack = Actor.AnimationTracks
	local Character : Model = Actor.Rig
	local RootPart : BasePart = Character:WaitForChild("HumanoidRootPart")
	local Sounds = Actor.Folder.Sounds
	local Humanoid = Character:WaitForChild("Humanoid")
	
	local Duration = 2
	
	Actor.StateMachine:Switch("UsingAbility", {PreserveAnimations = SharedStates.UsingAbilityPreserveAnims, WalkSpeed = 7})
	local DashVelocity : BodyVelocity = Utilities.Make("BodyVelocity", {Parent = RootPart, MaxForce = Vector3.new(90000, 90000, 90000) * 1000})
	local Connection : RBXScriptConnection
	local Elapsed	 = tick()
	Connection = RunService.RenderStepped:Connect(function()
		
		--The reason we do and not statemachine:IsState("UsingAbility") is cuz what if they get hit by an exe's ability or something
		if tick() - Elapsed > Duration or not Actor.StateMachine:IsState("UsingAbility") then
			Connection:Disconnect()
			DashVelocity:Destroy()
			Actor.StateMachine:Switch("Idle")
			return
		end
		--blaze does have iframes in her dash, and if she does hit an exe, it counts as a stun
		--bro what in the shit does that have to do with her gettign hit by like a tripwire mine while sol boosting		
		--tripwire's mines are an actual broken unbalanced piece of shit
		--fax
		
		
		local Direction = workspace.CurrentCamera.CFrame.LookVector
		RootPart.CFrame = CFrame.lookAt(RootPart.Position, workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0 ,1))
		
		DashVelocity.Velocity = Vector3.new(Direction.X, Direction.Y, Direction.Z).Unit * 60 :: Vector3
	end)
end

BlazeMoveset["Sol Javelin"] = function(Actor : SharedTypes.Actor, 
	AbilityCooldown : SharedTypes.CooldownObject,
	DefaultCooldown : number
)
	local AnimationTracks : AnimationTrack = Actor.AnimationTracks
	local Character : Model = Actor.Rig
	local RootPart : BasePart = Character:WaitForChild("HumanoidRootPart")
	local Sounds = Actor.Folder.Sounds
	local Humanoid = Character:WaitForChild("Humanoid")
	
	local Mouse : Mouse = Actor.Player:GetMouse()
	local Direction = Mouse.Hit.LookVector
	local Distance = (Mouse.Hit.Position - RootPart.Position).Magnitude
	
	Utilities:Flash(Character, SharedFlashObjects["Charge Flash"])
	
	task.delay(0.65, function()
		ActionRemote:FireServer("Sol Javelin", Direction)
	end)
end

--[[
	Function to start blaze's movesets. Moveset Start functions are usually for creating connections, starting passives and whatnot.
	@param Actor - The given Actor.
]]
BlazeMoveset["Start"] = function(Actor : SharedTypes.Actor<animnames>)
	local Connections : {RBXScriptConnection} = {}
	
	
	
end



return BlazeMoveset