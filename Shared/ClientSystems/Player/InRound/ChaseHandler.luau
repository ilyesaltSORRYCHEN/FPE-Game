--!strict

--[[
	Handles playing chase osts, should only be used in ClientReceiver.
	by Psych
]]
type PlayingChaesOstObject = {
	ChaseOst  : Sound,
	FadeInOst : Tween,
	FadeOutOst: Tween
}



local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService	  = game:GetService('RunService')
local Players		  = game:GetService('Players')


local SharedTypes	  = require(ReplicatedStorage.Shared.SharedTypes)
local Utilities		  = require(ReplicatedStorage.Shared.Utilities.Utilities)

local ChaseOstHandler = {}
local Plr			  = game.Players.LocalPlayer :: Player

ChaseOstHandler.PlayingChaseOsts = {} --Lets make it so that we can freely stop other chase osts for double trouble in the future.



--[[
	Start tracking chase osts for this exe.
	@param Exe 		 - The exe player.
	@param ChaseInfo - The chase properties
]]
function ChaseOstHandler.StartTracking(Exe : Model, ChaseInfo : {Range : number, ChaseOst : Sound, TimePosition : number?})
	
	--Getting instances.
	local ExePlr  : Player   = Players:GetPlayerFromCharacter(Exe)
	local Char : Model	  = Plr.Character 		 :: Model
	local Root : BasePart = Char.PrimaryPart :: BasePart
	
	
	Plr.CharacterAdded:Connect(function(NewChar)
		Root = NewChar:WaitForChild("HumanoidRootPart")
	end)
	ChaseInfo.ChaseOst.TimePosition = ChaseInfo.TimePosition
	local ExeRoot : BasePart = Exe.PrimaryPart :: BasePart
	local FadeInOst  : Tween  = Utilities.Tween(ChaseInfo.ChaseOst, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0.15}) :: Tween
	local FadeOutOst : Tween  = Utilities.Tween(ChaseInfo.ChaseOst, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0}) :: Tween
	
	
	
	--Lets keep track of the connections!
	local RunServiceConnection : RBXScriptConnection
	local TweenConnection : RBXScriptConnection
	local PlayerRemovingConnection : RBXScriptConnection
	
	--Connect a function to automatically stop the chase ost.
	TweenConnection = FadeOutOst.Completed:Connect(function()
		ChaseInfo.ChaseOst:Stop()
	end)
	
	
	--This function is cached!
	local function Destroy(Tween1 : Tween, Tween2 : Tween, Conn1 : RBXScriptConnection, Conn2 : RBXScriptConnection, Conn3 : RBXScriptConnection) : ()
		Tween2:Play()
		Tween1:Destroy() Tween2:Destroy() Conn1:Disconnect() Conn2:Disconnect() Conn3:Disconnect()
	end
	
	
	
	PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(PlrLeaving : Player)
		if PlrLeaving == ExePlr then 
			Destroy(FadeInOst, FadeOutOst, PlayerRemovingConnection, TweenConnection, RunServiceConnection)
		end
	end)
	
	Exe.PrimaryPart.Destroying:Once(function()
		Destroy(FadeInOst, FadeOutOst, PlayerRemovingConnection, TweenConnection, RunServiceConnection)
	end)
	
	
	local now = workspace:GetServerTimeNow()
	
	ExeRoot.Destroying:Once(function()
		Destroy(FadeInOst, FadeOutOst, PlayerRemovingConnection, TweenConnection, RunServiceConnection)
	end)
	
	Root.Destroying:Once(function()
		Destroy(FadeInOst, FadeOutOst, PlayerRemovingConnection, TweenConnection, RunServiceConnection)
	end)
	
	RunServiceConnection = RunService.RenderStepped:Connect(function()
		local Elapsed = workspace:GetServerTimeNow() - now 
		if Elapsed <= 0.5 then return end
		now = workspace:GetServerTimeNow()
		
		
		
		local Distance = (Root.Position - ExeRoot.Position).Magnitude
		if Distance < ChaseInfo.Range and not ChaseInfo.ChaseOst.IsPlaying and FadeInOst.PlaybackState ~= Enum.PlaybackState.Playing and not ChaseInfo.ChaseOst.IsPlaying then 
			ChaseInfo.ChaseOst:Play()
			FadeInOst:Play()
			ChaseOstHandler.PlayingChaseOsts[Plr.Name] = {ChaseOst = ChaseInfo.ChaseOst, FadeOutOst = FadeOutOst, FadeInOst = FadeInOst}
		elseif Distance >= ChaseInfo.Range and ChaseInfo.ChaseOst.IsPlaying and FadeOutOst.PlaybackState ~= Enum.PlaybackState.Playing then 
			FadeOutOst:Play()
		end	
	end)
	
end


--[[
	Stop tracking the chase ost for this exe.
]]
function ChaseOstHandler.StopTracking(Exe : Model)
	local Plr  : Player   = Players:GetPlayerFromCharacter(Exe)
	if ChaseOstHandler.PlayingChaseOsts[Plr.Name] then 
		ChaseOstHandler.PlayingChaseOsts[Plr.Name].FadeOutOst:Play()
	end
end;









return ChaseOstHandler
