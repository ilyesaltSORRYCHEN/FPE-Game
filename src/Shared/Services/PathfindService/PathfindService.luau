--!strict
--!native

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PathfindTypes = require(ReplicatedStorage.Shared.Services.PathfindService.Dependencies.PathfindTypes)

--[[
    Severed's custom pathfind module

    Author: memes
]]

local Pathfinder = {}
Pathfinder.__index = Pathfinder

function Pathfinder.new(agentInfo: PathfindTypes.AgentInfo, agentModel: Model): PathfindTypes.Pathfinder
    local hum = agentModel:FindFirstChild("Humanoid")
    if not hum then
        warn(`Humanoid not found in {agentModel.Name}`)
        return nil :: any
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {agentModel}

    local self = {
        AgentInfo = agentInfo,

        PathfindStart = nil,
        PathfindFailed = nil,
        WaypointStartMove = nil,
        GoalReached = nil,

        _model = agentModel,
        _humanoid = hum,
        _rayParams = params,
        _destroyed = false
    }
    return setmetatable(self, Pathfinder) :: PathfindTypes.Pathfinder
end

local function canDirectSee(cframe: CFrame, size: number, targetPart: BasePart, params: RaycastParams): boolean
    local newCF = cframe * CFrame.new(0, 3, 0)

    local newPos = newCF.Position
    local targetPos = targetPart.Position

    local cast = workspace:Spherecast(newCF.Position, size, Vector3.new(targetPos.X - newPos.X, 0, targetPos.Z - newPos.Z) * 1.1, params)
    if not cast then return false end

    return cast.Instance:FindFirstAncestorOfClass("Model") == targetPart:FindFirstAncestorOfClass("Model")
end

local function isWithinDistance(p1: Vector3, p2: Vector3, maxDistance: number)
    return (p1 - p2).Magnitude <= maxDistance
end

const isVisualize = false

-- for now it does some basic pathfinding
--[[
    Moves the agent until reaching the part, also tracks it.
	@method MoveToPart
	@within PathfindService

	@param characterToReach Model -- The model the agent will pathfind to
]]
function Pathfinder.MoveToPart(self: PathfindTypes.Pathfinder, characterToReach: Model)
    task.spawn(function()
        
        local self = self
        local partToReach = characterToReach.PrimaryPart
        if not partToReach then
            warn(`Cannot move to {characterToReach.Name} as no primary part exists in its model`)
            return
        end
        if self._destroyed then
            warn(`Cannot move to {characterToReach.Name} as the pathfind object has been destroyed`)
            return
        end
        self._canMove = true

        local agentInfo = self.AgentInfo
        local agentParams = self._rayParams
        local agentModel = self._model
        local agentHum = self._humanoid
        local agentSize = agentInfo.AgentRadius or 4

        local mainConn: RBXScriptConnection
        local blockedConn: RBXScriptConnection
        local isGoalReached = false

        while not isGoalReached and self._canMove do
            local isRecalculate = false
            
            local agentCF = agentModel:GetPivot()
            local agentPos = agentCF.Position

            if blockedConn and blockedConn.Connected then
                blockedConn:Disconnect()
            end

            if mainConn and mainConn.Connected then
                mainConn:Disconnect()
                print("Tried to loop around when main connection is still connected")
            end
            local originalPartPos = partToReach.Position
            
            local goalReachedFunc = self.GoalReached
            local waypointStartMove = self.WaypointStartMove

            if canDirectSee(agentCF, agentSize, partToReach, agentParams) then
                --print("Can directly see")
                if self.PathfindStart then
                    self.PathfindStart()
                end
                agentHum:MoveTo(originalPartPos)

                if waypointStartMove then
                    waypointStartMove({
                        Label = "Walk",
                        Action = Enum.PathWaypointAction.Walk,
                        Position = originalPartPos
                    })
                end

                local checkTime = 0
                mainConn = RunService.Heartbeat:Connect(function(dt: number)  
                    local agentPos = agentModel:GetPivot().Position
                    local targetPos = partToReach.Position

                    checkTime += dt
                    if checkTime >= 0.2 then
                        if not canDirectSee(agentCF, agentSize, partToReach, agentParams) then
                            isRecalculate = true
                            mainConn:Disconnect()
                            return
                        end
                        checkTime = 0
                    end
                    -- If the target changed positions (or moved a range of one stud), disconnect (and then we gotta loop again to process a new path)
                    if not isWithinDistance(targetPos, originalPartPos, 1) then
                        mainConn:Disconnect()
                        return
                    end

                    if isWithinDistance(agentPos, targetPos, agentSize) then
                        isGoalReached = true
                        mainConn:Disconnect()
                        return
                    end
                end)

                while mainConn.Connected do
                    if not self._canMove or isRecalculate then
                        mainConn:Disconnect()
                        break
                    end
                    task.wait()
                end

                if isGoalReached then
                    if goalReachedFunc then
                        goalReachedFunc()
                    end
                    break
                else
                    continue
                end
                
            end

            --print("Calculating path")
            local path = PathfindingService:CreatePath(agentInfo :: {[string]: any})

            local succ = pcall(function()
                path:ComputeAsync(agentPos, originalPartPos)
            end)
            if not self._canMove then
                break
            end
            
            local waypoints = path:GetWaypoints()

            if not succ or #waypoints == 0 then
                if self.PathfindFailed then
                    self.PathfindFailed()
                end
                break
            end

            if isVisualize then
                for _, way in waypoints do
                    local part = Instance.new("Part")
                    part.CanCollide = false
                    part.CanQuery = false
                    part.Anchored = true
                    part.Transparency = .5
                    part.Size = Vector3.new(3,3,3)
                    part.Color = Color3.fromRGB(255, 0, 0)
                    part.Position = way.Position
                    part.Parent = workspace
                end
            end
            if self.PathfindStart then
                self.PathfindStart()
            end

            local waypointCount = #waypoints
            local i = 1
            
            blockedConn = path.Blocked:Once(function()
                isRecalculate = true
            end)

            while i <= waypointCount do
                local waypoint = waypoints[i]
                local wayPos = waypoint.Position

                if waypoint.Label == "Jump" then
                    agentHum.Jump = true
                end
                agentHum:MoveTo(wayPos)

                if waypointStartMove then
                    waypointStartMove(waypoint :: PathfindTypes.WaypointData)
                end
                
                local waypointReached = false
                local isSkip = false
                local checkTime = 0
                mainConn = RunService.Heartbeat:Connect(function(dt: number)
                    checkTime += dt
                    local agentPos = agentModel:GetPivot().Position
                    local targetPos = partToReach.Position

                    if checkTime >= .1 then
                        if i < waypointCount - 2 and canDirectSee(agentModel:GetPivot(), agentSize, partToReach, agentParams) then
                            isRecalculate = true
                            mainConn:Disconnect()
                            return
                        end
                        
                        checkTime = 0
                    end

                    if isWithinDistance(wayPos, agentPos, agentSize) then
                        waypointReached = true
                        mainConn:Disconnect()
                        return
                    end
                    
                    
                    if not isWithinDistance(targetPos, originalPartPos, 1) then
                        isRecalculate = true
                        mainConn:Disconnect()
                        return
                    end

                    -- Skipping logic
                    if i < waypointCount then
                        local nextWaypoint = waypoints[i + 1]

                        local dirToCurrentWaypoint = agentPos - wayPos
                        local dirToNextWaypoint = agentPos - nextWaypoint.Position
                        if Vector3.new(dirToNextWaypoint.X, 0, dirToNextWaypoint.Z).Unit:Dot(Vector3.new(dirToCurrentWaypoint.X, 0, dirToCurrentWaypoint.Z).Unit) < 0 then
                            isSkip = true
                            mainConn:Disconnect()
                            return
                        end
                    end

                    if isWithinDistance(agentPos, targetPos, agentSize) then
                        isGoalReached = true
                        mainConn:Disconnect()
                        return
                    end


                end)

                while mainConn.Connected do
                    if not self._canMove or isRecalculate or isSkip then
                        mainConn:Disconnect()
                        break
                    end
                    task.wait()
                end

                if isSkip then
                    --print("skipped")
                    i += 1
                    continue
                end

                if not self._canMove or isRecalculate or isGoalReached then
                    break
                end

                if waypointReached then
                    --print("reached waypoint")
                    i += 1
                else
                    break
                end
                
            end
            
            -- if isRecalculate then
            --     continue
            -- end

            if isGoalReached then
                if goalReachedFunc then
                    goalReachedFunc()
                end
                break
            else
                continue
            end

        end
    end)
end

function Pathfinder.StopMove(self: PathfindTypes.Pathfinder)
    if self._destroyed then
        return
    end

    self._humanoid:MoveTo(self._model:GetPivot().Position)
    self._canMove = false
end

function Pathfinder.Destroy(self: PathfindTypes.Pathfinder)
    self:StopMove()
    self._destroyed = true
end

return Pathfinder