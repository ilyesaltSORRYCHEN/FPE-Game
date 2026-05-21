--!strict
--!native

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TypeDefinitions = require(ReplicatedStorage.Shared.Packages.FastCast2.TypeDefinitions)

type validcast = TypeDefinitions.ActiveCastData | TypeDefinitions.ActiveBlockcastData | TypeDefinitions.ActiveSpherecastData

local function GetPositionAtTime(
	time: number,
	origin: Vector3,
	initialVelocity: Vector3,
	acceleration: Vector3
): Vector3
	local force =
		Vector3.new((acceleration.X * time ^ 2) / 2, (acceleration.Y * time ^ 2) / 2, (acceleration.Z * time ^ 2) / 2)
	return origin + (initialVelocity * time) + force
end

local function GetVelocityAtTime(time: number, initialVelocity: Vector3, acceleration: Vector3): Vector3
	return initialVelocity + acceleration * time
end

local function GetTrajectoryInfo(
	cast: validcast,
	index: number
): { [number]: Vector3 }
	assert(cast.StateInfo.UpdateConnection ~= nil, "ERR_OBJECT_DISPOSED")
	local trajectories = cast.StateInfo.Trajectories
	local trajectory = trajectories[index]
	local duration = trajectory.EndTime - trajectory.StartTime

	local origin = trajectory.Origin
	local vel = trajectory.InitialVelocity
	local accel = trajectory.Acceleration

	return { GetPositionAtTime(duration, origin, vel, accel), GetVelocityAtTime(duration, vel, accel) }
end

local utils = {}

function utils.GetPosition(cast: validcast): Vector3
    local trajectories = cast.StateInfo.Trajectories
    local lastTrajectory = trajectories[#trajectories]

    if lastTrajectory.StartTime == cast.StateInfo.TotalRuntime then
        return lastTrajectory.Origin
    else
        return GetTrajectoryInfo(cast, #trajectories)[1]
    end
end

function utils.GetVelocity(cast: validcast): Vector3
    local trajectories = cast.StateInfo.Trajectories
    local lastTrajectory = trajectories[#trajectories]

    if lastTrajectory.StartTime == cast.StateInfo.TotalRuntime then
        return lastTrajectory.InitialVelocity
    else
        return GetTrajectoryInfo(cast, #trajectories)[2]
    end
end

function utils.GetAcceleration(cast: validcast): Vector3
    local trajectories = cast.StateInfo.Trajectories
    local lastTrajectory = trajectories[#trajectories]

    return lastTrajectory.Acceleration
end

function utils.GetExtraData(cast: validcast): any
	return cast.UserData.ExtraData
end

function utils.GetCosmeticBulletInstance(cast: validcast): Instance?
	return cast.RayInfo.CosmeticBulletObject
end

function utils.SetPosiiton(cast: validcast, position: Vector3)
    local trajectories = cast.StateInfo.Trajectories
    local lastTrajectory = trajectories[#trajectories]

    if lastTrajectory.StartTime == cast.StateInfo.TotalRuntime then
		lastTrajectory.Origin = position
	else
		lastTrajectory.EndTime = cast.StateInfo.TotalRuntime

		local veloAtPoint = GetTrajectoryInfo(cast, #trajectories)[2]

		table.insert(cast.StateInfo.Trajectories, {
			StartTime = cast.StateInfo.TotalRuntime,
			EndTime = -1,
			Origin = position,
			InitialVelocity = veloAtPoint,
			Acceleration = lastTrajectory.Acceleration,
		})
		cast.StateInfo.CancelHighResCast = true
	end
end

function utils.SetVelocity(cast: validcast, velocity: Vector3)
    local trajectories = cast.StateInfo.Trajectories
    local lastTrajectory = trajectories[#trajectories]

    if lastTrajectory.StartTime == cast.StateInfo.TotalRuntime then
		lastTrajectory.InitialVelocity = velocity
	else
		lastTrajectory.EndTime = cast.StateInfo.TotalRuntime

		local point = GetTrajectoryInfo(cast, #trajectories)[1]

		table.insert(cast.StateInfo.Trajectories, {
			StartTime = cast.StateInfo.TotalRuntime,
			EndTime = -1,
			Origin = point,
			InitialVelocity = velocity,
			Acceleration = lastTrajectory.Acceleration,
		})
		cast.StateInfo.CancelHighResCast = true
	end
end

function utils.SetAcceleration(cast: validcast, acceleration: Vector3)
    local trajectories = cast.StateInfo.Trajectories
    local lastTrajectory = trajectories[#trajectories]

    if lastTrajectory.StartTime == cast.StateInfo.TotalRuntime then
		lastTrajectory.Acceleration = acceleration
	else
		lastTrajectory.EndTime = cast.StateInfo.TotalRuntime

		local info = GetTrajectoryInfo(cast, #trajectories)
        local point = info[1]
        local veloAtPoint = info[2]

		table.insert(cast.StateInfo.Trajectories, {
			StartTime = cast.StateInfo.TotalRuntime,
			EndTime = -1,
			Origin = point,
			InitialVelocity = veloAtPoint,
			Acceleration = acceleration,
		})
		cast.StateInfo.CancelHighResCast = true
	end
end

return utils