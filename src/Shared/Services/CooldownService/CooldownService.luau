--!strict


--[[
	author: chenerations
	
	notes: 
	PLEASEE just handle all the timer countdowns in ONE connected function instead of connecting a new function 
	everytime a new cooldown object is made
	how did i not see this before??

]]



local RunService = game:GetService("RunService")

type CooldownUiObject = {
	Time : TextLabel,
	Icon : ImageLabel
}


export type CooldownObject = {
	TimeRemaining : number,
	Destroy       : (self : CooldownObject) -> (),
	QueueDuration : (self : CooldownObject, Duration : number) -> (),
	Freeze        : (self : CooldownObject) -> (),
	Unfreeze        : (self : CooldownObject) -> (),
	CooldownIcon  : CooldownUiObject,
	_isfrozen     : boolean,
	_queue        : queueobj,
	_timerthread  : RBXScriptConnection?,
	IsActive      : (self : CooldownObject) -> (boolean),
	SetTimer      : (self : CooldownObject, Duration : number) -> (),

};

type queueobj = {
	_current : any?,
	_next    : any?,
	GetNext  : (self : queueobj) -> any?
}

local queue = {}



function queue.new()

	--this function isn't pure, why did I do this.
	local function _getnext(self : queueobj) : (any?)
		self._current = self._next;
		self._next = nil;
		return self._current :: (any?);
	end;

	--Clears the queue.
	local function _clearqueue(self : queueobj) : ()
		self._next = nil;
	end;

	local queueobject : queueobj = {
		current = nil,
		_next   = nil,
		GetNext = _getnext
	} 

	return queueobject :: (queueobj);
end;

--[[
    Example usage:

    type Skill = {
        Keybind : Enum.Keycode,
        Id      : string,
        Name    : string,
        Icon    : ImageLabel,
        Cooldown: number
    }

    local Cooldowns = {}

    for index, Skill  : Skill in CharacterData do
        Cooldowns[Skill.Id] = CooldownService.Construct(Skill.Icon, Skill.Cooldown)
    end


    UserInputService.InputBegan:Connect(function(input)
	    for Index, Skill : Skill in CharacterData do
			if input.KeyCode == Skill.Keybind and Moveset[Skill.Id] and not Cooldown[Skill.Id]:IsActive() then 
				Moveset[Skill.Id](Actor)
                Cooldowns[Skill.Id]:SetTimer(Skill.Cooldown)
			end
		end    
    end)
]]

local CooldownService = {
	
	
}

--[[
    Freezes the cooldown.
]]
function CooldownService.Freeze(self : CooldownObject) : ()
	self._isfrozen = true;
end;


--[[
    Unfreezes the cooldown.
]]
function CooldownService.Unfreeze(self : CooldownObject) : ()
	self._isfrozen = false;
end;

--[[
    Method to set a duration for the  next cooldown cycle.
    @param Duration - The set duration.
]]
function CooldownService.QueueDuration(self : CooldownObject, Duration : number) : ()
	if (self._queue._next) :: boolean then 
		print(`Removing last queued duration of {self._queue._next}`)
		return;
	end;

	self._queue._next = Duration :: number;
end;

--[[
    Destroys the object;
]]
function CooldownService.Destroy(self : CooldownObject) : ()
	--Stopping the timer.
	local TimerConnection : RBXScriptConnection = self._timerthread :: RBXScriptConnection
	TimerConnection:Disconnect()

	--Nuking the hash table!
	for key : any in self do 
		self[key] = nil;
	end;
end

--[[
    Set the cooldown's timer, if no Durration is provided then one will be pulled from the queue.
    @param Duration - The cooldown's duration.
]]
function CooldownService.SetTimer(self : CooldownObject, Duration : number?)
	self.TimeRemaining = Duration or self._queue:GetNext() or 5;
end;

--[[
   Returns whether the CooldownObject is currently active.
]]
function CooldownService.IsActive(self : CooldownObject) : (boolean)
	return (self.TimeRemaining >= 0) :: (boolean);
end;

--[[
    @param CooldownIcon    - The icon for the cooldown. 
    @param DefaultDuration - If there is no queued duration, this will be cooldown's duration.
    @return CooldownObject - A cooldown object.
]]
function CooldownService.Construct(CooldownIcon : CooldownUiObject , DefaultDuration : number, FreezeImmediately : boolean) : (CooldownObject?)
	local self  : CooldownObject = {
		TimeRemaining = DefaultDuration,
		QueueDuration = CooldownService.QueueDuration,
		Destroy       = CooldownService.Destroy,
		Freeze        = CooldownService.Freeze,
		CooldownIcon  = CooldownIcon,
		IsActive 	  = CooldownService.IsActive,
		Unfreeze	  = CooldownService.Unfreeze,
		SetTimer	  = CooldownService.SetTimer,
		_queue        = queue.new(),
		_isfrozen     = false,
	}
	if RunService:IsServer() then 
		return nil;
	end;
    --[[
    This will be run concurrently.
    Internal function(meaning DONT TOUCH!!)
    ]]
	local function _starttimer() : (RBXScriptConnection?)

		self._timerthread = RunService.RenderStepped:Connect(function(dt : number) 
			if self._isfrozen then 
				return;           
			end;
			
			if self.TimeRemaining <= 0 then
				self.CooldownIcon.Time.Visible = false
				return;
			elseif not self.CooldownIcon.Time.Visible and self.TimeRemaining > 0 then 
				self.CooldownIcon.Time.Visible = true
			end;
			
			self.CooldownIcon.Time.TextTransparency = 0

			self.TimeRemaining -= dt
			self.CooldownIcon.Time.Text =  tostring(math.round(self.TimeRemaining * 10) / 10)
			
		end)

		return self._timerthread :: RBXScriptConnection?;
	end;

	if FreezeImmediately then 
		self:Freeze();
	end;
	
	_starttimer()

	return self :: (CooldownObject); --Placeholder
end;

return CooldownService

