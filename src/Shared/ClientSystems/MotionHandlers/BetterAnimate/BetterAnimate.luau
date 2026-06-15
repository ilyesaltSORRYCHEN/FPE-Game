--!strict
--[[
	(Desc by bread)
	Changes made by bread:
	Added a janitor to clean up connections as there were hanging connections before.
	Made it strict-mode compliant.
	Made it more object-oriented.
	Added more comments.
	TODO: The constructor args kinda sucky.
	
	ORIGINALLY BY : IruazHack;
	ALL CREDITS TO IruazHack/sanshack
	
	A better version of Roblox's animate meant to save on the memory/lines of code bloat Roblox's animate has.
	Also handles disconnecting the humanoid connections.	
]]

local DEFAULT_CONFIG	= require(script.Parent.Config)
local JanitorLite		= require(script.Parent.litejanitor)

--[[
	@Class BetterAnimateClass
	Example :
	local ReplicatedStr = game:GetService("ReplicatedStorage")
	local Players		= game:GetService(`Players`)

	local BetterAnimate = require(ReplicatedStr.path.to.betteranimate)

	local Player		= Players.LocalPlayer
	local character		= Player.Character or Player.CharacterAdded:Wait()
	
	---... (load your animation tracks, TODO: maybe i'll make this a built-in )
	
	BetterAnimate.new(character,
	Fall = {FallAnimationTrack, Enum.AnimationPriority.Core},
	Idle = {IdleAnimationTrack, Enum.AnimationPriority.Core},
	Walk = {WalkAnimationTrack, Enum.AnimationPriority.Core},
	Jump = {JumpAnimationTrack, Enum.AnimationPriority.Core})
]]


local BetterAnimateClass = {

	---PUBLIC:
	---Constants
	DEFAULT_FADE_TIME   = .2 :: number;
	MAIN_JANITOR		= JanitorLite.new();

	---Character instances
	Character 		  = (nil :: any) :: Humanoid;
	Humanoid 		  = (nil :: any) :: Humanoid;

	---AnimationTracks.. 
	AnimationTracks   = {} :: AnimationTracks<>;

	---The scale to play the walk animation.
	---Pretty sure lower = faster based on walkspeed
	WalkAnimationScale 			  = 8.0;

	---The default animation speed.
	DefaultAnimationSpeed 		  = 1.0;

	---why do we add the decimals..? ints aren't even a luau primitive 

	---PRIVATE:
	---meaning do not touch unless u know waht ur doing :)
	_currentanimationtrack = (nil :: any) :: AnimationTrack;

}

--[[
	@within BetterAnimateClass
	@param character Model Players' character.
	@param animationData {[DefaultAnims]: {any}} A dictionairy of animationtracks.
]]
function BetterAnimateClass.new(character : Model, animationData : {[DefaultAnims]: AnimationTrack}) : (BetterAnimationInstance | nil)

	---return nil to satisfy strict mode
	if not character:IsA("Model") then
		return nil;
	end;

	local self : BetterAnimationInstance = setmetatable({}, {
		__index = BetterAnimateClass
	}
	) :: BetterAnimationInstance


	---Setting character values and getting instances
	self.Character = character
	self.Humanoid  = (self.Character:WaitForChild("Humanoid") :: Humanoid)
	local humanoid = self.Humanoid

	---needed variables
	local janitor 	  	  = self.MAIN_JANITOR
	local animationTracks = self.AnimationTracks

	for name : DefaultAnims, data in pairs(animationData) do
		local animationTrack : AnimationTrack = data

		animationTracks[name] = animationTrack :: AnimationTrack
	end

	if animationTracks.Idle then
		self._currentanimationtrack = animationTracks.Idle
		self._currentanimationtrack:Play(0)
	end

	---humanoid connections

	janitor:Add(humanoid.Running:Connect(function(speed: number)
		if not animationTracks.Walk then
			return;
		end;
		self:_onWalk(speed)
	end))

	janitor:Add(humanoid.FreeFalling:Connect(function(active: boolean)
		if not animationTracks.Fall then 
			return;
		end;
		self:_onFreeFalling(active)
	end))

	janitor:Add(humanoid.Jumping:Connect(function()
		if not animationTracks.Jump then
			return;
		end;
		self:_onJump()
	end))

	janitor:Add(humanoid.StateChanged:Connect(function(oldState, newState)
		if newState == Enum.HumanoidStateType.Landed then
			task.delay(0.2, function()
				if humanoid.MoveDirection.Magnitude > 0.1 then
					self:_play(animationTracks.Walk, 0.2)
				else
					self:_play(animationTracks.Idle, 0.2)
				end;
			end)
		end;
	end))

	---adjusting weight, and then returning the object
	animationTracks.Idle:AdjustWeight(DEFAULT_CONFIG.IDLE_WEIGHT, 0.1)
	animationTracks.Jump:AdjustWeight(DEFAULT_CONFIG.JUMP_WEIGHT, 0.1)
	animationTracks.Walk:AdjustWeight(DEFAULT_CONFIG.WALK_WEIGHT, 0.1)
	animationTracks.Fall:AdjustWeight(DEFAULT_CONFIG.FALL_WEIGHT, 0.1)

	return self :: (BetterAnimationInstance);
end;

--[[
	@within BetterAnimateClass
	Destroys the BetterAnimate instance.
	@param self BetterAnimationInstance
]]
function BetterAnimateClass.Destroy(self : BetterAnimationInstance)
	self.MAIN_JANITOR:DisconnectAll()

	for key : any in self do 
		---'cannot add indexer to tab-' yeah go fuck yourself.
		self[key] = nil
	end;
end;


--[[
	@within BetterAnimateClass
	Sets the walk animation scale's value.
	@param newScale number
]]
function BetterAnimateClass:SetScale(newScale : number) : ()
	self.WalkAnimationScale = if ((type(newScale) == 'number') :: boolean and (newScale >= 0) :: boolean) then newScale else (self.WalkAnimationScale :: number)
end;


--[[
	@within BetterAnimateClass
	Sets the default animation speed.
	@param newSpeed number
]]
function BetterAnimateClass:SetSpeed(newSpeed : number) : ()
	self.DefaultAnimationSpeed = if ((type(newSpeed) == 'number') :: boolean and (newSpeed >= 0) :: boolean) then newSpeed else (self.DefaultAnimationSpeed :: number)
end;

--[[
	Sets different default animation tracks.
	@param TrackName string The name of the default track to change.
	@param NewAnim AnimationTrack A replacement AnimationTrack.
]]
function BetterAnimateClass:SetTracks(TrackName : string, NewAnim : AnimationTrack)
	self.animationTracks[TrackName] = NewAnim
end;

--[[
	@within BetterAnimateClass

	Takes a track in entry and use it as the new current animation. It can also take a number as second arg that will be used as the fade time 
	@param self BetterAnimationInstance
	@param newAnimationTrack AnimationTrack
	@param fadeTime number
]]
function BetterAnimateClass._play(self : BetterAnimationInstance, newAnimationTrack: AnimationTrack, fadeTime: number?)
	if not newAnimationTrack or newAnimationTrack.IsPlaying then 
		return;
	end;
	local humState = self.Humanoid:GetState()
	if humState ~= Enum.HumanoidStateType.Freefall and humState ~= Enum.HumanoidStateType.Jumping and newAnimationTrack.Name == "Fall" then 
		newAnimationTrack:Stop()
		return;
	end;
	
	
	
	local currentTrack : AnimationTrack = self._currentanimationtrack

	fadeTime = fadeTime or self.DEFAULT_FADE_TIME

	if currentTrack then
		currentTrack:Stop(fadeTime)
	end;

	self._currentanimationtrack = newAnimationTrack 
	self._currentanimationtrack:Play(fadeTime, nil, BetterAnimateClass.DefaultAnimationSpeed)
end;

--[[
	@within BetterAnimateClass
	
	Takes a boolean as arg, and if true, will play the fall animation, if false, will play the idle animation
	@param self BetterAnimationInstance
	@param active boolean
]]
function BetterAnimateClass._onFreeFalling(self : BetterAnimationInstance, active: boolean)
	task.delay(0.2, function()
		if active then
			self:_play(self.AnimationTracks.Fall, 0.2)
		end;
	end)
end;

--[[
	Takes a number as arg, it will play the walking animation depending on the speed.
	@param self BetterAnimationInstance
	@param speed number The WalkSpeed
]]
function BetterAnimateClass._onWalk(self : BetterAnimationInstance, speed: number)
	local speedThreshold = 0.75
	local scale 		= self.WalkAnimationScale

	if speed >= speedThreshold then
		self:_play(self.AnimationTracks.Walk, 0.2)
		self.AnimationTracks.Walk:AdjustSpeed(speed / scale)
	else
		self:_play(self.AnimationTracks.Idle, 0.2)
	end;
end;

--[[
	Takes no arg, it will play the jumping animation when called.
	@param self BetterAnimationInstance
]]
function BetterAnimateClass._onJump(self : BetterAnimationInstance)
	self:_play(self.AnimationTracks.Jump, 0.2)
end;



--[[
	Load animations into the animation track hash table.
	@param Animator - The character's Animator.
	@param Animations - The folder of animation instances to load.
	@return Returns the animation tracks.
]]
function BetterAnimateClass.LoadAnimations(animator : Animator, animFolder : Folder) : (AnimationTracks<DefaultAnims>)
	local animationTracks = {}

	for _, anim : Animation in animFolder:GetChildren() do 

		if anim:IsA("Folder") then 
			animationTracks[anim.Name] = BetterAnimateClass.LoadAnimations(animator, anim)
			continue
		end

		if not anim:IsA("Animation") or anim.AnimationId == "" then 
			continue;
		end;
		local loadedTrack = animator:LoadAnimation(anim)
		animationTracks[anim.Name] = loadedTrack :: any
	end;

	return animationTracks :: (AnimationTracks<DefaultAnims>);
end;



export type DefaultAnims = "Idle" | "Fall" | "Jump" | "Walk" | "Run"

export type AnimationTracks<T = string, Movement = DefaultAnims> = {
	[T] : AnimationTrack;
	Movement : {[Movement] : AnimationTrack}
};

type BetterAnimationInstance = (setmetatable<{}, {
	__index : BetterAnimationModule
}>);

type BetterAnimationModule = typeof(BetterAnimateClass);

return BetterAnimateClass