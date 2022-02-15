module CASTSims

using Bijections
using Formatting
using GadgetReader
using Memoize

include("boxes.jl")
include("getters.jl")
include("properties.jl")

using .Properties
const P = Properties

export get_box1_versions, CosmoBox, ZoomBox, Box0, Box1, Box2, Box2b, Box3, Box4

end
