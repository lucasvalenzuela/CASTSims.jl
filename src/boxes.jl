const magneticum_dirs = ["/HydroSims/Magneticum/", "/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/"]
const cache_dirs = ["/e/ocean3/Other-Simulations/Magneticum/"]

"""
    get_magneticum_dir()

Returns the Magneticum directory used.

Uses `ENV["MAGNETICUM_DIR]` if set, otherwise "/HydroSims/Magneticum/" if available, and otherwise
"/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/".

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
    get_cache_dir()

Returns the Magneticum cache directory used.

Uses `ENV["MAGNETICUM_CACHE_DIR]` if set, otherwise "/e/ocean3/Other-Simulations/Magneticum/"
if available, and otherwise the regular Magneticum directory.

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

isusm() = isdir(magneticum_dirs[1])


abstract type GadgetBoxParams end

struct CosmoBoxParams <: GadgetBoxParams
    name::String
    dir::String
    cachedir::Union{Nothing,String}
end

CosmoBoxParams(name, dir) = CosmoBoxParams(name, dir, nothing)

struct ZoomBoxParams <: GadgetBoxParams
    name::String
    dir::String
    cachedir::Union{Nothing,String}
end

ZoomBoxParams(name, dir) = ZoomBoxParams(name, dir, nothing)

struct IsolatedBoxParams <: GadgetBoxParams
    name::String
    dir::String
    cachedir::Union{Nothing,String}
end

IsolatedBoxParams(name, dir) = IsolatedBoxParams(name, dir, nothing)


function _get_paths(reldir)
    joinpath(get_magneticum_dir(), reldir), joinpath(get_cache_dir(), reldir)
end

function box0_params(res, type)
    if res === :mr
        if type === :bao
            return CosmoBoxParams("Box0 (mr)", _get_paths("Box0/mr_bao")...)
        elseif type === :dm
            return CosmoBoxParams("Box0 (mr,dm)", _get_paths("Box0/mr_dm")...)
        end
    end

    @warn "This box is not available!"
    return nothing
end

function box1_params(res, type)
    if res === :mr
        if type === :bao
            return CosmoBoxParams("Box1 (mr)", _get_paths("Box1a/mr_bao")...)
        elseif type === :dm
            return CosmoBoxParams("Box1 (mr,dm)", _get_paths("Box1a/mr_dm")...)
        end
    end

    @warn "This box is not available!"
    return nothing
end

function box1_params(vals::NamedTuple)
    path = joinpath(get_magneticum_dir(), "Box1a")
    vals_strs = [Printf.format(Printf.Format("%.$(n)f"), val) for (n, val) in zip((3, 4, 3, 3), vals)]
    vals_str = join(vals_strs, "_")
    name = "mr_$(vals_str)$(isempty(vals.postfix) ? "" : "_$(vals.postfix)")"

    dir = joinpath(path, name)
    isdir(dir) || @warn "This box is not available!"

    return CosmoBoxParams("Box1 (mr,paramtest)", dir, joinpath(get_cache_dir(), "Box1a", name))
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
    postfix = length(vals) == 5 ? "" : vals[6]
    return (Ωm=v[1], Ωb=v[2], σ8=v[3], h=v[4], postfix)
end

function box2_params(res, type)
    if res === :hr
        if type === :bao
            return CosmoBoxParams("Box2 (hr)", _get_paths("Box2/hr_bao")...)
        elseif type === :dm
            return CosmoBoxParams("Box2 (hr,dm)", _get_paths("Box2/hr_dm")...)
        end
    end

    @warn "This box is not available!"
    return nothing
end

function box2b_params(res, type)
    if res === :hr
        if type === :bao
            return CosmoBoxParams("Box2b (hr)", _get_paths("Box2b/hr_bao")...)
        elseif type === :dm
            return CosmoBoxParams("Box2b (hr,dm)", _get_paths("Box2b/hr_dm")...)
        end
    end

    @warn "This box is not available!"
    return nothing
end

function box3_params(res, type)
    if res === :hr
        if type === :bao
            return CosmoBoxParams("Box3 (hr)", _get_paths("Box3/hr_bao")...)
        elseif type === :lisa
            return CosmoBoxParams("Box3 (hr,lisa)", _get_paths("Box3/hr_lisa")...)
        elseif type === :dm
            return CosmoBoxParams("Box3 (hr,dm)", _get_paths("Box3/hr_dm")...)
        end
    elseif res === :uhr
        if type === :bao || type === :lisa
            return CosmoBoxParams("Box3 (uhr,lisa)", _get_paths("Box3/uhr_lisa")...)
        elseif type === :dm
        end
    end

    @warn "This box is not available!"
    return nothing
end


function box4_params(res, type)
    if res === :uhr
        if type === :bao
            return CosmoBoxParams("Box4 (uhr)", _get_paths(isusm() ? "Box4/uhr_test" : "Box4/uhr_bao")...)
        elseif type === :dm
            return CosmoBoxParams("Box4 (uhr,dm)", _get_paths("Box4/uhr_dm")...)
        end
    elseif res === :hr && isusm()
        if type === :bao
            return CosmoBoxParams("Box4 (hr)", _get_paths("Box4/hr_kobayashi")...)
        end
    end

    @warn "This box is not available!"
    return nothing
end
