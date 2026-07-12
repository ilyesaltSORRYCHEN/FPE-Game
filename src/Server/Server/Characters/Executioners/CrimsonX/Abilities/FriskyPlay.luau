--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared

local CrimsonXFolder = Shared.Characters.Executioners.CrimsonX


local CrimsonX_Fx = require(ReplicatedStorage.Shared.Characters.Executioners.CrimsonX.Dependencies["CrimsonX.Fx"])
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local GeneralFx = require(ReplicatedStorage.Shared.Utilities.GeneralFx)
local Utilities = require(ReplicatedStorage.Shared.Utilities.Utilities)
local AbilityPacketsHandlerServer = require(ServerScriptService.Server.Characters.AbilityNetwork.AbilityPacketsHandlerServer)
local DamageTypes = require(ServerScriptService.Server.ServerSystems.DamageService.Dependencies.DamageTypes)
local HurtboxService = require(ServerScriptService.Server.ServerSystems.HurtboxService.HurtboxService)
local ServerTypes = require(ServerScriptService.Server.Types)

local CrimsonFx = CrimsonXFolder.VFX
local Models = CrimsonXFolder.Models
local Dependencies = CrimsonXFolder.Dependencies

local Network = require(Dependencies["CrimsonX.Network"])

const MaxClones = 12
const CloneSummonRadius = 15
const CloneModelSize = Vector3.new(4.5, 4.5, 4.5)
const MaxTries = 20

local FriskyPlay = {}

local AbilityConfig: ServerTypes.AbilityConfig = {
	AbilityName = "FriskyPlay",
	Cooldown = 16,
	Duration = 2
}

local randomizer = Random.new()

local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = {HurtboxService.GetMainHurtboxFolder()}

local op2 = OverlapParams.new()
op2.FilterType = Enum.RaycastFilterType.Include
op2.FilterDescendantsInstances = {workspace.Players}

local function findValidPositionInRadius(pos: Vector3, radius: number, modelSize: Vector3): Vector3?
	local newPos: Vector3?
	local tries = 0
	repeat
		local randomPoint = pos + randomizer:NextNumber(.1, radius) * Vector3.new(randomizer:NextNumber(-1,1), 0, randomizer:NextNumber(-1,1)).Unit
		local query = workspace:GetPartBoundsInBox(CFrame.new(randomPoint), modelSize, op)
		-- local visual = Utilities.CreateInvisPart()
		-- visual.Transparency = .5
		-- visual.Size = modelSize
		-- visual.Position = randomPoint
		-- visual.CanQuery = false
		-- visual.Parent = workspace
		if #query == 0 then
			newPos = randomPoint
		end
		tries += 1
	until newPos or tries >= MaxTries

	return newPos
end

local function playCrimsonStaticForPlayer(player: Player)
	GeneralFx.Static.PlayFx({
		StaticUI = CrimsonFx.UI.StaticEffect,
		Time = .8
	}, player)
end

local CloneId = 0

function FriskyPlay.InitAbility(characterObject: ServerTypes.RuntimeCharacterObject)
	local char = characterObject.Character
	
	local charDamageSource = characterObject.DamageSourceComponent
	local charDamageMultiplier = characterObject.DamageSourceComponent.DamageMultiplier

	local isCounter = false
	local isCounterOngoing = false
	local conn: Signal.Connection?

	local cloneFolder = Instance.new("Folder")
	cloneFolder.Parent = workspace.Map.Game.Objects

	local globalCtx: ServerTypes.AbilityContext?
	
	characterObject.DamagableComponent.CanDamage = function(damageAmount: number, damageSource: DamageTypes.DamageSource<ServerTypes.RuntimeCharacterObject>?)
		if not isCounter then return true end

		if damageSource and damageSource.SourceType == "CharacterObject" then
			isCounterOngoing = true
			(globalCtx :: ServerTypes.AbilityContext).StopAbility()

			local targetCharObj = damageSource.get()
			local targetId = targetCharObj.DamagableComponent.Id

			local Root = char:FindFirstChild("HumanoidRootPart") :: BasePart
			
			local RootCF = Root.CFrame
			
			local aliveClones = MaxClones

			local hasHitSomeone = false

			playCrimsonStaticForPlayer(characterObject.Player)
			playCrimsonStaticForPlayer(targetCharObj.Player)
			
			local cloneIds: {number} = {}
			local clonePositions: {Vector3} = {}

			for i = 1, MaxClones do
				local currentCloneId = CloneId % 65535
				CloneId += 1

				local clonePos = findValidPositionInRadius(RootCF.Position + Vector3.new(0, 1, 0), CloneSummonRadius, CloneModelSize)
				if not clonePos then
					print(`No valid position found for clone {i}`)
					continue
				end
				
				local cloneIndex = #cloneIds

				table.insert(cloneIds, currentCloneId)
				table.insert(clonePositions, clonePos)
				
				local clonePart = Instance.new("Part")
				clonePart.Anchored = true
				clonePart.CanCollide = false
				clonePart.Transparency = 1
				clonePart.Size = CloneModelSize
				clonePart.Position = clonePos
				clonePart.CanQuery = true
				clonePart.Parent = cloneFolder

				local c: RBXScriptConnection
				c = RunService.Heartbeat:Connect(function(dt: number)
					local query = workspace:GetPartsInPart(clonePart, op2)
					for _, part in query do
						local model = part:FindFirstAncestorOfClass("Model")
						if model == char then continue end

						aliveClones -= 1
						
						table.remove(cloneIds, cloneIndex)
						table.remove(clonePositions, cloneIndex)

						if hasHitSomeone then
							charDamageMultiplier:ModifyMultiplier("FriskyPlay", math.max(1.5, aliveClones/6 - 0.5))
						end
						CrimsonX_Fx.DestroyClone.PlayFx({
							CloneFolder = cloneFolder,
							CloneId = currentCloneId
						})
						c:Disconnect()
					end
				end)
				
			end

			-- TODO: when someone joins, also replicate the clones to them
			CrimsonX_Fx.SummonClone.PlayFx({
				CloneIds = cloneIds,
				CloneFolder = cloneFolder,
				ClonePositions = clonePositions,
				Seed = math.random(0,255)
			})

			local charPos = findValidPositionInRadius(RootCF.Position + Vector3.new(0, 1, 0), CloneSummonRadius * 2, char:GetExtentsSize())
			if charPos then
				Root.CFrame = Root.CFrame - Root.CFrame.Position + charPos
			else
				print(`No valid position found for player {char.Name} to teleport`)
			end

			local targetChar = targetCharObj.Character
			if not targetChar then return false end
			targetChar:PivotTo(RootCF)
			
			conn = charDamageSource.OnDamageDealt:Once(function(amount, id)
				if id ~= targetId then return end

				charDamageMultiplier:AddMultiplier("FriskyPlay", math.max(1.5, aliveClones/6 - 0.5))
				hasHitSomeone = true
				conn = nil
			end)

		else
			warn("Tried to counter with frisky play but no damage source")
		end

		return false
	end

	local function abilityStart(data: nil, ctx: ServerTypes.AbilityContext)
		isCounter = true
		globalCtx = ctx
	end

	local function abilityStop()
		if isCounterOngoing then
			task.delay(12, function()

				isCounterOngoing = false
				cloneFolder:ClearAllChildren()
				if conn and conn.Connected then
					conn:Destroy()
					conn = nil
				end
				CrimsonX_Fx.DestroyAllClones.PlayFx(cloneFolder)
				charDamageMultiplier:RemoveMultiplier("FriskyPlay", true)

			end)
		end
		isCounter = false
		globalCtx = nil
	end

	local function abilityDestroy()
		cloneFolder:Destroy()
	end

	AbilityPacketsHandlerServer.CreateAbilityListener(characterObject, Network.packets.AbilityPacket_FriskyPlay, AbilityConfig)(abilityStart, abilityStop, nil, abilityDestroy)
end

return FriskyPlay