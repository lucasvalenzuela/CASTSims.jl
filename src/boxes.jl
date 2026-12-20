# The Magneticum directories at the USM and the LRZ, in the order in which they are looked for.
const usm_dirs = ["/project/hydrosims/Magneticum/", "/HydroSims/Magneticum/"]
const magneticum_dirs = [usm_dirs; "/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/"]
const cache_dirs =
    ["/project/ocean3/Other-Simulations/Magneticum/", "/e/ocean3/Other-Simulations/Magneticum/"]

"""
    CASTSims.get_magneticum_dir()

Returns the Magneticum directory used.

Uses `ENV["MAGNETICUM_DIR"]` if set, and otherwise the first of "/project/hydrosims/Magneticum/",
"/HydroSims/Magneticum/", and "/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/" that exists.

See also [`get_cache_dir`](@ref).
"""
function get_magneticum_dir()
    if haskey(ENV, "MAGNETICUM_DIR")
        return ENV["MAGNETICUM_DIR"]
    end

    for dir in magneticum_dirs
        isdir(dir) && return dir
    end

    error("No Magneticum directory found! You can set it as the environment variable MAGNETICUM_DIR.")
end

"""
    CASTSims.get_cache_dir()

Returns the Magneticum cache directory used.

Uses `ENV["MAGNETICUM_CACHE_DIR"]` if set, otherwise the first of "/project/ocean3/Other-Simulations/Magneticum/"
and "/e/ocean3/Other-Simulations/Magneticum/" that exists, and otherwise the Magneticum directory.

See also [`get_magneticum_dir`](@ref).
"""
function get_cache_dir()
    if haskey(ENV, "MAGNETICUM_CACHE_DIR")
        return ENV["MAGNETICUM_CACHE_DIR"]
    end

    for dir in cache_dirs
        isdir(dir) && return dir
    end

    return get_magneticum_dir()
end

isusm() = any(isdir, usm_dirs)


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
        # the baryonic Box4 (uhr) is in uhr_test at the USM, and only the USM has Box4 (hr)
        if isusm()
            return Dict(
                (:uhr, :bao) => p("Box4 (uhr)", "Box4/uhr_test"),
                (:uhr, :dm) => p("Box4 (uhr,dm)", "Box4/uhr_dm"),
                (:hr, :bao) => p("Box4 (hr)", "Box4/hr_kobayashi"),
            )
        end
        return Dict(
            (:uhr, :bao) => p("Box4 (uhr)", "Box4/uhr_bao"),
            (:uhr, :dm) => p("Box4 (uhr,dm)", "Box4/uhr_dm"),
        )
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
    vals_strs = [Printf.format(Printf.Format("%.$(n)f"), val) for (n, val) in zip((3, 4, 3, 3), vals)]
    vals_str = join(vals_strs, "_")
    name = "mr_$(vals_str)$(isempty(vals.postfix) ? "" : "_$(vals.postfix)")"
    return BoxParams("Box1 (mr,paramtest)", "Box1a/$name")
end

"""
    get_box1_versions()

Returns a vector of Box1 (mr) parameters, which can be passed to [`Box1`](@ref).

The parameters are NamedTuples with the fields `Ωm`, `Ωb`, `σ8`, `h`, and as last field a
postfix for the filename. The available parameter values can be obtained with [`get_box1_versions`](@ref).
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

The directory is in the Magneticum directory, see [`get_magneticum_dir`](@ref). To create a simulation of a box with
other keyword arguments than the box functions use, pass it to `GadgetSimulation`.

# Examples
```julia
julia> dir = CASTSims.box_dir(:Box4, :uhr, :dm);

julia> sim = GadgetSimulation(dir; name="Box4 (uhr,dm)", auxdir="path/to/auxiliary/files");
```
"""
box_dir(box::Symbol, args...) = joinpath(get_magneticum_dir(), box_params(box, args...).reldir)
