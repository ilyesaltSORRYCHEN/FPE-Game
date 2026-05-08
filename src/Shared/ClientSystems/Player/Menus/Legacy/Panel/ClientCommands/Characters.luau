local Command = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Actors = Assets:FindFirstChild("Actors")

function Command.Setup(_, ClientBind : BindableEvent, Frame : Frame)
	Command.Buttons = {}

	local OptionsFrame = script.Options:Clone()

	for _, CharacterType in {"Executioner", "Survivor"} do
		local TypeFolder = Actors:FindFirstChild(`{CharacterType}s`)
		for _, Character in TypeFolder:GetChildren() do
			if not Character:GetAttribute("IgnoreAdmin") then
				local NewCharacterButton = script.Button:Clone()
				NewCharacterButton.Name = Character.Name
				NewCharacterButton.Text = `{Character.Name} ({CharacterType})`
				NewCharacterButton.Parent = OptionsFrame
				
				NewCharacterButton.MouseButton1Click:Connect(function()
					ClientBind:Fire(script.Name, Character.Name, CharacterType)
				end)
			end
		end
	end
	
	return OptionsFrame
end

return Command
