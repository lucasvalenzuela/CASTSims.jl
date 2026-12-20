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
directory, and otherwise the first of "/project/hydrosims/Magneticum/", "/HydroSims/Magneticum/", and
"/dss/dssfs02/pr62go/pr62go-dss-0001/Magneticum/" that exists.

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
`ENV["MAGNETICUM_CACHE_DIR"]` if it is set, which has to be an existing directory, otherwise the first of
"/project/ocean3/Other-Simulations/Magneticum/" and "/e/ocean3/Other-Simulations/Magneticum/" that exists, and
otherwise `nothing`, in which case the boxes have no directory for auxiliary files.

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
