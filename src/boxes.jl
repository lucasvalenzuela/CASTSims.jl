# The name of a box and its directory relative to the Magneticum directory and the auxiliary directory.
struct BoxParams
    name::String
    reldir::String
end

# The available resolutions and types of a box.
function _box_table(box::Symbol)
    # the directories are given with '/' and joined with the separator of the system
    p(name, reldir) = BoxParams(name, joinpath(split(reldir, '/')...))
    if box === :Box0
        return Dict(
            (:mr, :bao) => p("Box0 (mr)", "Box0/mr_bao"),
            (:mr, :dm) => p("Box0 (mr,dm)", "Box0/mr_dm"),
        )
    elseif box === :Box1
        return Dict(
            (:mr, :bao) => p("Box1 (mr)", "Box1a/mr_bao"),
            (:mr, :dm) => p("Box1 (mr,dm)", "Box1a/mr_dm"),
        )
    elseif box === :Box2
        return Dict(
            (:hr, :bao) => p("Box2 (hr)", "Box2/hr_bao"),
            (:hr, :dm) => p("Box2 (hr,dm)", "Box2/hr_dm"),
        )
    elseif box === :Box2b
        return Dict(
            (:hr, :bao) => p("Box2b (hr)", "Box2b/hr_bao"),
            (:hr, :dm) => p("Box2b (hr,dm)", "Box2b/hr_dm"),
        )
    elseif box === :Box3
        return Dict(
            (:hr, :bao) => p("Box3 (hr)", "Box3/hr_bao"),
            (:hr, :lisa) => p("Box3 (hr,lisa)", "Box3/hr_lisa"),
            (:hr, :dm) => p("Box3 (hr,dm)", "Box3/hr_dm"),
            (:uhr, :bao) => p("Box3 (uhr,lisa)", "Box3/uhr_lisa"),
            (:uhr, :lisa) => p("Box3 (uhr,lisa)", "Box3/uhr_lisa"),
        )
    elseif box === :Box4
        # The baryonic Box4 (uhr) is in uhr_test at the USM and in uhr_bao at the LRZ, and only the USM has Box4 (hr).
        dir = joinpath(get_magneticum_dir(), "Box4")
        uhr_bao = isdir(joinpath(dir, "uhr_test")) ? "Box4/uhr_test" : "Box4/uhr_bao"
        table =
            Dict((:uhr, :bao) => p("Box4 (uhr)", uhr_bao), (:uhr, :dm) => p("Box4 (uhr,dm)", "Box4/uhr_dm"))
        if isdir(joinpath(dir, "hr_kobayashi"))
            table[(:hr, :bao)] = p("Box4 (hr)", "Box4/hr_kobayashi")
        end
        return table
    end
    return error("no table for the box $box")
end

# The default resolutions of the boxes, which have to match the default arguments of the box functions. The default
# type is :bao.
const DEFAULT_RES = (Box0=:mr, Box1=:mr, Box2=:hr, Box2b=:hr, Box3=:hr, Box4=:uhr)

function box_params(box::Symbol, res=DEFAULT_RES[box], type=:bao)
    table = _box_table(box)
    haskey(table, (res, type)) && return table[(res, type)]
    available = join(("($(repr(r)), $(repr(t)))" for (r, t) in sort!(collect(keys(table)))), ", ")
    throw(
        ArgumentError(
            "$box is not available for the resolution $(repr(res)) and the type $(repr(type)); the available " *
            "(resolution, type) are $available",
        ),
    )
end

function box_params(box::Symbol, vals::NamedTuple)
    box === :Box1 || throw(ArgumentError("only Box1 has versions with other parameters, not $box"))
    issetequal(keys(vals), (:Ωm, :Ωb, :σ8, :h, :postfix)) || throw(
        ArgumentError(
            "the parameters of a version of Box1 have to be Ωm, Ωb, σ8, h, and postfix, but are " *
            join(keys(vals), ", "),
        ),
    )
    (; Ωm, Ωb, σ8, h, postfix) = vals
    fixed(n, x) = Printf.format(Printf.Format("%.$(n)f"), x)
    name = join(("mr", fixed(3, Ωm), fixed(4, Ωb), fixed(3, σ8), fixed(3, h)), "_")
    isempty(postfix) || (name *= "_$postfix")
    return BoxParams("Box1 (mr,paramtest)", joinpath("Box1a", name))
end

"""
    get_box1_versions()

Returns the cosmological parameters of the versions of Box1 (mr) in the Magneticum directory, which can be passed to
[`Box1`](@ref). The parameters are `NamedTuple`s with the fields `Ωm`, `Ωb`, `σ8`, `h`, and `postfix`, the end of
the name of the directory or `""`.

# Examples
```jldoctest
julia> get_box1_versions()
1-element Vector{@NamedTuple{Ωm::Float64, Ωb::Float64, σ8::Float64, h::Float64, postfix::String}}:
 (Ωm = 0.272, Ωb = 0.0456, σ8 = 0.809, h = 0.704, postfix = "")
```
"""
function get_box1_versions()
    path = joinpath(get_magneticum_dir(), "Box1a")
    boxes = filter!(startswith("mr_0"), readdir(path))
    return _get_box1_version_params.(boxes)
end

function _get_box1_version_params(name)
    vals = split(name, "_")
    v = @views parse.(Float64, vals[2:5])
    postfix = length(vals) == 5 ? "" : String(vals[6])
    return (Ωm=v[1], Ωb=v[2], σ8=v[3], h=v[4], postfix)
end

# The simulations of the boxes, by their directory.
const _BOXES = Dict{String,GadgetSimulation}()
const _BOXES_LOCK = ReentrantLock()

# Returns the simulation of the box, which is created once per directory and kept until `clear_boxes!` is called. Its
# auxdir is the subdirectory of the box in the auxiliary directory if that exists.
function get_box(box::BoxParams)
    dir = joinpath(get_magneticum_dir(), box.reldir)
    return @lock _BOXES_LOCK get!(_BOXES, dir) do
        auxroot = get_aux_dir()
        auxdir = isnothing(auxroot) ? nothing : joinpath(auxroot, box.reldir)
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
baryons and `:dm` for the dark-matter-only run. [`CASTSims.box_runs`](@ref) returns the available `(res, type)`.
The boxes are described in [Dolag et al. (2025)](https://scixplorer.org/abs/2025arXiv250401061D/abstract).

The box is read from the Magneticum directory ([`CASTSims.get_magneticum_dir`](@ref)). Each box is created once and
kept until [`CASTSims.clear_boxes!`](@ref) is called, which is needed for changes of the environment variables
`MAGNETICUM_DIR` and `MAGNETICUM_AUX_DIR` to apply to boxes that were already created. If the box has a
subdirectory in the auxiliary directory ([`CASTSims.get_aux_dir`](@ref)), that is the `auxdir` of the simulation,
which holds its auxiliary files.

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
baryons and `:dm` for the dark-matter-only run. [`CASTSims.box_runs`](@ref) returns the available `(res, type)`.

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
baryons and `:dm` for the dark-matter-only run. [`CASTSims.box_runs`](@ref) returns the available `(res, type)`.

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
baryons and `:dm` for the dark-matter-only run. [`CASTSims.box_runs`](@ref) returns the available `(res, type)`.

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
dark-matter-only run. [`CASTSims.box_runs`](@ref) returns the available `(res, type)`. The ultra-high resolution has
only the `:lisa` run, which is also returned for `(:uhr, :bao)`.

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
baryons and `:dm` for the dark-matter-only run. [`CASTSims.box_runs`](@ref) returns the available `(res, type)`.
Only the USM has the run `(:hr, :bao)`. The baryonic run `(:uhr, :bao)` is read from the directory `Box4/uhr_test` if
that exists, as at the USM, and otherwise from `Box4/uhr_bao`.

See [`Box0`](@ref) for where the boxes are read from.

# Examples
```jldoctest
julia> Box4(:uhr, :dm)
Simulation: Box4 (uhr,dm)
```
"""
Box4(res=:uhr, type=:bao) = get_box(box_params(:Box4, res, type))

const BOX_FUNCTIONS = (Box0, Box1, Box2, Box2b, Box3, Box4)

# The name of the box of a box function, e.g. :Box4 for Box4.
function _box_name(box)
    box in BOX_FUNCTIONS || throw(
        ArgumentError(
            "the box has to be one of the functions $(join(BOX_FUNCTIONS, ", ")), but is $(repr(box))",
        ),
    )
    return nameof(box)
end

"""
    CASTSims.box_runs(box) -> Vector{Tuple{Symbol,Symbol}}

Returns the resolutions and types `(res, type)` that are available for the box function `box`, e.g. [`Box3`](@ref). The
versions of Box1 with other cosmological parameters are returned by [`get_box1_versions`](@ref).

# Examples
```jldoctest
julia> CASTSims.box_runs(Box3)
5-element Vector{Tuple{Symbol, Symbol}}:
 (:hr, :bao)
 (:hr, :dm)
 (:hr, :lisa)
 (:uhr, :bao)
 (:uhr, :lisa)
```
"""
box_runs(box) = sort!(collect(keys(_box_table(_box_name(box)))))

"""
    CASTSims.box_dir(box[, res[, type]])
    CASTSims.box_dir(Box1, vals::NamedTuple)

Returns the directory of the box function `box`, e.g. [`Box4`](@ref), with the resolution `res` and the type `type`,
or of the version of Box1 with the parameters `vals` (see [`get_box1_versions`](@ref)). The arguments and their
defaults are the ones of the box function.

The directory is in the Magneticum directory ([`CASTSims.get_magneticum_dir`](@ref)). To create a simulation of a
box with other keyword arguments than the box functions use, pass it to `GadgetSimulation`.

# Examples
```jldoctest
julia> relpath(CASTSims.box_dir(Box4, :uhr, :dm), CASTSims.get_magneticum_dir())
"Box4/uhr_dm"

julia> GadgetSimulation(CASTSims.box_dir(Box4, :uhr, :dm); name="Box4 (uhr,dm)", auxdir=mktempdir())
Simulation: Box4 (uhr,dm)
```
"""
box_dir(box, args...) = joinpath(get_magneticum_dir(), box_params(_box_name(box), args...).reldir)
