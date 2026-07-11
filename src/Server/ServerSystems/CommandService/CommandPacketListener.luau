--!strict

local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players			= game:GetService('Players')

local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Network		   = require(Shared.BaseNetwork)

local PanelPackets = Network.Panel.packets

local ServerSystems = script.Parent.Parent
local RoundService = require(ServerSystems.RoundService.RoundService)

local CmdServiceInit = {}
local DummyId = 1

function CmdServiceInit:Init()
	Network.Panel.packets.Time.listen(function(Instruction : string)
		
		if Instruction == "Toggle" then
			workspace:SetAttribute("Enabled", not workspace:GetAttribute("Enabled"))
		elseif Instruction == "Skip" and not RoundService.SkipDisabled then
			RoundService.CurrentTime = 0
		elseif Instruction == "SkipSelection" then
			workspace:SetAttribute("SkipSelection", not workspace:GetAttribute("SkipSelection"))
		end
		
	end)
	
	Network.Panel.packets["Set Map"].listen(function(SelectedMap : string)
		workspace:SetAttribute("NextMap", SelectedMap)
	end)
	
	Network.Panel.packets["Spawn Dummy"].listen(function(CharacterType, Player)
		local Character = Player.Character :: Model
		if not Character then
			return
		end
		
		local Root = Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not Root then
			return
		end
		
		local NewDummy = Assets.VFX.Rig:Clone()
		NewDummy.Name = `{CharacterType}_Dummy_{DummyId}`
		NewDummy.Parent = workspace.Players:FindFirstChild(`{CharacterType}s`)
		NewDummy:PivotTo(Root.CFrame)

		DummyId += 1
	end)
end;


return CmdServiceInit
