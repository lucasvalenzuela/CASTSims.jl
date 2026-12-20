# The simulations of the boxes, by their directory.
const _BOXES = Dict{String,GadgetSimulation}()
const _BOXES_LOCK = ReentrantLock()

# Returns the simulation of the box, which is created once per directory and kept until `clear_boxes!` is called. Its
# auxiliary directory is the directory of the box in the cache directory if that exists.
function get_box(box::BoxParams)
    dir = joinpath(get_magneticum_dir(), box.reldir)
    return @lock _BOXES_LOCK get!(_BOXES, dir) do
        cachedir = get_cache_dir()
        auxdir = isnothing(cachedir) ? nothing : joinpath(cachedir, box.reldir)
        GadgetSimulation(dir; name=box.name, auxdir=(!isnothing(auxdir) && isdir(auxdir) ? auxdir : nothing))
    end
end

"""
    CASTSims.clear_boxes!()

Removes the simulations of the boxes kept by [`Box0`](@ref) and the other box functions, which then create new
simulations when called again.

# Examples
```jldoctest
julia> sim = Box4();

julia> CASTSims.clear_boxes!()

julia> Box4() === sim
false
```
"""
function clear_boxes!()
    @lock _BOXES_LOCK empty!(_BOXES)
    return nothing
end

"""
    Box0(res=:mr, type=:bao) -> GadgetSimulation

Returns the Magneticum box Box0 with the resolution `res` and the type `type`, which is `:bao` for the run with
baryons and `:dm` for the dark-matter-only run. The available `(res, type)` are `(:mr, :bao)` and `(:mr, :dm)`.
The boxes are described in [Dolag et al. (2025)](https://scixplorer.org/abs/2025arXiv250401061D/abstract).

The box is read from the Magneticum directory ([`CASTSims.get_magneticum_dir`](@ref)). Each box is created once and
kept until [`CASTSims.clear_boxes!`](@ref) is called, which is needed for changes of
the environment variables `MAGNETICUM_DIR` and `MAGNETICUM_CACHE_DIR` to apply to boxes that were already created. If the box has a directory in the cache directory
([`CASTSims.get_cache_dir`](@ref)), that is the directory of the auxiliary files of the simulation, `auxdir`.

# Examples
```jldoctest
julia> Box0()
Simulation: Box0 (mr)
```
"""
Box0(res=:mr, type=:bao) = get_box(box_params(:Box0, res, type))

"""
    Box1(res=:mr, type=:bao) -> GadgetSimulation
    Box1(vals::NamedTuple) -> GadgetSimulation

Returns the Magneticum box Box1 with the resolution `res` and the type `type`, which is `:bao` for the run with
baryons and `:dm` for the dark-matter-only run. The available `(res, type)` are `(:mr, :bao)` and `(:mr, :dm)`.

The second method returns the version of Box1 (mr) with the cosmological parameters `vals`, with the fields `Ωm`,
`Ωb`, `σ8`, `h`, and `postfix`, as returned by [`get_box1_versions`](@ref).

See [`Box0`](@ref) for where the boxes are read from.

# Examples
```jldoctest
julia> Box1()
Simulation: Box1 (mr)

julia> Box1(first(get_box1_versions()))
Simulation: Box1 (mr,paramtest)
```
"""
Box1(res=:mr, type=:bao) = get_box(box_params(:Box1, res, type))
Box1(vals::NamedTuple) = get_box(box_params(:Box1, vals))

"""
    Box2(res=:hr, type=:bao) -> GadgetSimulation

Returns the Magneticum box Box2 with the resolution `res` and the type `type`, which is `:bao` for the run with
baryons and `:dm` for the dark-matter-only run. The available `(res, type)` are `(:hr, :bao)` and `(:hr, :dm)`.

See [`Box0`](@ref) for where the boxes are read from.

# Examples
```jldoctest
julia> Box2()
Simulation: Box2 (hr)
```
"""
Box2(res=:hr, type=:bao) = get_box(box_params(:Box2, res, type))

"""
    Box2b(res=:hr, type=:bao) -> GadgetSimulation

Returns the Magneticum box Box2b with the resolution `res` and the type `type`, which is `:bao` for the run with
baryons and `:dm` for the dark-matter-only run. The available `(res, type)` are `(:hr, :bao)` and `(:hr, :dm)`.

See [`Box0`](@ref) for where the boxes are read from.

# Examples
```jldoctest
julia> Box2b()
Simulation: Box2b (hr)
```
"""
Box2b(res=:hr, type=:bao) = get_box(box_params(:Box2b, res, type))

"""
    Box3(res=:hr, type=:bao) -> GadgetSimulation

Returns the Magneticum box Box3 with the resolution `res` and the type `type`, which is `:bao` for the run with
baryons, `:lisa` for the runs with the model of black hole accretion and AGN feedback of
[Steinborn et al. (2015)](https://scixplorer.org/abs/2015MNRAS.448.1504S/abstract), and `:dm` for the
dark-matter-only run. The available `(res, type)` are `(:hr, :bao)`, `(:hr, :lisa)`, `(:hr, :dm)`, and
`(:uhr, :lisa)`, which is also returned for `(:uhr, :bao)`.

See [`Box0`](@ref) for where the boxes are read from.

# Examples
```jldoctest
julia> Box3(:uhr)
Simulation: Box3 (uhr,lisa)
```
"""
Box3(res=:hr, type=:bao) = get_box(box_params(:Box3, res, type))

"""
    Box4(res=:uhr, type=:bao) -> GadgetSimulation

Returns the Magneticum box Box4 with the resolution `res` and the type `type`, which is `:bao` for the run with
baryons and `:dm` for the dark-matter-only run. The available `(res, type)` are `(:uhr, :bao)` and `(:uhr, :dm)`,
and at the USM also `(:hr, :bao)`. The baryonic run `(:uhr, :bao)` is read from the directory `Box4/uhr_test` if
that exists, as at the USM, and otherwise from `Box4/uhr_bao`.

See [`Box0`](@ref) for where the boxes are read from.

# Examples
```jldoctest
julia> Box4(:uhr, :dm)
Simulation: Box4 (uhr,dm)
```
"""
Box4(res=:uhr, type=:bao) = get_box(box_params(:Box4, res, type))
