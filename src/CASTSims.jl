module CASTSims

using GadgetReader: GadgetSimulation
using Printf: Printf

include("directories.jl")
include("boxes.jl")

export get_box1_versions, Box0, Box1, Box2, Box2b, Box3, Box4
public get_magneticum_dir, get_aux_dir, box_runs, box_dir, clear_boxes!

end
