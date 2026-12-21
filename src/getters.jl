# The simulations of the boxes, by their directory.
const _BOXES = Dict{String,GadgetSimulation}()
const _BOXES_LOCK = ReentrantLock()

"""
    get_box(box::BoxParams) -> GadgetSimulation

Returns the simulation of the box parameters, which is created once per directory and then kept until
[`clear_boxes!`](@ref) is called. Its auxiliary directory is the cache directory of the box if that exists.

This is not exported.
"""
function get_box(box::BoxParams)
    dir = joinpath(get_magneticum_dir(), box.reldir)
    return @lock _BOXES_LOCK get!(_BOXES, dir) do
        auxdir = joinpath(get_cache_dir(), box.reldir)
        GadgetSimulation(dir; name=box.name, auxdir=isdir(auxdir) ? auxdir : nothing)
    end
end

"""
    CASTSims.clear_boxes!()

Removes the simulations of the boxes kept by [`Box0`](@ref) and the other box functions, which then create new
simulations when called again.

# Examples
```julia
julia> sim = Box4();

julia> CASTSims.clear_boxes!();

julia> Box4() === sim
false
```
"""
function clear_boxes!()
    @lock _BOXES_LOCK empty!(_BOXES)
    return nothing
end

"""
    Box0(res=:mr, type=:bao)

Returns Box0.
"""
Box0(res=:mr, type=:bao) = get_box(box_params(:Box0, res, type))

"""
    Box1(res=:mr, type=:bao)
    Box1(vals::NamedTuple)

Returns Box1.

For the second method, `vals` needs to have the following fields: `Ωm`, `Ωb`, `σ8`, `h`, and as last field a
postfix for the filename. The available parameter values can be obtained with [`get_box1_versions`](@ref).
This loads the cosmological test boxes of Box1 (mr).
"""
Box1(res=:mr, type=:bao) = get_box(box_params(:Box1, res, type))
Box1(vals::NamedTuple) = get_box(box_params(:Box1, vals))

"""
    Box2(res=:hr, type=:bao)

Returns Box2.
"""
Box2(res=:hr, type=:bao) = get_box(box_params(:Box2, res, type))

"""
    Box2b(res=:hr, type=:bao)

Returns Box2b.
"""
Box2b(res=:hr, type=:bao) = get_box(box_params(:Box2b, res, type))

"""
    Box3(res=:hr, type=:bao)

Returns Box3.

The `type` can also be `:lisa` for `res=:uhr` (the default for `:uhr`) and `res=:hr`.
"""
Box3(res=:hr, type=:bao) = get_box(box_params(:Box3, res, type))

"""
    Box4(res=:uhr, type=:bao)

Returns Box4.
"""
Box4(res=:uhr, type=:bao) = get_box(box_params(:Box4, res, type))
