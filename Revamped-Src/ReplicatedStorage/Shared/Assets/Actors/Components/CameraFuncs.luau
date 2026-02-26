local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Utilities = require(ReplicatedStorage.Shared.Libraries.Utilities)

local CameraFuncs = {}

function CameraFuncs.Zoom(cam : Camera, TI : TweenInfo, fov : number) : (Tween)
	return Utilities.Tween(cam, TI, {FieldOfView = fov}, "Play") :: (Tween);
end;


return CameraFuncs
