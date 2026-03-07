local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BetterAnimationModule = {}
BetterAnimationModule.DEFAULT_FADE_TIME = 0.2 :: number
BetterAnimationModule.character = nil :: Model?
BetterAnimationModule.humanoid = nil :: Humanoid?
BetterAnimationModule.animationTracks = {} :: {[string]: AnimationTrack}
BetterAnimationModule.CurrentAnimationTrack = nil :: AnimationTrack?
BetterAnimationModule.RUN_ANIMATION_SPEED = 2 :: number
BetterAnimationModule.Scale = 8.0

--[[
	Takes a model in entry and set it as the character to animate, takes as second argument a table with the following format :
	{
		EmoteName = {AnimationId, AnimationPriority}
	}
	Example :
	Fall = {"rbxassetid://507767968", Enum.AnimationPriority.Core},
	Idle = {"rbxassetid://507766388", Enum.AnimationPriority.Core},
	Walk = {"rbxassetid://913376220", Enum.AnimationPriority.Core},
	Jump = {"rbxassetid://507765000", Enum.AnimationPriority.Core}
]]
function BetterAnimationModule:Init(character : Model, animationData : {[string]: {any}})
	if not character:IsA("Model") then return end
	local self = BetterAnimationModule
	self.character = character
	self.humanoid = self.character:WaitForChild("Humanoid")
	local animator = self.humanoid:WaitForChild("Animator"):: Animator

	for name, data in pairs(animationData) do
		local animationTrack = data[1]
		animationTrack.Priority = data[2]

		self.animationTracks[name] = animationTrack
	end

	if self.animationTracks.Idle then
		self.CurrentAnimationTrack = self.animationTracks.Idle
		self.CurrentAnimationTrack:Play(0)
	end

	self.humanoid.Running:Connect(function(speed: number)
		if not self.animationTracks.Walk then return end
		self:onWalk(speed)
	end)

	self.humanoid.FreeFalling:Connect(function(active: boolean)
		if not self.animationTracks.Fall then return end
		self:onFreeFalling(active)
	end)

	self.humanoid.Jumping:Connect(function()
		if not self.animationTracks.Jump then return end
		self:onJump()
	end)

	self.humanoid.StateChanged:Connect(function(oldState, newState)
		if newState == Enum.HumanoidStateType.Landed then
			task.delay(0.2, function()
				if self.humanoid.MoveDirection.Magnitude > 0.1 then
					self:play(self.animationTracks.Walk, 0.2)
				else
					self:play(self.animationTracks.Idle, 0.2)
				end
			end)
		end
	end)
	self.animationTracks["Idle"]:AdjustWeight(1, 0.1)
	self.animationTracks["Jump"]:AdjustWeight(1, 0.1)
	self.animationTracks["Walk"]:AdjustWeight(1, 0.1)
	self.animationTracks["Fall"]:AdjustWeight(1, 0.1)
end

---Set the walk animation's scale
---@param newScale - The new scale to set it to, by default it is 8.0
function BetterAnimationModule:SetScale(newScale : number?) : ()
	self.Scale = if ((type(newScale) == 'number') :: boolean and (newScale >= 0) :: boolean) then newScale else (self.Scale :: number)
end;

--[[
	Sets different default animation tracks.
]]
function BetterAnimationModule:SetTracks(TrackName : string, NewAnim : AnimationTrack)
	self.animationTracks[TrackName] = NewAnim
end;

--[[
	Takes a track in entry and use it as the new current animation. It can also take a number as second arg that will be used as the fade time 
]]
function BetterAnimationModule:play(newAnimationTrack: AnimationTrack, fadeTime: number?)
	if not newAnimationTrack or newAnimationTrack.IsPlaying then return end
	fadeTime = fadeTime or self.DEFAULT_FADE_TIME

	if self.CurrentAnimationTrack then
		self.CurrentAnimationTrack:Stop(fadeTime)
	end
	self.CurrentAnimationTrack = newAnimationTrack
	self.CurrentAnimationTrack:Play(fadeTime)
end

--[[
	Takes a boolean as arg, and if true, will play the fall animation, if false, will play the idle animation
]]
function BetterAnimationModule:onFreeFalling(active: boolean)
	task.delay(0.2, function()
		if active then
			self:play(self.animationTracks.Fall, 0.2)
		end
	end)
end

--[[
	Takes a number as arg, it will play the walking animation depending on the speed.
]]
function BetterAnimationModule:onWalk(speed: number)
	local speedTreshold = 0.75
	local scale = self.Scale
	speed = math.round(speed)

	if speed >= speedTreshold then
		self:play(self.animationTracks.Walk, 0.2)
		self.animationTracks.Walk:AdjustSpeed(speed / scale)
	else
		self:play(self.animationTracks.Idle, 0.2)
	end
end

--[[
	Takes no arg, it will play the jumping animation when called.
]]
function BetterAnimationModule:onJump()
	self:play(self.animationTracks.Jump, 0.2)
end

return BetterAnimationModule