--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")


local Shared = ReplicatedStorage.Shared

local Characters = Shared.Characters
local Services = Shared.Services
local UtilFolder = Shared.Utilities

local Utilities = require(UtilFolder.Utilities)
local SoundUtilities = require(UtilFolder.SoundUtilities)

local HitboxesFolder = Services.HitboxService

local CrimsonXFolder = Characters.Executioners.CrimsonX
local CrimsonXSounds = CrimsonXFolder.Sounds
local CrimsonXVFX = CrimsonXFolder.VFX
local CrimsonXDependencies = CrimsonXFolder.Dependencies
local CrimsonX_Network = require(CrimsonXDependencies["CrimsonX.Network"])


CrimsonX_Network.packets.PlaceBeacon.listen(function(Data, Player)
	local Character = Player.Character :: Model
	if not Character then
		return
	end

	local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not Root then
		return
	end
	
	SoundUtilities.PlaySound(Root, CrimsonXSounds.Moveset.Beacon.Place1, true)
		
	task.delay(Data.Delay, function()
		--basically we set it up this way so that we don't just have a single global for beacons
		
		if not Character then
			return
		end
		
		if not Root then
			return
		end

		local BeaconFolder = CrimsonXVFX.Beacons
		local BeaconChoices = BeaconFolder:GetChildren()

		if #BeaconChoices <= 0 then
			return
		end
		
		local NewBeacon = Utilities:Randomize(BeaconChoices):Clone() :: Model
		NewBeacon.Name = `Beacon_{NewBeacon.Name}`
		NewBeacon.Parent = workspace.Map.Game.Objects

		NewBeacon:PivotTo(Data.CFrame)
		
		if NewBeacon:FindFirstChild("Behavior") then
			require(NewBeacon.Behavior):Init()
		end

		local BeaconData = {
			Model = NewBeacon,
			CFrame = Data.CFrame,
			CreatedAt = os.clock(),
		} :: BeaconData
		
		NewBeacon:SetAttribute("Owner", Player.Name)
		
		return
	end)
end)

type BeaconData = {
	Id: number;
	Model: Model;
	CFrame: CFrame;
	CreatedAt: number;
}

type CharacterRuntimeData = {
	Beacons: {BeaconData};
}

return 0 -- TEMPORARY BY AMER_GAMERX