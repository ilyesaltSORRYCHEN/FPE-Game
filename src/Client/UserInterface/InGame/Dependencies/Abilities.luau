--!strict

local Abilities = {}

function Abilities.Update(Frame : Frame, GivenAbilities) : {Frame}
	local NewAbilityButtons = {} :: {Frame}
	
	for _, OldButton : Frame in Frame:GetChildren() do
		if OldButton:IsA("Frame") then
			OldButton:Destroy()
		end
	end
	
	if GivenAbilities then
		for _, NewInput : AbilityBinds in GivenAbilities do
			if NewInput.Name ~= "MainAttack" then
				local AbilityName = NewInput.Name
				local Button = script.AbilityButton:Clone()
				
				Button.Parent = Frame
				Button.Name = AbilityName
				Button.AbilityName.Text = AbilityName
				Button.Keybind.Text = NewInput.Keybind
				
				for _, InputObject in NewInput.InputObjects do
					InputObject.UIButton = Button.Button
				end
				
				table.insert(NewAbilityButtons, Button)
			end
		end
		
		return NewAbilityButtons
	end
end

type AbilityBinds = {
	Name : string;
	Keybind : string;
	InputObjects : {InputBinding};
}

return Abilities