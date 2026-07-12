--!strict

local Songs = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Assets = Shared.Assets
local Sounds = Assets.Sounds

local MainFolder = script.Parent.Parent

Songs.Current = {}

--[[
	Shows the Player a Visualization of the Current Song
	in the form of a UI Animation of a Vinyl, Title, and
	the Album it's originating from.
	@param Show boolean - If the Song Visualization should be shown or not.
	@param Instant boolean? - If the Song Visualization should be shown instantly.
]]
function Songs:Show(Show : boolean, Instant : boolean?)
	local SongFrame = Songs.Frame:FindFirstChild("Song")
	local Duration : number = Instant and 0 or 1.5


	local CurrentSong = SongFrame.Playing
	local Album = SongFrame.Album
	local Vinyl = Album.Vinyl


	local Positions = {
		Show = {
			Playing = UDim2.fromScale(0.19, CurrentSong.Position.Y.Scale);
			Album = UDim2.fromScale(0, Album.Position.Y.Scale);
			Vinyl = UDim2.fromScale(0.55, Vinyl.Position.Y.Scale);
		};
		Hide = {
			Playing = UDim2.fromScale(-0.65, CurrentSong.Position.Y.Scale);
			Album = UDim2.fromScale(-0.18, Album.Position.Y.Scale);
			Vinyl = UDim2.fromScale(-0.18, Vinyl.Position.Y.Scale);
		};
	}


	for Type : string, IsShowing : boolean in {["Show"] = true; ["Hide"] = false;} do
		for i, v in Positions[Type] do
			if IsShowing == Show then
				local Formatted = if Album:FindFirstChild(i) then Album[i] else SongFrame[i]

				Tweens.Default(Formatted, "Position", v, {["Duration"] = Duration}):Play()
			end
		end
	end

	return
end




local function Update()
	table.clear(Songs.Current)
	for _, Song : Sound in Sounds.Music.Shop:GetChildren() do
		table.insert(Songs.Current, Song.Name)
	end
end



--[[
	Begins Cycling Songs based on the Current Shopkeeper.
]]
function Songs:Start(Menu : ShopMenu)
	local SongFrame = Menu:FindFirstChild("Song")
	Update()
	
	for i = 1, #Shop.Songs do
		task.wait(1)
		local FinalDuration = 0
		local Song = Sounds.Music.Shop:FindFirstChild(Util:Randomize(Shop.Songs)) :: Sound

		Song:Play()
		Song.Looped = false
		FinalDuration = Song.TimeLength
		Sounds.SFX.RecordScratch:Play()
		Shop.PlayingSong = true
		SongFrame.Playing.Text = `Now Playing: {Song.Name} - By {Song:GetAttribute("Credits") or "Anonymous"}`

		task.delay(0.25, ShowPlayingSong, true, false)

		task.delay(5.25, ShowPlayingSong, false, false)

		repeat
			if not Shop.PlayingSong then return end
			task.wait(1)
			FinalDuration -= 1
		until FinalDuration <= 0

		table.remove(Shop.Songs, table.find(Shop.Songs, Song.Name))

		if Shop.PlayingSong and i == #Shop.Songs then
			task.delay(2, function()
				StartSongs()
			end)
		end
	end
end

type ShopMenu = typeof(MainFolder.Shop.Shop)

return Songs