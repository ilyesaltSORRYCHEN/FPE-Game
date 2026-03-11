--!strict
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService		= game:GetService('RunService')
local Players			= game:GetService('Players')

local Shared			= ReplicatedStorage.Shared
local Assets			= Shared.Assets

local Services			= require(Assets.Actors.CharacterUtils.CharacterKitServices)
local SharedTypes		= require(Shared.SharedTypes)
local SelectionHandler  = require(Shared.ClientSystems.Player.Lobby.Selection)
local LoadingScreen		= require(Shared.ClientSystems.Player.Lobby.RoundLoading)

local CameraShaker	    = Services.CameraShaker
local Utilities			= Services.Utilities
local SoundUtilities	= Services.SoundUtilities
local Movement			= Services.Movement

local SharedFlashInfoObjects			= require(Shared.SharedObjects.FlashInfoObjects)
local _2011xData		= require(Assets.Actors.Executioners["2011x"].Modules["2011xData"])
local EggmanData		=  require(Assets.Actors.Survivors.Eggman.Modules.EggmanData)
local EggmanSounds		= Assets.Actors.Survivors.Eggman.Sounds

local Player			= Players.LocalPlayer :: Player
local PlrGui		    = Player.PlayerGui

local RoundTimer		= PlrGui.Lobby.Lobby.Timer


local KolossosSounds    = Assets.Actors.Executioners.Kolossos.Sounds
local XExeSounds   	    = Assets.Actors.Executioners["2011x"].Sounds
local Effects			= PlrGui:WaitForChild("Effects")
local BloodEffect : ImageLabel = Effects:WaitForChild("Blood") :: ImageLabel
local FlashBlood = 	Utilities.Tween(BloodEffect, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {BackgroundTransparency = 0.6})
local HideBlood = 	Utilities.Tween(BloodEffect, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
local FadeBlackIn : Tween = Utilities.Tween(Effects["Black Screen"], TweenInfo.new(0.9, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 0})
local FadeBlackOut : Tween = Utilities.Tween(Effects["Black Screen"], TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 1})

FadeBlackIn.Completed:Connect(function()
	task.delay(2, function()
		FadeBlackOut:Play()
	end)
end)

FlashBlood.Completed:Connect(function()
	HideBlood:Play()
end)

--Object creation.
local HitShake = CameraShaker.new(Enum.RenderPriority.Camera.Value + 1, function(shakeoffset : CFrame)
	if workspace.CurrentCamera then 
		workspace.CurrentCamera.CFrame *= shakeoffset
	end
end)

HitShake:Start()


local Replicator	  = Shared.Remotes.Replicator



local ClientFunctions = {}
local CurrentChaseOst : Sound


--[[ClientFunctions["Start Tracking Chase Ost"] = function(Exe : Model, Ost : Sound, TimePosition : number) 
	ChaseOstHandler.StartTracking(Exe, {ChaseOst = Ost, Range = 50, TimePosition = TimePosition})
end

ClientFunctions["Stop Tracking Chase Theme"] = function(ExeName  : string)
	local NewChaseOst : Sound = Assets.Actors.Executioners:FindFirstChild("ExeName", true):FindFirstChild("Chase Ost")
	if NewChaseOst == CurrentChaseOst then 
		local FadeOutOst = Utilities.Tween(NewChaseOst, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Sound = 0}, "Play")
		FadeOutOst.Completed:Once(function()
			NewChaseOst:Stop()
		end)
		FadeOutOst:Play()
		
	end

end]]

ClientFunctions["Update Timer"] = function(TimeLeft : number)
	if SelectionHandler.IsActive then 
		SelectionHandler.UpdateTimer(TimeLeft)
		return;
	end;
	RoundTimer.Text = tostring(TimeLeft)
end;

ClientFunctions["Selection Began"] = function(MapName : string, IsExe : boolean, Characters)
	SelectionHandler.StartSelection(MapName, IsExe, Characters)
end;

ClientFunctions["Loading Began"] = function(Characters)
	SelectionHandler.EndSelection()
	LoadingScreen.Init(Characters)
end;


ClientFunctions["Character Locked In"] = function(PlrName : string, ActorName : SharedTypes.CharacterName)
	SelectionHandler.CharacterLocked(PlrName, ActorName)
end;



ClientFunctions["2011x Charge Startup"] = function(X : Model, StartupSound : Sound)
	Utilities:Flash(X, _2011xData.Flashes.Charge)
	SoundUtilities.PlaySound(X.PrimaryPart, StartupSound)
end;

ClientFunctions["Chaos Snap Start"] = function(Shadow : Model, VfxPart : BasePart)
	local KickVfx		= VfxPart:Clone() :: BasePart
	local ShadowRoot			= Shadow:FindFirstChild("HumanoidRootPart") :: BasePart
	
	SoundUtilities.PlaySound(ShadowRoot, Assets.Actors.Survivors.Shadow.Sounds.Voicelines["Chaos Control"], true)
	KickVfx.CFrame = ShadowRoot.CFrame KickVfx.Parent = workspace
	local EffectTween = Utilities.Tween(KickVfx, TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Vector3.new(7,7, 7)}, "Play")

	EffectTween.Completed:Once(function()
		Utilities.Tween(KickVfx, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Vector3.new(1, 1, 1)}, "Play").Completed:Once(function()
			KickVfx:Destroy()
		end)
	end)

end

ClientFunctions["Knuckles Punch Charged"] = function(Knuckles : Model )
	local KnuxVfx = Assets.Actors.Survivors.Knuckles.Vfx
	local KnuxRoot			= Knuckles:FindFirstChild("HumanoidRootPart") :: BasePart

	local Hand1 : BasePart, Hand2 : BasePart = Knuckles:FindFirstChild("Hand1") :: BasePart, Knuckles:FindFirstChild("Hand2") :: BasePart
	
	local function SetPunchVfx(Hand : BasePart)
		local FxClone = KnuxVfx.Punch:Clone()

		for _, Effect in FxClone:GetChildren() do 
			Effect.Parent = Hand
		end;
	end;
	
	SetPunchVfx(Hand1) SetPunchVfx(Hand2)
	
	Utilities:Flash(Knuckles, SharedFlashInfoObjects["Charge Flash"])
	SoundUtilities.PlaySound(KnuxRoot, Assets.Actors.Survivors.Knuckles.Sounds["Charged Punch"], true)
	
end


ClientFunctions["Knuckles Punch Start"] = function(Knuckles : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Knuckles.HumanoidRootPart, Assets.Actors.Survivors.Knuckles.Sounds["Knuckles Punch start"], true)
end
 
ClientFunctions["Knuckles Punch"] = function(Knuckles : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Knuckles.HumanoidRootPart, Assets.Actors.Survivors.Knuckles.Sounds.Grunt, true)

	Utilities.forEach(Knuckles:GetDescendants(), function(_Instance : Instance)
		if not _Instance:GetAttribute("VFX") then 
			return;
		end;

		_Instance:Destroy()
	end)

end

ClientFunctions["Default Hit"] = function(Origin : BasePart, Sound : Sound, ShakeData : {})
	SoundUtilities.PlaySound(Origin, Sound, true);
end;

ClientFunctions["Knuckles Counter"] = function(Knuckles : SharedTypes.LivingEntity)
	local KnuxSounds = Assets.Actors.Survivors.Knuckles.Sounds
	SoundUtilities.PlaySound(Knuckles.PrimaryPart, KnuxSounds.Counter.Counter, true)
	Utilities:Flash(Knuckles, SharedFlashInfoObjects.Counter)
end;

ClientFunctions["Grab Punch"] = function(Kolossos : SharedTypes.LivingEntity)
	local Root = Kolossos.HumanoidRootPart
	SoundUtilities.PlaySound(Root, KolossosSounds.Punch, true)
end


--[[
	Plays the sounds for kolossos's grab landing.
	@param Kolossos - A kolossos character.
]]
ClientFunctions["Grab Land"] = function(Kolossos : SharedTypes.LivingEntity, VictimRoot : BasePart)
	
	local Root : BasePart = Kolossos.HumanoidRootPart :: BasePart
	
	--Getting the sound effect and creating the fade out tween
	local GrabAmbient		 : Sound	 = SoundUtilities.PlaySound(Root, KolossosSounds.Grab["Grab Ambient"]) :: Sound
	GrabAmbient.Volume = 1
	local FadeOutGrabAmbient : Tween 	 = Utilities.Tween(GrabAmbient, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Volume = 0})
	GrabAmbient:Play()
	
	local ArmBone  : Bone = Kolossos:FindFirstChild("Arm2.R", true) :: Bone	
	--Once so this connection self-disconnects
	FadeOutGrabAmbient.Completed:Once(function()
		GrabAmbient:Stop()
	end)

	local Connection  : RBXScriptConnection
	
	Connection = Replicator.OnClientEvent:Connect(function(FunctionName : string)
		if FunctionName ~= "Grab End" then return end
		FadeOutGrabAmbient:Play()
		Connection:Disconnect()
	end)
end;



ClientFunctions["Grab End"] = function(Kolossos : SharedTypes.LivingEntity, VictimRoot)
	local KolossosPlayer = Players:GetPlayerFromCharacter(Kolossos)
end;

ClientFunctions["Grab"] = function(Kolossos 	: SharedTypes.LivingEntity)
	local Root = Kolossos.HumanoidRootPart	
	Utilities:Flash(Kolossos, SharedFlashInfoObjects["Grab Flash"])
	SoundUtilities.PlaySound(Root, KolossosSounds.Grab["Grab Start"], true)
end;

ClientFunctions["Blood"] = function()
	if FlashBlood.PlaybackState == Enum.PlaybackState.Playing then FlashBlood:Cancel() BloodEffect.BackgroundTransparency = 1 end
	FlashBlood:Play()
end;



ClientFunctions["Footsteps"] = function(Exe : SharedTypes.LivingEntity, Footsteps : Sound | Folder)
	local Animator 	 : Animator = Exe:FindFirstChildWhichIsA("Animator", true) :: Animator
	local Root		 : BasePart = Exe.HumanoidRootPart
	local Connection : RBXScriptConnection
	local HasCreatedRunConnection, HasCreatedWalkConnection = false, false

	Connection = Animator.AnimationPlayed:Connect(function(AnimationTrack : AnimationTrack)
		if HasCreatedRunConnection and HasCreatedWalkConnection or not Exe.HumanoidRootPart then Connection:Disconnect() return end
		
		if AnimationTrack.Animation.Name == "Run" and not HasCreatedRunConnection then 
			HasCreatedRunConnection = true
			Movement.FootstepSounds(AnimationTrack, Footsteps, Root, "step")
			
		elseif AnimationTrack.Animation.Name  == "Walk" then
			
			HasCreatedWalkConnection = true
			Movement.FootstepSounds(AnimationTrack, Footsteps, Root, "step")
		end
	end)
	
	
end


--[[
	Replicate kolossos's charge effect.
	@param Kolossos - The exe.
]]
ClientFunctions["Kolossos Charge"] = function(Kolossos : SharedTypes.LivingEntity)
	--We dont wanna yield the current thread just in case!
	task.spawn(function()
		local Root = Kolossos.HumanoidRootPart

		SoundUtilities.PlaySound(Root, KolossosSounds.Charge["Charge Startup"], true) 
		Utilities:Flash(Kolossos, SharedFlashInfoObjects["Charge Flash"])
		task.wait(0.2)
		Utilities:Flash(Kolossos, SharedFlashInfoObjects["Charge Flash"])

		task.wait(0.3)
		
		SoundUtilities.PlaySound(Root, KolossosSounds.Charge["Charge Rawrs"], true) 

	end)
end


ClientFunctions["Kolossos Charge Hit"] = function(Kolossos : SharedTypes.LivingEntity, VictimRoot : BasePart)
	local KolossosPlr : Player = Players:GetPlayerFromCharacter(Kolossos)
	SoundUtilities.PlaySound(Kolossos.HumanoidRootPart, KolossosSounds.M1Land, true)
end

ClientFunctions["2011x Charge Hit"] = function(Xexe : SharedTypes.LivingEntity, VictimRoot : BasePart)
	local EXEPlr : Player = Players:GetPlayerFromCharacter(Xexe)
	if not 	ChargeConnections[EXEPlr.Name] then 
		ChargeConnections[EXEPlr.Name] = {}
	end
	local EXEPlr = Players:GetPlayerFromCharacter(Xexe)
	local ArmBone	  = Xexe.Folder:FindFirstChild("LeftHand", true)

	table.insert(ChargeConnections[EXEPlr.Name], RunService.RenderStepped:Connect(function()
		VictimRoot.CanCollide = false
		VictimRoot.CFrame = (ArmBone.CFrame) * CFrame.Angles(math.rad(-90), math.rad(-150), math.rad(-150))
	end))
end


ClientFunctions["Kolossos Charge End"] = function(Kolossos : SharedTypes.LivingEntity, HitSound : Sound)
	local ExtremelyFatFuckingKolossosPlayer  : Player? = Players:GetPlayerFromCharacter(Kolossos) 
	local ChargeRoar : Sound = Kolossos:FindFirstChild("Kolossos Charge", true) :: Sound
	if ChargeRoar then ChargeRoar:Stop() end
	
	if typeof(HitSound) == "Instance" then
		SoundUtilities.PlaySound(Kolossos.HumanoidRootPart, HitSound, true)
	end;	
end;


ClientFunctions["Footstep"] = function(ExeRoot : BasePart, FootstepSound : Sound)
	SoundUtilities.PlaySound(ExeRoot, FootstepSound, true)
end

--[[
	The effects when an M1 lands.
]]
ClientFunctions["Kolossos M1 Land"] = function(Kolossos    : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Kolossos.HumanoidRootPart, KolossosSounds["M1Land"], true)
	ClientFunctions["Blood"]()
end


--[[
	The sound when an m1 starts
]]
ClientFunctions["Kolossos M1"] = function(Kolossos    : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Kolossos.HumanoidRootPart, KolossosSounds.M1s, true)
end

ClientFunctions["2011x M1 Land"] = function(Exe    : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Exe.HumanoidRootPart, XExeSounds["M1Land"], true)
	ClientFunctions["Blood"]()
end


--[[
	Kolossos block
]]
ClientFunctions["Kolossos Block"] = function(Kolossos	   : SharedTypes.LivingEntity)
	Utilities:Flash(Kolossos, SharedFlashInfoObjects["Block Flash"])
end


--[[
	Kolossos Counter
]]
ClientFunctions["Kolossos Counter"] = function(Kolossos	   : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Kolossos.HumanoidRootPart, KolossosSounds.Counter, true)
end

ClientFunctions["Exe Stun"] = function(Exe : SharedTypes.LivingEntity, StunSound : {Sound})
	SoundUtilities.PlaySound(Exe.HumanoidRootPart, StunSound, true)
end;

ClientFunctions["2011x M1"] = function(Exe		   : SharedTypes.LivingEntity)
	SoundUtilities.PlaySound(Exe.HumanoidRootPart, XExeSounds.M1s, true)
end;

ClientFunctions["2011x Invis"] = function(Exe		   : SharedTypes.LivingEntity)
	
	for _, MeshPart in Exe:GetDescendants() do 
		if MeshPart:IsA("MeshPart") then 
			Utilities.Tween(MeshPart, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Transparency = 0.99999}, "Play")
		end;
	end;
end;

ClientFunctions["Shield End"] = function(Eggman : Model)
	
end;

ClientFunctions["Shield"] = function(Eggman : Model, ShieldVfx : Attachment)
	local Root		 : BasePart = Eggman:FindFirstChild("HumanoidRootPart") :: BasePart
	local Hum 		 : Humanoid = Eggman:FindFirstChild("Humanoid") :: Humanoid
	local NewShieldEffect	 	= ShieldVfx:Clone()
	NewShieldEffect.Parent 		= Root	
	SoundUtilities.PlaySound(Root, EggmanSounds.Shield.Use, true)
	SoundUtilities.PlaySound(Root, EggmanSounds.Shield.Voiceline, true)
end;

Replicator.OnClientEvent:Connect(function(FunctionName : string, ...)
	if ClientFunctions[FunctionName] then 
		ClientFunctions[FunctionName](...)
	end
	
end)


Players.PlayerRemoving:Connect(function(PlayerRemoved  : Player)
	
end)


return ClientFunctions


