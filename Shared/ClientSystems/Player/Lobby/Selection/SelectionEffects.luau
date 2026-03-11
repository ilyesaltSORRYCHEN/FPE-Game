--!strict
local RunService   = game:GetService('RunService')
local TweenService = game:GetService('TweenService')


local Camera : Camera	 = workspace.CurrentCamera :: Camera
local CACHED_TOP_GRADIENT_TWEEN : Tween, CACHED_BOTTOM_GRADIENT_TWEEN  : Tween

local SelectionScreenEffects = {}


--The black fade-in effect when selection starts.
function SelectionScreenEffects.FadeInBlack(fade : Frame)
	TweenService:Create(fade, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		["BackgroundTransparency"] = 0;
	}):Play()
end;

--The gradient whenever selection starts.
function SelectionScreenEffects.Gradient(topGradient : ImageLabel, bottomGradient : ImageLabel) 
	
	---lets see if the tweens are cached, if they are we play them and exit this scope.
	if CACHED_TOP_GRADIENT_TWEEN then 
		CACHED_TOP_GRADIENT_TWEEN:Play()
		CACHED_BOTTOM_GRADIENT_TWEEN:Play()
		return;
	end;
	
	---setting cache references to tween values.
	CACHED_TOP_GRADIENT_TWEEN    = TweenService:Create(topGradient, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true), {
		["ImageTransparency"] = 0.45;
	})
	CACHED_BOTTOM_GRADIENT_TWEEN = TweenService:Create(bottomGradient, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true), {
		["ImageTransparency"] = 0.15;
	})
	
	---lets play them anyways
	CACHED_TOP_GRADIENT_TWEEN:Play()
	CACHED_BOTTOM_GRADIENT_TWEEN:Play()
end;

--The main transition into the selection screen(i think.)
function SelectionScreenEffects.Transition(Frame : {Frame : {Map : Frame}, Transitions : {Slide : Frame}})
	TweenService:Create(Frame.Transitions.Slide, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		["Position"] = UDim2.fromScale(0.5, -0.5);
	}):Play()

	TweenService:Create(Frame.Frame.Map, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		["Position"] = UDim2.fromScale(0.5, 0.06);
		["Size"] = UDim2.fromScale(0.355, 0.1);
	}):Play()
end;


function SelectionScreenEffects.ConstantMoving(connections : ConnectionDict, topBar : Frame, bottomBar : Frame, topBarOriginalPos : UDim2, bottomBarOriginalPos : UDim2)
	local Looped = false

	connections.ConstantMovement = RunService.RenderStepped:Connect(function()
		topBar.Position -= UDim2.fromScale(-0.001, 0)
		bottomBar.Position += UDim2.fromScale(-0.001, 0)

		if topBar.Position.X.Scale >= 0.001 and bottomBar.Position.X.Scale <= -0.5 and not Looped then
			topBar.Position 	= topBarOriginalPos
			bottomBar.Position  = bottomBarOriginalPos
			Looped = true
		else
			Looped = false
		end
	end)
end


function SelectionScreenEffects.CameraSwaying(Connections : ConnectionDict)
	Connections.Camera = RunService.RenderStepped:Connect(function(dt: number)
		local sin = math.sin(tick() * 3) * 0.4
		local cos = math.cos(tick() * 2) * 0.2

		Camera.CFrame *= CFrame.Angles(math.rad(sin * 0.1), math.rad(cos * 0.07), math.rad(sin * 0.3))

		Camera.FieldOfView = Camera.FieldOfView + (60 - Camera.FieldOfView) * 0.1
		--Camera.CFrame = workspace.CurrentCamera.CFrame
	end)
end;

type ConnectionDict = {[string] : RBXScriptConnection}

return SelectionScreenEffects
