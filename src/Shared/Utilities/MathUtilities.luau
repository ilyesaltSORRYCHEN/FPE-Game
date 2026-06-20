--!native

local MathUtils = {}

function MathUtils.lerp(a: number, b: number, alpha: number): number
    return a + (b-a) * alpha
end

return MathUtils