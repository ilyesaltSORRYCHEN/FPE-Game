export type Action = typeof(script.ActionTemplate)

type KeybindImpl = {
	CurrentContext: string,
	EnableContext: (context: string) -> (),
	GetAction: (context: string, name: string) -> Action	
}

type KeybindContext = {
	context: InputContext,
	keybinds: { [string]: Action }
}

-- module table:
local Keybind = {
	["CurrentContext"] = "";
}

-- constant variables
local ACTION_TEMPLATE = script.ActionTemplate
local ALWAYS_ON_STATE = "idle" -- this state will always be on

-- Private variables
local keybinds: { [string]: KeybindContext } = {}

-- Private functions
local function GetContext(name: string): KeybindContext
	if keybinds[name] == nil then
		local context = Instance.new("InputContext")
		context.Enabled = name == ALWAYS_ON_STATE
		context.Name = name
		context.Parent = script
		
		keybinds[name] = {
			context = context,
			keybinds = {}
		}
	end
	
	return keybinds[name]
end

local function GetEmptyAction(): Action
	return ACTION_TEMPLATE:Clone()
end

function Keybind:Get(context, name)
	local context = GetContext(context)
	
	local action = context.keybinds[name]
	if action == nil then
		action = GetEmptyAction()
		action.Name = name
		action.Parent = context.context
		
		for _, v in action:GetChildren() do
			local binding = v :: InputBinding
			local bindingName = v.Name
			
			binding:GetPropertyChangedSignal("KeyCode"):Connect(function()
				if binding.KeyCode == Enum.KeyCode.Unknown then return end
				
				for otherName, v in context.keybinds do
					if v == action then continue end
					
					if v[bindingName].KeyCode == binding.KeyCode then
						warn(`Conflicting keybinds found for {name} and {otherName}.`)
					end
				end
			end)
		end
		
		context.keybinds[name] = action
	end
	return action
end

function Keybind:Enable(context)
	for name, v in keybinds do
		v.context.Enabled = true --name == context or name == ALWAYS_ON_STATE
	end
	Keybind.CurrentContext = context
end

function Keybind:Disable(context)
	local ctx = keybinds[context]
	if ctx then
		ctx.context.Enabled = false
		
		if Keybind.CurrentContext == context then
			Keybind.CurrentContext = ""
		end
	end
end

function Keybind:Destroy(context: string)
	local ctx = keybinds[context]
	if ctx then
		ctx.context:Destroy()
	end
	keybinds[context] = nil
end

return Keybind