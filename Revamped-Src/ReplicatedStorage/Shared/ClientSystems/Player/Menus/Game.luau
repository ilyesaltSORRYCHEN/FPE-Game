local InGame = {
	["Connections"] = {};
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players	   		= game:GetService("Players")
local RunService 		= game:GetService("RunService")
local StarterPlayer 	= game:GetService("StarterPlayer")

local Shared			= ReplicatedStorage.Shared

local Utilities			= require(Shared.Libraries.Utilities)
local Actor				= require(Shared.ClientSystems.Player.Actor.ClientActor)

--Settings
local White = Color3.new(1, 1, 1)
local OverHealthBarColorStart 			: number		= 999999
local ExeGlitchHealthRate				: number		= 0.1
local OverHealthBarColorSequence : ColorSequence = ColorSequence.new(Color3.new(0.235294, 0, 0.54902), Color3.new(0.592157, 0.141176, 0.772549))
local _survivorhealthbarcolorseq : ColorSequence = ColorSequence.new(White, White)

local HpColorThresholds = {
	[0]  = {
		["Color"] = _survivorhealthbarcolorseq
	};
	[101] = {
		["Color"] = OverHealthBarColorSequence
	};
	[OverHealthBarColorStart] = {
		["Color"] = OverHealthBarColorSequence,
		["Text"] = function(HealthLabel : TextLabel) : (ColorSequence)
			
			local GlitchyTextArray = {"@!5!3", "101@%", "2$7%!", "3#%2!"}
			
			local function RandomStr(Array : {[number] : string}) : (string)
				return Array[math.random(1, #Array)] :: (number);
			end;
			
			
			
			local now = workspace:GetServerTimeNow()
			return OverHealthBarColorSequence, RunService.Heartbeat:Connect(function(deltaTime : number)
				if workspace:GetServerTimeNow() - now > ExeGlitchHealthRate then 
					now = workspace:GetServerTimeNow()
					HealthLabel.Text = RandomStr(GlitchyTextArray)
				end
			end) :: (ColorSequence)
		end,
	};
}

--Toggle the dodge bar below hp.
local function ToggleDodgeUi(HealthFrame : Frame, toggle : boolean) : ()
	HealthFrame.StaminaBar.Visible = toggle; HealthFrame.Stamina.Visible	  = toggle; HealthFrame.staminatext.Visible	  = toggle; 
end;


--Start copying the animations from one Model to Another.
local function CopyAnims(ModelPlayingAnimations : Model, TargetModel : Model) : (RBXScriptConnection)
	local Animator		 : Animator = ModelPlayingAnimations:FindFirstChildWhichIsA("Animator", true) :: Animator
	local TargetAnimator : Animator = TargetModel:FindFirstChildWhichIsA("Animator", true)			  :: Animator
	local Connection 	 : RBXScriptConnection
	
	Connection = Animator.AnimationPlayed:Connect(function(Track : AnimationTrack)
		if not TargetAnimator then 
			Connection:Disconnect()
			return;
		end;
		local TargetTrack = TargetAnimator:LoadAnimation(Track.Animation)
		TargetTrack:Play(nil, Track.WeightTarget, Track.Speed)
		TargetTrack.Priority = Track.Priority
		
		Track.Stopped:Once(function()
			TargetTrack:Stop(0.25)
		end)
	end)
	
	return Connection :: (RBXScriptConnection);
end;



function InGame.Init()
	
	if script:GetAttribute("Initialized") then return end
	script:SetAttribute("Initialized", true)	
	
	local Player = Players.LocalPlayer
	local Character = Player.Character
	local PlayerGui = Player.PlayerGui
	local GameUI = PlayerGui:WaitForChild("GameUI", 3)
	
	local Frame  = script:FindFirstChildOfClass("Frame"):Clone()
	local Health = Frame:FindFirstChild("Health")
	local ActualHealthBar : ImageLabel 		  = Health.bar1.bar2
	local DamageTaken	  : ImageLabel 		  = Health.bar1.gaze
	local HealthBarText   : TextLabel 	  = Health.healthtext
	local ViewPort		  : ViewportFrame = Health.ViewportFrame
	InGame.Connections = {}
	local CheckForIdleAnim = 0
	
	local LastViewPortChar: Model?
	local LastHealth 	  : number = 0
	local LastActorRig	  : Model
	
	Frame.Parent = GameUI
	Frame.Visible = true
	InGame.Frame = Frame
	
	Player.CharacterAdded:Connect(function(NewCharacter : Model)
		if LastActorRig then 
			repeat task.wait()  until Actor.Rig ~= LastActorRig
		else 
			repeat task.wait() until Actor.Rig
		end
		LastActorRig = Actor.Rig
		
		if Actor.Rig then
			if LastViewPortChar then LastViewPortChar:Destroy() end 
			Utilities.DisconnectConnections(InGame.Connections)
			
			local ViewportRig : Model = Actor.Rig:Clone()
			local AnimationTracks = Actor.AnimationTracks
			local Animator : Animator = ViewportRig:FindFirstChildWhichIsA("Animator", true)
			local Hum : Humanoid = Actor.Rig:WaitForChild("Humanoid")
			
			LastViewPortChar = ViewportRig :: Model
			ViewportRig.Parent = ViewPort.WorldModel
			ViewportRig:PivotTo(CFrame.new(Vector3.new(0, 0, 0)))

			InGame.Connections.TrackAnims = CopyAnims(Actor.Rig, ViewportRig)

			ActualHealthBar.Visible = true
			ActualHealthBar.Size    = UDim2.fromScale(1, 1)
			DamageTaken.Size	    = UDim2.fromScale(1, 1)
			
			for HealthThreshold : number, HealthThresholdData in HpColorThresholds do 
				if Hum.Health >= HealthThreshold then 
					if typeof(HealthThresholdData.Text) == "function" then 
						local ExeHealthColor, ExeHealthTextChangeConnection : RBXScriptConnection = HealthThresholdData.Text(HealthBarText)

						ActualHealthBar:FindFirstChildWhichIsA("UIGradient").Color =  ExeHealthColor
						InGame.Connections["ExeHealthChange"] = ExeHealthTextChangeConnection
						continue;
					end;
					ActualHealthBar:FindFirstChildWhichIsA("UIGradient").Color = HealthThresholdData.Color
					HealthBarText.Text	 = `x{tostring(Hum.Health)}`
				end;
			end;

			if not NewCharacter:FindFirstChild("Dodges") then 
				ToggleDodgeUi(Health, false)
			else 
				ToggleDodgeUi(Health, true)
			end

			InGame.Connections.LastHealthChanged = Hum.HealthChanged:Connect(function(NewHealth : number)
				HealthBarText.Text = `x{tostring(NewHealth)}`
				ActualHealthBar.Size = UDim2.fromScale((NewHealth / Hum.MaxHealth), 1)
				Utilities.Tween(DamageTaken, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
					["Size"] = UDim2.fromScale((NewHealth / Hum.MaxHealth), 1)
				}, "Play")
			end)
		end
	end)
	
	local function UpdateParent()
		if Player.Character.Parent == workspace.Players:FindFirstChild("Lobby") then
			Frame.Visible = false
--			Lobby.Frame.Visible = true
		else
			Frame.Visible = true
--			Lobby.Frame.Visible = false			
		end
		Frame.Visible = true
	end
	
	Player:GetPropertyChangedSignal("Character"):Connect(UpdateParent)
end

return InGame
