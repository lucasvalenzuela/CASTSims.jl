module CASTSims

using CosmoReaderBase.ConfigManager
using Printf: Printf
using GadgetReader
using GZip
using Memoize

include("boxes.jl")
include("getters.jl")
include("properties.jl")

using .Properties
const P = Properties

export get_box1_versions, CosmoBox, ZoomBox, IsolatedBox, Box0, Box1, Box2, Box2b, Box3, Box4

end
