--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players 			= game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Server = ServerScriptService.Server
local CharacterService = Server.ServerSystems.CharacterService

local CreamFolder = Shared.Characters.Survivors.Cream
local CreamDependencies = CreamFolder.Dependencies
local jecs = require(ReplicatedStorage.Shared.Packages.Jecs.jecs)
local AbilityPacketsHandlerServer = require(Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local CharacterManager = require(CharacterService.CharacterManager)
local ServerComponents = require(CharacterService.Dependencies.Ecs.ServerComponents)
local ServerTypes = require(ServerScriptService.Server.Types)
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)

local CreamMovesetSoundsFolder = CreamFolder.Sounds.Moveset

local CreamData	= require(CreamDependencies["Cream.Data"])
local Network 	= require(CreamDependencies["Cream.Network"])
local CONFIG 	= require(CreamDependencies["Cream.Config"])

const CharacterWorld = CharacterManager.GetWorld()

local CommandHeal = {}

local AbilityConfig: ServerTypes.AbilityConfig<true> = {
	AbilityName = "Command",
	Cooldown = nil,
	IsManualSetCooldown = true,
}


local VFXlist: {[number]: {Instance}} = {}
local elapsedSinceInteraction : {[number]: number} = {0}


function DestroyVFXCommandHeal(player : Player)
	if not VFXlist[player.UserId] or #VFXlist[player.UserId] <= 0 then
		return
	end

	for _, vfx in ipairs(VFXlist[player.UserId]) do
		if vfx then
			vfx:Destroy()
		end
	end

	VFXlist[player.UserId] = {}
end


function CreateVFXCommandHeal(Origin : BasePart, Target : BasePart, player : Player)
	if not VFXlist[player.UserId] then
		VFXlist[player.UserId] = {}
	end

	local ParticleEmitterCheese = AbilityUtils.CreateParticleEmitterVFX({
		Brightness = 1,
		Textures = "rbxassetid://1084962479",
		Rate = 10,
		Speed = NumberRange.new(0),
		Lifetime = NumberRange.new(1),
		Parent = Instance.new("Attachment", Origin),
		ZOffset = 1,
	})

	local ParticleEmitterTarget = AbilityUtils.CreateParticleEmitterVFX({
		Brightness = 10,
		Textures = "rbxassetid://15081504003",
		Rate = 3,
		Speed = NumberRange.new(5),
		Lifetime = NumberRange.new(0.5, 1),
		Parent = Target,
		ZOffset = 2,
	})

	table.insert(VFXlist[player.UserId], ParticleEmitterCheese)
	table.insert(VFXlist[player.UserId], ParticleEmitterTarget)
end


function CommandHeal.InitAbility(characterObject: ServerTypes.RuntimeCharacterObject)
	local player = characterObject.Player
	local actor = characterObject.ActorEntity :: jecs.Entity
	local CheeseReturnConnection : RBXScriptConnection?

	local petComponent = CharacterWorld:get(actor, ServerComponents.Pet) :: ServerComponents.Pet

	local function abilityStart(data: { Heal: boolean, NewCheesePosition: Vector3?, TargetInstance: BasePart}, ctx: ServerTypes.AbilityContext)
		petComponent = CharacterWorld:get(actor, ServerComponents.Pet) :: ServerComponents.Pet
		if petComponent.PetState == "Dead" then print("Cheese is Dead") return end
		local isAbilityUsed = false
		local Character = characterObject.Character :: Model
		if not Character then return end
		local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
		if not Root then return end
	
		-- Move Le cheese to the new position
		if not data.Heal and data.NewCheesePosition and data.TargetInstance and data.TargetInstance:GetAttribute("IsGround") then
			isAbilityUsed = true
			ctx.StopAbility();

			-- Cheese comming back handler
			if not CheeseReturnConnection then
				CheeseReturnConnection = RunService.Heartbeat:Connect(function(dt)
					elapsedSinceInteraction[player.UserId] += dt

					if elapsedSinceInteraction[player.UserId] >= CONFIG.CHEESE_RETURN_CD then
						-- TODO: Memes how do i reset cheese to normal ? like this ? - From sans
						petComponent.PetState = "Idle"
						CharacterWorld:set(actor, ServerComponents.Pet, petComponent);

						(CheeseReturnConnection :: RBXScriptConnection):Disconnect()
						CheeseReturnConnection = nil
						return
					end
				end)
			end

			elapsedSinceInteraction[player.UserId] = 0
			petComponent.PetState = "Free"
			petComponent.MoveTo = CFrame.new(data.NewCheesePosition + Vector3.new(-2, 2, 2))
			CharacterWorld:set(actor, ServerComponents.Pet, petComponent) -- re-set it to update OnChanged e
		end

		-- Start the Heal sequence of cheese
		if data.Heal and data.TargetInstance and AbilityUtils.CheckIfInstanceHasHumanoid(data.TargetInstance) then
			petComponent = CharacterWorld:get(actor, ServerComponents.Pet) :: ServerComponents.Pet
			if petComponent.PetState == "Dead" then print("Cheese is Dead") return end

			local CheesePosition : Vector3
			local Character = characterObject.Character :: Model
			if not Character then return end
			local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
			if not Root then return end

			local TargetCharacter = data.TargetInstance:FindFirstAncestorOfClass("Model") :: Model;
			if not TargetCharacter then warn("[Server] Couldn't find Character for Cream Command heal"); return end
			local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
			local TargetRoot = TargetCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
			local TargetPlayer = Players:GetPlayerFromCharacter(TargetCharacter)
			if not TargetHumanoid or not TargetRoot then return end
			local ServerTargetCharacter = CharacterManager.GetCharacterFromPlayer(TargetPlayer)
			if not ServerTargetCharacter then return end
	
			if table.find(CONFIG.HEALING_PRAYER_EXCLUDED_CHARS, ServerTargetCharacter.CharacterName) then
				isAbilityUsed = false
				DestroyVFXCommandHeal(player)
				ctx.StopAbility();
				return
			end

			isAbilityUsed = true
			local SendData : any = {}

			local CheeseCharacters = petComponent.PetModel
			local CheeseRoot = CheeseCharacters:FindFirstChild("HumanoidRootPart") :: BasePart
			if not CheeseRoot then warn("[Server] Couldn't find Root for Cream Command heal"); return end
			CheesePosition = if petComponent.PetState == "Free" and petComponent.MoveTo then petComponent.MoveTo.Position else Root.Position
			CreateVFXCommandHeal(CheeseRoot, TargetRoot, player)
			Network.packets.RemoveCommandHealCharge.sendTo(nil, player)
			for _ = 1, 10 do
				elapsedSinceInteraction[player.UserId] = 0

				if TargetHumanoid.Health >= TargetHumanoid.MaxHealth or
					(CheesePosition - TargetRoot.Position).Magnitude > CONFIG.HEALING_PRAYER_RANGE then
					break
				end

				-- TODO: Change the glide woosh sfx to the actual healing sfx
				local HealedAmount = AbilityUtils.Heal(TargetCharacter, CONFIG.HEALING_PRAYER_AMOUNT, CreamMovesetSoundsFolder.HealingPrayer.Heal)
				SendData.HealAmount = HealedAmount or 0
				Network.packets.ServerHeal.sendTo(SendData, player)
				task.wait(1) -- TODO (for memes): add a special wait function that allows abilities to be cancelled
			end
			isAbilityUsed = false
		end
		if not isAbilityUsed then
			DestroyVFXCommandHeal(player)
			ctx.StopAbility()
		end
	end

	local function abilityStop()
		
	end

	AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, Network.packets.AbilityPacket_Command, AbilityConfig)(abilityStart, abilityStop)

	-- This will be used for cheese states
	local function cheeseChangeState(data: { NewState: string }, ctx: ServerTypes.AbilityContext)
		petComponent = CharacterWorld:get(actor, ServerComponents.Pet) :: ServerComponents.Pet
		ctx.StopAbility();

		petComponent.PetState = if data.NewState == "Idle" then "Idle" elseif data.NewState == "Free" then "Free" else "Dead"
--		print("[Server-Cream] Cheese changed state to: ", petComponent.PetState)
		CharacterWorld:set(actor, ServerComponents.Pet, petComponent)
	end

	AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, Network.packets.AbilityPacket_cheeseChangeState, AbilityConfig)(cheeseChangeState, abilityStop)


	local function checkCheeseState(data: nil , ctx: ServerTypes.AbilityContext)
		petComponent = CharacterWorld:get(actor, ServerComponents.Pet) :: ServerComponents.Pet
		ctx.StopAbility();

		local SendData = {}
		SendData.IsCheeseAlive = if petComponent.PetState == "Dead" then false else true
		Network.packets.sendCheeseState.sendTo(SendData, player)
	end

	AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, Network.packets.AbilityPacket_checkCheeseState, AbilityConfig)(checkCheeseState, abilityStop)
end

--[[ Network.packets.Command.listen(function(Data, Player)
	-- Move Le cheese to the new position
	if not Data.Heal and Data.TargetInstance and Data.TargetInstance:GetAttribute("IsGround") then
		print("[Cream] Used ability Command + M1. Nothing coded for now")
	end

	-- Start the Heal sequence of cheese
	if Data.Heal and Data.TargetInstance and AbilityUtils.CheckIfInstanceIsPlayer(Data.TargetInstance) then
		print("[Cream] Used ability Command + M2. Heal started")
		-- TODO: CD check here

		local Character = Data.TargetInstance:FindFirstAncestorOfClass("Model") :: Model
		if not Character then warn("[Server] Couldn't find Character for Cream Command heal"); return end
		local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
		local SendData : any = {}
		-- TODO: Check if target is still in range from cheese
		for _ = 1, 10 do
			if Humanoid.Health >= Humanoid.MaxHealth then
				break
			end

			-- TODO: Change the glide woosh sfx to the actual healing sfx
			local HealedAmount = AbilityUtils.Heal(Character, CreamData.HealingPrayerAmount, CreamMovesetSoundsFolder.Glide.Woosh) or 0
			
			SendData.HealAmount = HealedAmount
			Network.packets.ServerHeal.sendTo(SendData, Player)
			task.wait(1)
		end
	end
end)
]]

return CommandHeal