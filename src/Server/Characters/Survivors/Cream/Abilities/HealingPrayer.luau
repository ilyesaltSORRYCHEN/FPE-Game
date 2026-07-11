--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players 			= game:GetService("Players")
local TweenService		= game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local CreamFolder = Shared.Characters.Survivors.Cream
local CreamVFX = CreamFolder.VFX
local CreamDependencies = CreamFolder.Dependencies
local AbilityUtils = require(Shared.Utilities.AbilityUtilities)
local CharacterManager = require(ServerScriptService.Server.ServerSystems.CharacterService.CharacterManager)

local CreamMovesetSoundsFolder = CreamFolder.Sounds.Moveset

local CreamData	= require(CreamDependencies["Cream.Data"])
local CONFIG	= require(CreamDependencies["Cream.Config"])
local Network 	= require(CreamDependencies["Cream.Network"])

local VFXlist: {[number]: {Instance}} = {}
local IsHealingPrayerActive: {[number]: boolean} = {false}


function DestroyVFXHealingPrayer(player : Player)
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


function CreateVFXHealingPrayer(Origin : BasePart, Target : BasePart, player : Player)
	if not VFXlist[player.UserId] then
		VFXlist[player.UserId] = {}
	end

	local Beam = AbilityUtils.CreateBeamVFX({
		Width0 = 2;
		Width1 = 3;
		Origin = Origin;
		Target = Target;
		Textures = "rbxassetid://12781785184";
		TexturesMode = Enum.TextureMode.Static;
		TextureLength = 10;
		TextureSpeed = 1;
		Color3 = Color3.fromRGB(0, 255, 85);
	})
	
	local BeamAura = AbilityUtils.CreateBeamVFX({
		Width0 = 1;
		Width1 = 2;
		Origin = Origin;
		Target = Target;
		Textures = "rbxassetid://2316283203";
		TexturesMode = Enum.TextureMode.Stretch;
		TextureLength = 5;
		TextureSpeed = 3;
		Color3 = Color3.fromRGB(0, 255, 85);
	})
	BeamAura.Transparency = NumberSequence.new(0.6)

	--[[local BeamAura = AbilityUtils.CreateBeamVFX({
		Width0 = 5,
		Width1 = 5,
		Origin = Origin,
		Target = Target,
		Textures = "rbxassetid://12781750620",
		TexturesMode = Enum.TextureMode.Stretch,
		TextureLength = 1,
		TextureSpeed = 1
	})

	local ParticleEmitterCream = AbilityUtils.CreateParticleEmitterVFX({
		Brightness = 1,
		Textures = "rbxassetid://1084962479",
		Rate = 10,
		Speed = NumberRange.new(0),
		Lifetime = NumberRange.new(1),
		Parent = Beam.Attachment0,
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
	})]]
	
	local Vortex = CreamVFX.HealingAura:Clone()
	Vortex.Parent = Origin.Parent
	Vortex.CFrame = Origin.CFrame * CFrame.new(0, -2, 0)
	Vortex.Weld.Part0 = Origin
	
	local Bubble = CreamVFX.Bubble:Clone()
	Bubble.Parent = Origin
	
	local Particles = CreamVFX.HealingEffect:Clone()
	Particles.Parent = Target
	
	table.insert(VFXlist[player.UserId], Beam)
	table.insert(VFXlist[player.UserId], BeamAura)
	
	table.insert(VFXlist[player.UserId], Vortex)
	table.insert(VFXlist[player.UserId], Bubble)
	table.insert(VFXlist[player.UserId], Particles)
	
	--[[table.insert(VFXlist, ParticleEmitterCream)
	table.insert(VFXlist, ParticleEmitterTarget)]]
end


Network.packets.ConfirmTargetHealingPrayer.listen(function(Data, Player)
	local Character = Player.Character :: Model
	if not Character then return end
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	if not Root then return end
	
	local TargetCharacter = Data.TargetCharacter :: Model
	local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
	local TargetRoot = TargetCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
	local TargetPlayer = Players:GetPlayerFromCharacter(TargetCharacter)
	if not TargetRoot or not TargetHumanoid then return end
	local ServerTargetCharacter = CharacterManager.GetCharacterFromPlayer(TargetPlayer)
	if not ServerTargetCharacter then return end
	
	if not table.find(CONFIG.HEALING_PRAYER_EXCLUDED_CHARS, ServerTargetCharacter.CharacterName) and
		TargetHumanoid.Health < TargetHumanoid.MaxHealth and
		(Root.Position - TargetRoot.Position).Magnitude < CONFIG.HEALING_PRAYER_RANGE then
		Network.packets.StartHealingPrayer.sendTo(nil, Player)
		return
	end
end)


Network.packets.HealingPrayer.listen(function(Data, Player)
	if not Data.IsHealingPrayerActive then
		IsHealingPrayerActive[Player.UserId] = false
		DestroyVFXHealingPrayer(Player)
		return
	end

	-- Start the Heal sequence of Cream
	local Character = Player.Character :: Model
	if not Character then warn("[Server] Couldn't find Character for Cream HealingPrayer") return end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart
	if not Humanoid or not Root then return end

	local TargetCharacter = Data.TargetCharacter :: Model
	local TargetHumanoid = TargetCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
	local TargetRoot = TargetCharacter:FindFirstChild("HumanoidRootPart") :: BasePart
	if not TargetRoot or not TargetHumanoid then return end

	print("[Server] Used ability HealingPrayer. Heal started")

	Root.CFrame = CFrame.lookAt(Root.Position, TargetRoot.Position)

	CreateVFXHealingPrayer(Root, TargetRoot, Player)

	IsHealingPrayerActive[Player.UserId] = true
	local SendData : any = {}

	for i = 1, 10 do
		if TargetHumanoid.Health >= TargetHumanoid.MaxHealth or
			(Root.Position - TargetRoot.Position).Magnitude > CONFIG.HEALING_PRAYER_RANGE or
			not IsHealingPrayerActive[Player.UserId] then
			break
		end

		local HealedAmount = AbilityUtils.Heal(TargetCharacter, CONFIG.HEALING_PRAYER_AMOUNT, CreamMovesetSoundsFolder.HealingPrayer.Heal)
		SendData.HealAmount = HealedAmount or 0
		Network.packets.ServerHeal.sendTo(SendData, Player)
		if i >= 10 then
			break
		end
		task.wait(1)
	end

	-- TODO: CD start here
	DestroyVFXHealingPrayer(Player)
	Network.packets.EndHealingPrayer.sendTo(nil, Player)
end)

return nil