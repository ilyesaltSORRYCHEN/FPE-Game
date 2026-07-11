--!strict
--!optimize 2

local Abilities = {}

--[[
	@param abilities - Abilities as returned by Abilities/Actor:GetAbilities()
]]
function Abilities.Update(frame : Frame, abilities) : {Frame}?
	local abilityButtons = {} :: {Frame}
	
	for _, oldButton : Frame in frame:GetChildren() do
		if oldButton:IsA("Frame") then
			oldButton:Destroy()
		end
	end
	
	if abilities then
		for _, newInput : AbilityBinds in abilities do
			if newInput.Name ~= "MainAttack" then
				local AbilityName = newInput.Name
				local Button = script.AbilityButton:Clone()
				
				Button.Parent = frame
				Button.Name = AbilityName
				Button.AbilityName.Text = AbilityName
				Button.Keybind.Text = newInput.Keybind
				
				for _, InputObject in newInput.InputObjects do
					InputObject.UIButton = Button.Button
				end
				
				table.insert(abilityButtons, Button)
			end
		end
		
		return abilityButtons
	end
	return nil
end

type AbilityBinds = {
	Name : string;
	Keybind : string;
	InputObjects : {InputBinding};
}

return Abilities