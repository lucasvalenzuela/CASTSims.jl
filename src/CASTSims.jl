module CASTSims

using GadgetReader: GadgetSimulation
using Memoize: @memoize
using Printf: Printf

include("boxes.jl")
include("getters.jl")

export get_box1_versions, Box0, Box1, Box2, Box2b, Box3, Box4

end
