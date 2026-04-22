--!strict
local ReplicatedStorage					 = game:GetService('ReplicatedStorage')
---local ReplicatorRemote	 : RemoteEvent   = ReplicatedStorage.Shared.Remotes.Replicator
local SoundUtilities					 = require(ReplicatedStorage.Shared.Utilities.SoundUtilities)
local HumStateSoundHandler = {}

local function SafePlay(Animation : AnimationTrack, fadetime : number?, weight : number?, speed : number?) : ()
	if Animation then Animation:Play(fadetime, weight , speed) end;
end;



local function SafeStop(Animation : AnimationTrack, fadetime : number?) : ()
	if Animation then Animation:Stop(fadetime) end;
end;




function HumStateSoundHandler.Start(Humanoid : Humanoid,
	Root			   : BasePart, 
	MovementSounds   : {Land : Sound, Jump : Sound}) : ({RBXScriptConnection})
	local Connections : {RBXScriptConnection} = {}


	table.insert(Connections, Humanoid.StateChanged:Connect(function(old : Enum.HumanoidStateType, New : Enum.HumanoidStateType)
		if New == Enum.HumanoidStateType.Jumping then
			SoundUtilities.PlaySound(Root, MovementSounds.Jump, true)
			---TODO: Replace with bytenet packets ReplicatorRemote:FireServer("Replicate Jump")
		elseif New == Enum.HumanoidStateType.Landed then 

			SoundUtilities.PlaySound(Root , MovementSounds.Land, true)
		end
	end))


	return Connections :: ({RBXScriptConnection});
end;





return HumStateSoundHandler
