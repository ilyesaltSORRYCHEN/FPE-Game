--!strict

--[[
	Library of some sound utilties.
	
	author: @cpuregister (@chenerations on cord)
]]


local SoundServices = {}


local UtilFolder = script.Parent
local Utilities = require(UtilFolder.Utilities)


--Fetch a random sound from a folder of sounds.
local function FolderSoundHandler(Folder: Folder): (Sound)
	return Utilities:Randomize(Folder:GetChildren()) :: Sound;
end;


---Check if a sound already exists in an origin, if it already does we wont clone it.
local function ReturnIsCached(Origin : Instance, Sound : Sound): (Sound)
	local SoundToPlay:Sound
	local CachedSound:Sound = Origin:FindFirstChild(Sound.Name)  :: Sound

	if not CachedSound then 
		SoundToPlay = Sound:Clone():: Sound;
	else 
		SoundToPlay = CachedSound;
	end;

	return SoundToPlay :: Sound
end



--[[
	Play a sound from an origin point, if not provided the sound will just be played directly.
    If a folder with sounds is provided instead of a sound, a random sound from that folder will be played.
    @param Origin BasePart The origin to play the sound from.
]]
function SoundServices.PlaySound(Origin : BasePart?, Sound: Sound | Folder, Play : boolean?, Docache : boolean?): (Sound?)
	local SoundToPlay	:	Sound

	if (not Sound)  then
		return nil
	end


	--If the origin isn't nil, that means we're trying to play it from a part.
	if Origin then

		if (Sound:IsA("Sound")) then 

			if Docache or Docache == nil then 
				SoundToPlay = ReturnIsCached(Origin :: BasePart, Sound :: Sound)
			else 
				SoundToPlay = Sound:Clone()
			end;
			SoundToPlay.Parent = Origin
		elseif (Sound:IsA("Folder")) then
			local RandomSound:Sound = FolderSoundHandler(Sound :: Folder)
			
			if Docache or Docache == nil then
				SoundToPlay = ReturnIsCached(Origin :: BasePart, RandomSound)
			else 
				SoundToPlay = RandomSound:Clone()
			end;
			SoundToPlay.Parent = Origin
		end;

	elseif Sound:IsA("Sound") then  

		print(debug.traceback(`No origin provided.`))
		SoundToPlay = Sound
	elseif Sound:IsA("Folder") then 

		SoundToPlay = FolderSoundHandler(Sound);
	end;

	if Play or Play == nil then 
		SoundToPlay:Play() 
	end;

	return SoundToPlay :: Sound?;
end




return SoundServices