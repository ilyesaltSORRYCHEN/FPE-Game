local Players 	 = game:GetService('Players')
local Utilities  = require(game.ReplicatedStorage.Shared.Utilities.Utilities)
local PanelUtils = {}





--[[
	Adds a player to the panel's player list.
]]
function PanelUtils.AddPlayerToVictims(Plr : Player, Template : TextButton) : (TextButton)
	local Clone 			  = Template:Clone()
	Clone.Parent 			  = Template.Parent
	 local succ, cid : string = pcall(Players.GetUserThumbnailAsync, Players, Plr.UserId,  Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size180x180)
	 if succ then
		Clone.UserThumbnail.Image = cid
	end;
	Clone.PlayerName.Text	  = `{Plr.DisplayName} (@{Plr.Name})`
	Clone.Visible = true
	
	return Clone :: TextButton
end;


function PanelUtils.SetCurrentCharacterUi<T>() : (T)
	
end;



return PanelUtils
