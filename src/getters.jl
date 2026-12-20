"""
    get_box(box::CosmoBoxParams) -> GadgetSimulation

Returns the simulation of the box parameters. Its auxiliary directory is the cache directory of the box if that
exists.

This is not exported.
"""
@memoize function get_box(box::CosmoBoxParams)
    auxdir = !isnothing(box.cachedir) && isdir(box.cachedir) ? box.cachedir : nothing
    return GadgetSimulation(box.dir; name=box.name, auxdir)
end

"""
    Box0(res=:mr, type=:bao)

Returns Box0.
"""
@memoize Box0(res=:mr, type=:bao) = get_box(box0_params(res, type))

"""
    Box1(res=:mr, type=:bao)
    Box1(vals::NamedTuple)

Returns Box1.

For the second method, `vals` needs to have the following fields: `Ωm`, `Ωb`, `σ8`, `h`, and as last field a
postfix for the filename. The available parameter values can be obtained with [`get_box1_versions`](@ref).
This loads the cosmological test boxes of Box1 (mr).
"""
@memoize Box1(res=:mr, type=:bao) = get_box(box1_params(res, type))
@memoize Box1(vals::NamedTuple) = get_box(box1_params(vals))

"""
    Box2(res=:hr, type=:bao)

Returns Box2.
"""
@memoize Box2(res=:hr, type=:bao) = get_box(box2_params(res, type))

"""
    Box2b(res=:hr, type=:bao)

Returns Box2b.
"""
@memoize Box2b(res=:hr, type=:bao) = get_box(box2b_params(res, type))

"""
    Box3(res=:hr, type=:bao)

Returns Box3.

The `type` can also be `:lisa` for `res=:uhr` (the default for `:uhr`) and `res=:hr`.
"""
@memoize Box3(res=:hr, type=:bao) = get_box(box3_params(res, type))

"""
    Box4(res=:uhr, type=:bao)

Returns Box4.
"""
@memoize Box4(res=:uhr, type=:bao) = get_box(box4_params(res, type))
