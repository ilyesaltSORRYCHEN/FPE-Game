local Utilities = {}

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

---local Assets 		= Shared:WaitForChild("Assets")
---local Libraries 	= Shared:WaitForChild("Libraries")
---local ClientSystems = Shared:WaitForChild("ClientSystems")

---local Types  = require(Shared.SharedTypes)

---local Sounds = Assets:WaitForChild("Sounds")

Utilities.SpeedMaxes = {}

--[[
	Iterates through the elements of the _input_ Table.

	If the table is an array, it iterates in order 1..n.

	If the table is a Map, the keys are visited in an arbitrary order.

	Calls the _handler_ for each entry.
]]

export type ForEachHandler<Key, Value> = (Value, Key) -> ()

function Utilities.forEach<Key, Value>(input: { [Key]: Value }, handler: ForEachHandler<Key, Value>, Recursive: boolean): ()
	for key, value in input do
		handler(value, key)
		if typeof(value) == "table" and Recursive then
			Utilities.forEach(value, handler)
		end
	end
end

function Utilities.FindFirstAncestorWhoseNameIs(_Inst: Instance, Name: string): Instance?
	local Ancestor: Instance? = _Inst
	repeat
		Ancestor = Ancestor.Parent
		task.wait()
	until Ancestor.Name == Name or Ancestor == workspace or Ancestor == ReplicatedStorage
	if Ancestor == workspace then
		return nil
	else
		return Ancestor :: Instance
	end
end

function Utilities.Tween(_Instance: any, TI: TweenInfo, Properties: { [string]: any }, TweenFunction: "Play"?): Tween
	if _Instance:GetAttribute("Tweenable") == false then
		return
	end

	local Tween: Tween = TweenService:Create(_Instance, TI, Properties)
	if TweenFunction then
		xpcall(Tween[TweenFunction](Tween), function(InstanceName: string)

			--print(`{TweenFunction} is not a valid member of Tween instance {InstanceName} :: {debug.traceback(`{Utilities:FormatTime(workspace:GetServerTimeNow())}`, 2)}`)
		end, _Instance.Name)
	end

	return Tween :: Tween
end

--[[
	Sets all the properties of instances inside a model 
	to the value, if that property exists.
	You can specify which ClassName to look for
]]
function Utilities.SetModelProperties<T>(character : Model, property : keyof<Part>, value : T, className : "Part" | string?)
	for _, Part in character:GetDescendants() do
		if className and not Part:IsA(className) then 
			continue;
		end;
		if Part[property] then
			Part[property] = value
		end;
	end;
end;


local ParamCache = {}

function Utilities.GetOverlapParams(Char: Model): OverlapParams
	local Params = OverlapParams.new()
	Params.FilterDescendantsInstances = { Char }
	return Params
end

function Utilities.GetRaycastParams(Char: Model): OverlapParams
	local Params = RaycastParams.new()
	Params.FilterDescendantsInstances = { Char }
	return Params
end

--[[
	Disonnect a table of rbxscriptconnections.
	@param Connections - yeah.
]]

function Utilities.DisconnectConnections(Connections: { RBXScriptConnection })
	if not Connections then
		return
	end
	for key, Connection in Connections do
		if typeof(Connection) == "RBXScriptConnection" then
			Connection:Disconnect()
			Connections[key] = nil
			continue
		elseif typeof(Connection) == "table" then
			for i, Conn in Connection do
				if typeof(Conn) == "RBXScriptConnection" then
					Conn:Disconnect()
					Connection[i] = nil
					continue
				elseif typeof(Conn) == "table" then
					for v, NestedConnection in Conn do
						if typeof(NestedConnection) == "RBXScriptConnection" then
							NestedConnection:Disconnect()
							Conn[v] = nil
						end
					end
				end
			end

			Connections[key] = nil
			continue
		end
	end
end

-- function Utilities:NewMultiplier(Character : Model, Type : "Speed" | "FieldOfView", Name : string, Amount : number?, Duration : number?) : NumberValue
-- 	local MultipliersFolder = Character:FindFirstChild("Multipliers")
-- 	local MultiplierType = MultipliersFolder:FindFirstChild(Type)
-- 	local ExistingMultiplier = MultiplierType:FindFirstChild(Name) :: NumberValue
	
-- 	if not ExistingMultiplier then
-- 		ExistingMultiplier = Instance.new("NumberValue")
-- 		ExistingMultiplier.Name = Name
-- 		ExistingMultiplier.Parent = MultiplierType
-- 	end
	
-- 	ExistingMultiplier.Value = Amount or 1
	
-- 	if Duration then
-- 		task.delay(Duration, function()
-- 			ExistingMultiplier:Destroy()
-- 		end)
-- 	end
	
-- 	return ExistingMultiplier
-- end

--[[function Utilities:Indicate(Type)
	local Player = Players.LocalPlayer
	local IndicatedType = Type or workspace.Players.Survivors:GetChildren()

	if Utilities:Typeof(IndicatedType, "table") then
		for i, Character: Model in IndicatedType do
			if Character:IsA("Model") then
				local ExistingIndicator = Character:FindFirstChild("Indicator")

				if ExistingIndicator then
					ExistingIndicator:Destroy()
				end

				local NewIndicator = Assets.UI.Indicator:Clone()

				for i, UI: ImageLabel in NewIndicator:GetChildren() do
					UI.ImageTransparency = 1
					TweenService:Create(UI, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						["ImageTransparency"] = 0;
					}):Play()
				end

				NewIndicator.Parent = Character
				NewIndicator.Adornee = Character
			end
		end
	else
		local ExistingIndicator = IndicatedType:FindFirstChild("Indicator")

		if ExistingIndicator then
			ExistingIndicator:Destroy()
		end

		local NewIndicator = Assets.UI.Indicator:Clone()

		for i, UI: ImageLabel in NewIndicator:GetChildren() do
			UI.ImageTransparency = 1
			TweenService:Create(UI, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				["ImageTransparency"] = 0;
			}):Play()
		end

		NewIndicator.Parent = IndicatedType
		NewIndicator.Adornee = IndicatedType
	end
end

function Utilities:Unindicate(Type)
	local Player = Players.LocalPlayer
	local IndicatedType = Type or workspace.Players.Survivors:GetChildren()

	if Utilities:Typeof(IndicatedType, "table") then
		for i, Character: Model in IndicatedType do
			if Character:IsA("Model") then
				local ExistingIndicator = Character:FindFirstChild("Indicator")

				if ExistingIndicator then
					for i, UI: ImageLabel in ExistingIndicator:GetChildren() do
						TweenService:Create(UI, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							["ImageTransparency"] = 1,
						}):Play()
					end

					task.delay(0.75, function()
						ExistingIndicator:Destroy()
					end)
				end
			end
		end
	else
		local ExistingIndicator = Type:FindFirstChild("Indicator")

		if ExistingIndicator then
			for i, UI: ImageLabel in ExistingIndicator:GetChildren() do
				TweenService:Create(UI, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					["ImageTransparency"] = 1,
				}):Play()
			end

			task.delay(0.75, function()
				ExistingIndicator:Destroy()
			end)
		end
	end
end]]

function Utilities.DictionairyLength(T: { [any]: any }): number
	local n: number = 0
	for k in T do
		n += 1
	end
	return n :: number
end

---Returns a random value from a dictionairy.
function Utilities.RandomFromDictionairy<K>(Dict: { [K]: any }): any
	local RandomVal = math.random(1, Utilities.DictionairyLength(Dict))
	local n: number = 0

	for k: K, val: any in Dict do
		n += 1
		if RandomVal == n then
			return val :: any
		end
	end
end

function Utilities.VisualizeRay(origin: Vector3, direction: Vector3, duration: number?, thickness: number?)
	local mag = direction.Magnitude

	local part = Instance.new("Part")
	part.Massless = true
	part.Size = Vector3.new(thickness or .3, thickness or .3, mag)
	part.CFrame = CFrame.lookAt(origin, origin + direction) * CFrame.new(0, 0, -mag/2)
	part.Transparency = .5
	part.Color = Color3.new(1, 0, 0)
	part.CanCollide = false
	part.Anchored = true
	part.Parent = workspace

	task.delay(duration or 2, function()
		part:Destroy()
	end)
end

function Utilities.CreateInvisPart(): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Size = Vector3.new(4, 4, 4)
	part.Transparency = 1
	part.Color = Color3.new(1, 0, 0)
	part.CanTouch = false

	return part
end


function Utilities:Flash(SelectedCharacter: Model, Data: any?)
	local ExistingHighlight = SelectedCharacter:FindFirstChild("Flash") :: Highlight

	local HighlightParams = {
		["Tween"] = {
			["FadeTime"] = Data and Data.Tween and Data.Tween.FadeTime or 0.6,
			["Delay"] = Data and Data.Tween and Data.Tween.Delay or 0,
		},
		["Color"] = {
			["Fill"] = Data and Data.Color and Data.Color.Fill or Color3.new(1, 0, 0),
			["Outline"] = Data and Data.Color and Data.Color.Outline or Color3.new(1, 1, 1),
		},
		["Transparency"] = {
			["Fill"] = Data and Data.Transparency and Data.Transparency.Fill or 0.5,
			["Outline"] = Data and Data.Transparency and Data.Transparency.Outline or 0,
		},
		["Depth"] = Data and Data.Depth or Enum.HighlightDepthMode.Occluded,
	}

	if ExistingHighlight and ExistingHighlight.FillTransparency >= 1 and ExistingHighlight.OutlineTransparency >= 1 then
		ExistingHighlight:Destroy()
	else
		local NewHighlight = Instance.new("Highlight")

		NewHighlight.Name = "Flash"
		NewHighlight.FillColor = HighlightParams.Color.Fill
		NewHighlight.OutlineColor = HighlightParams.Color.Outline
		NewHighlight.DepthMode = HighlightParams.Depth
		NewHighlight.Parent = SelectedCharacter

		ExistingHighlight = NewHighlight
	end

	ExistingHighlight.FillTransparency = HighlightParams.Transparency.Fill
	ExistingHighlight.OutlineTransparency = HighlightParams.Transparency.Outline

	task.delay(HighlightParams.Tween.Delay, function()
		TweenService:Create(
			ExistingHighlight,
			TweenInfo.new(HighlightParams.Tween.FadeTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{
				["FillTransparency"] = 1,
				["OutlineTransparency"] = 1,
			}
		):Play()
		task.delay(HighlightParams.Tween.FadeTime, function()
			if ExistingHighlight then
				ExistingHighlight:Destroy()
			end
		end)
	end)
end

function Utilities:VFX(SelectedObject : Instance, V1 : boolean | number)
	for _, VFX: ParticleEmitter in SelectedObject:GetChildren() do
		if VFX:IsA("ParticleEmitter") then
			if typeof(V1) == "boolean" then
				VFX.Enabled = V1 or true
			else
				VFX:Emit(V1 or 1)
			end
		end
	end
end

function Utilities:Voiceline(SelectedCharacter, Line, Data)
	local FinalData = {
		["Prioritize"] = Data and Data.Prioritize or false,
		["Volume"] = Data and Data.Volume or 0.5,
		["Roll"] = {
			["Min"] = Data and Data.Roll and Data.Roll.Min or 5,
			["Max"] = Data and Data.Roll and Data.Roll.Max or 75,
		},
	}

	local Voicelines = {}

	if SelectedCharacter and SelectedCharacter.PrimaryPart then
		for _, Sound: Sound in SelectedCharacter.PrimaryPart:GetChildren() do
			if Sound:IsA("Sound") and Sound:GetAttribute("Voice") then
				if Sound:GetAttribute("Voice") == Line then
					Sound.RollOffMinDistance = FinalData.Roll.Min
					Sound.RollOffMaxDistance = FinalData.Roll.Max
					Sound.SoundGroup = SoundService.Voicelines
					table.insert(Voicelines, Sound)
				end
			end
		end

		for _, Sound: Sound in SelectedCharacter.PrimaryPart:GetChildren() do
			if Sound:IsA("Sound") and Sound:GetAttribute("Voice") then
				if Sound.IsPlaying and FinalData.Prioritize then
					Sound:Stop()
				end
			end
		end

		if Voicelines and #Voicelines > 0 then
			Utilities:Randomize(Voicelines):Play()
		end
		return
	end

	-- More later

	return
end

function Utilities:CreateWarpBubble(Player, Material, Duration, Reversed)
	local Character = Player:IsA("Model") and Player or Player.Character

	local SizeBig = Vector3.new(15, 15, 15)
	local SizeSmall = Vector3.new(0.1, 0.1, 0.1)

	local NewBubble = Instance.new("Part")
	NewBubble.Shape = Enum.PartType.Ball
	NewBubble.Material = Material or Enum.Material.Glass
	NewBubble.Anchored = true
	NewBubble.CanCollide = false
	NewBubble.Size = Reversed and SizeSmall or SizeBig
	NewBubble.Transparency = 0.7
	NewBubble.Parent = workspace.Map.Game
	NewBubble:PivotTo(Character.PrimaryPart.CFrame)

	TweenService:Create(NewBubble, TweenInfo.new(Duration or 1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		["Size"] = Reversed and SizeBig or SizeSmall,
	}):Play()

	Debris:AddItem(NewBubble, Duration or 1)

	return
end

--[[function Utilities:CreateUIMeter(Player, Name, Color)
	local NewMeterBar = Assets.UI.MeterBar:Clone()
	NewMeterBar.Name = Name
	NewMeterBar.Icon:Destroy()
	NewMeterBar.UIStroke.Color = Color or Color3.new(1, 1, 1)
	NewMeterBar.Bar.BackgroundColor3 = Color or Color3.new(1, 1, 1)
	NewMeterBar.Parent = Player.PlayerGui:WaitForChild("GameUI")
	
	return NewMeterBar
end]]

function Utilities:TweenBar(UI, Data: {Speed : number?, Min : number, Max : number})
	local FinalData = {
		["Speed"] = Data.Speed or 1,
		["Min"] = Data.Min or 100,
		["Max"] = Data.Max or 100,
	}

	UI:TweenSize(
		UDim2.new(1 / (FinalData.Max / math.floor(FinalData.Min + 1 / FinalData.Speed)), 0, 1, 0),
		Enum.EasingDirection.In,
		Enum.EasingStyle.Linear,
		0.1
	)
end

function Utilities:MergeTables(DefaultTable: {}, SelectedTable: {})
	local FinalTable = {}

	for i, v in DefaultTable do
		if typeof(v) == "table" then
			FinalTable[i] = Utilities:CopyTable(v)
		else
			FinalTable[i] = v
		end
	end

	if SelectedTable then
		for i, v in SelectedTable do
			if typeof(v) == "table" then
				FinalTable[i] = Utilities:CopyTable(v)
			else
				FinalTable[i] = v
			end
		end
	end

	return FinalTable
end

--[[
	Copy a table.
	@param SelectedTable - the table to copy.
	@param notshallow 	 - if nested tables will also be copied
	@return the copy table.
]]
function Utilities:CopyTable(SelectedTable: {}, deepcopy: boolean)
	local FinalTable = {}

	for i, v in SelectedTable do
		if typeof(v) == "table" and deepcopy then
			FinalTable[i] = Utilities:CopyTable(v)
		else
			FinalTable[i] = v
		end
	end

	return FinalTable
end

--W function
function Utilities:FormatTime(TimeInSeconds: number)
	local Minutes = math.floor(TimeInSeconds / 60)
	local Seconds = TimeInSeconds % 60

	return string.format("%d:%02d", Minutes, Seconds)
end

function Utilities:TextColor(Text, Color: {})
	local CurrentColor = Color or { 255, 255, 255 }
	return ('<font color="rgb(%*, %*, %*)">%*</font>'):format(CurrentColor[1], CurrentColor[2], CurrentColor[3], Text)
end

function Utilities:CheckIfOnList(ID: number, List: {}): boolean
	for i = 1, #List do
		if ID == List[i] then
			return true
		end
	end
	return false
end

-- Returns A Random Item Within the Given Table
function Utilities:Randomize(SelectedTable: {}): any
	if SelectedTable then
		return #SelectedTable > 1 and SelectedTable[math.random(1, #SelectedTable)] or SelectedTable[1]
	end
end

-- Returns The Next Option of the Given Table
function Utilities:Indexed(SelectedTable, GivenIndex): any
	return SelectedTable[GivenIndex % #SelectedTable + 1]
end

function Utilities:Wait(Time: number, Speed: number): number
	return task.wait(Time / Speed or 1)
end

function Utilities:FormatUsername(Player): string
	local DisplayName = Player.DisplayName ~= "" and Player.DisplayName or ""
	local Username = ("%s%s"):format(DisplayName, DisplayName ~= "" and ` (@{Player.Name})` or Player.Name)

	return Username
end

function Utilities.Modify(Instance: Instance, Values: { [any]: any }): Instance
	-- Modifies an Instance by using a table.
	assert(type(Values) == "table", "Values is not a table")
	for Index, Value in next, Values do
		if type(Index) == "number" then
			Value.Parent = Instance
		else
			Instance[Index] = Value
		end
	end
	return Instance :: Instance
end

function Utilities.Make(ClassType: string, Properties: { [any]: any }): Instance
	-- Using a syntax hack to create a nice way to Make new items.
	return Utilities.Modify(Instance.new(ClassType), Properties) :: Instance
end

return Utilities
