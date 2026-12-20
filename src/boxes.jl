# The Magneticum directories at the USM and the LRZ, in the order in which they are looked for.
const magneticum_dirs = [
    "/project/hydrosims/Magneticum/",
    "/HydroSims/Magneticum/",
    "/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/",
]
const cache_dirs =
    ["/project/ocean3/Other-Simulations/Magneticum/", "/e/ocean3/Other-Simulations/Magneticum/"]

# The directory in the environment variable `var`, which has to exist.
function _env_dir(var)
    dir = ENV[var]
    isdir(dir) || error("the environment variable $var is $(repr(dir)), which is not a directory")
    return dir
end

"""
    CASTSims.get_magneticum_dir()

Returns the directory of the Magneticum boxes: `ENV["MAGNETICUM_DIR"]` if it is set, which has to be an existing
directory, and otherwise the first of
"/project/hydrosims/Magneticum/", "/HydroSims/Magneticum/", and "/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/"
that exists.

See also [`CASTSims.get_cache_dir`](@ref).

# Examples
```jldoctest
julia> CASTSims.get_magneticum_dir() == ENV["MAGNETICUM_DIR"]
true

julia> withenv("MAGNETICUM_DIR" => "/path/to/nowhere") do
           CASTSims.get_magneticum_dir()
       end
ERROR: the environment variable MAGNETICUM_DIR is "/path/to/nowhere", which is not a directory
```
"""
function get_magneticum_dir()
    haskey(ENV, "MAGNETICUM_DIR") && return _env_dir("MAGNETICUM_DIR")

    for dir in magneticum_dirs
        isdir(dir) && return dir
    end

    return error(
        "none of the Magneticum directories $(join(magneticum_dirs, ", ")) exists; set the environment variable " *
        "MAGNETICUM_DIR to the directory of the Magneticum boxes",
    )
end

"""
    CASTSims.get_cache_dir()

Returns the cache directory of the Magneticum boxes, which holds the auxiliary files of the simulations, such as the
Poor Man's Trees, in the same subdirectories as the boxes in the Magneticum directory. It is
`ENV["MAGNETICUM_CACHE_DIR"]` if it is set, which has to be an existing directory, otherwise the first of "/project/ocean3/Other-Simulations/Magneticum/"
and "/e/ocean3/Other-Simulations/Magneticum/" that exists, and otherwise `nothing`, in which case the boxes have no
directory for auxiliary files.

# Examples
```jldoctest
julia> CASTSims.get_cache_dir() == ENV["MAGNETICUM_CACHE_DIR"]
true
```
"""
function get_cache_dir()
    haskey(ENV, "MAGNETICUM_CACHE_DIR") && return _env_dir("MAGNETICUM_CACHE_DIR")

    for dir in cache_dirs
        isdir(dir) && return dir
    end

    return nothing
end



# The name of a box and its directory relative to the Magneticum directory and the cache directory.
struct BoxParams
    name::String
    reldir::String
end

const BOXES = (:Box0, :Box1, :Box2, :Box2b, :Box3, :Box4)

# The available resolutions and types of a box.
function _box_table(box::Symbol)
    p(name, reldir) = BoxParams(name, reldir)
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
    throw(ArgumentError("the box has to be one of $(join(repr.(BOXES), ", ")), but is $(repr(box))"))
end

function box_params(box::Symbol, res, type)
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
    box === :Box1 || throw(ArgumentError("only :Box1 has versions with other parameters, not $(repr(box))"))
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
    return BoxParams("Box1 (mr,paramtest)", "Box1a/$name")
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

"""
    CASTSims.box_dir(box::Symbol, res::Symbol, type::Symbol)
    CASTSims.box_dir(:Box1, vals::NamedTuple)

Returns the directory of the box `box`, e.g. `:Box4`, with the resolution `res` and the type `type`, or of the
version of Box1 with the parameters `vals` (see [`get_box1_versions`](@ref)). The arguments are the ones of the box
functions, e.g. [`Box4`](@ref).

The directory is in the Magneticum directory ([`CASTSims.get_magneticum_dir`](@ref)). To create a simulation of a
box with other keyword arguments than the box functions use, pass it to `GadgetSimulation`.

# Examples
```jldoctest
julia> relpath(CASTSims.box_dir(:Box4, :uhr, :dm), CASTSims.get_magneticum_dir())
"Box4/uhr_dm"

julia> GadgetSimulation(CASTSims.box_dir(:Box4, :uhr, :dm); name="Box4 (uhr,dm)", auxdir=mktempdir())
Simulation: Box4 (uhr,dm)
```
"""
box_dir(box::Symbol, args...) = joinpath(get_magneticum_dir(), box_params(box, args...).reldir)
