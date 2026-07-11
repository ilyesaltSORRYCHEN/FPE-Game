
export type Multiplier = {
    _defaultValue: number,
    _newValue: number,
    _multipliers: {[string]: number},
    _multiplierTweenConns: {[string]: RBXScriptConnection},
    _updateCallback: (newValue: number) -> (),

    AddMultiplier: (self: Multiplier, uniqueName: string, value: number, duration: number?) -> (),
    ModifyMultiplier: (self: Multiplier, uniqueName: string, value: number) -> (),
    RemoveMultiplier: (self: Multiplier, uniqueName: string, isSafe: boolean?) -> (),
    ForceRecalculate: (self: Multiplier) -> (),
    ClearMultipliers: (self: Multiplier) -> (),
    GetValue        : (self: Multiplier, isRecalculate: boolean?) -> (number),
    TweenMultiplier: (self: Multiplier, name: string, target: number, time: number, easingStyle: Enum.EasingStyle?, easingDirection: Enum.EasingDirection?, overridePreviousTween: boolean?, forceRecalculated: boolean?) -> (),
    IsTweenPlaying: (self: Multiplier, name: string) -> (boolean),
    StopTween: (self: Multiplier, name: string) -> ()
}

return 0