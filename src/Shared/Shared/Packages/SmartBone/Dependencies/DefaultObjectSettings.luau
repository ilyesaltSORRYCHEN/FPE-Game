local FORCE_MULTIPLIER = 0.05

return table.freeze({
	Damping = 0.1,
	Stiffness = 0.4,
	Inertia = 0,
	Elasticity = 0.5,
	AnchorDepth = 0,

	AnchorsRotate = false,

	Constraint = "Spring",
	Force = Vector3.yAxis * FORCE_MULTIPLIER,
	Gravity = -Vector3.yAxis * 25,

	WindType = "Hybrid",
	MatchWorkspaceWind = true,
	WindInfluence = 0,
	WindStrength = 0,
	WindSpeed = 0,
	WindDirection = Vector3.zero,

	UpdateRate = 60,
	ActivationDistance = 45,
	ThrottleDistance = 15,
})
