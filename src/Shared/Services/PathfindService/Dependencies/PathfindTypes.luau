local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage.Shared.Packages.Janitor)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

export type WaypointData = {
    Label: string,
    Action: Enum.PathWaypointAction,
    Position: Vector3
}

export type Pathfinder = {
    AgentInfo: AgentInfo,

    -- These hooks are NOT executed concurrently.
    PathfindStart: () -> ()?,
    PathfindFailed: () -> ()?,
    WaypointStartMove: (WaypointData) -> ()?,
    GoalReached: () -> ()?,

    _model: Model,
    _humanoid: Humanoid,
    _rayParams: RaycastParams,
    _destroyed: boolean,
    _canMove: boolean,
    
    MoveToPart: (self: Pathfinder, partToReach: Model) -> (),
    StopMove: (self: Pathfinder) -> (),
    Destroy: (self: Pathfinder) -> ()
}

export type AgentInfo = {
    AgentRadius: number?,      -- Integer
    AgentHeight: number?,      -- Integer
    AgentCanJump: boolean?,
    WaypointSpacing: number?,
    Cost: {[string]: number}?
}



return 0