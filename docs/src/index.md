```@meta
CurrentModule = CASTSims
```

# CASTSims

[CASTSims.jl](https://github.com/lucasvalenzuela/CASTSims.jl) returns the simulations of the CAST group, the boxes
of the [Magneticum Pathfinder](http://www.magneticum.org/) simulations, as simulations of
[GadgetReader.jl](https://lucasvalenzuela.github.io/GadgetReader.jl/stable/). It knows where the boxes and their
auxiliary files are stored on the servers of the group, and which resolutions and runs each box has. The boxes are
described in [Dolag et al. (2025), Encyclopedia Magneticum](https://scixplorer.org/abs/2025arXiv250401061D/abstract).


## Installation

This package is available through the public registry
[CosmoAnalysisRegistry](https://github.com/lucasvalenzuela/CosmoAnalysisRegistry). Add the registry once per Julia
installation, together with the General registry, which provides the dependencies:
```julia
using Pkg
Pkg.Registry.add("General")
Pkg.Registry.add(url="https://github.com/lucasvalenzuela/CosmoAnalysisRegistry")
```

The package requires Julia 1.12 or newer and can then be installed with:
```julia
Pkg.add("CASTSims")
```


## Usage

Each Magneticum box has a function that takes the resolution and the type of run, `:bao` with baryons or `:dm`
for dark matter only:
```jldoctest
julia> using CASTSims

julia> Box4()
Simulation: Box4 (uhr)

julia> Box4(:uhr, :dm)
Simulation: Box4 (uhr,dm)
```
The returned `GadgetSimulation` is read with the functions of GadgetReader, see its
[guide](https://lucasvalenzuela.github.io/GadgetReader.jl/stable/guide/). Each box is created once and returned
again by later calls, until [`CASTSims.clear_boxes!`](@ref) is called. [`CASTSims.box_runs`](@ref) returns the
combinations of resolution and type that a box has, and other combinations throw an error.

The boxes are looked for in the Magneticum directory of the server, and their auxiliary files, such as the Poor Man's
Trees, in the auxiliary directory. Set the environment variables `MAGNETICUM_DIR` and `MAGNETICUM_AUX_DIR` to use
other directories, e.g., in `~/.julia/config/startup.jl`:
```julia
ENV["MAGNETICUM_DIR"] = "/path/to/Magneticum"
ENV["MAGNETICUM_AUX_DIR"] = "/path/to/auxiliary/files"
```
See [`CASTSims.get_magneticum_dir`](@ref) and [`CASTSims.get_aux_dir`](@ref) for the directories that are looked
for otherwise. Call [`CASTSims.clear_boxes!`](@ref) after changing the variables in a session, so that
boxes that were already created are created again with the new directories.

To create the simulation of a box with other keyword arguments, e.g., another directory for its auxiliary files,
pass the directory of the box, [`CASTSims.box_dir`](@ref), to `GadgetSimulation`:
```julia
using GadgetReader

sim = GadgetSimulation(CASTSims.box_dir(Box4, :uhr, :dm); name="Box4 (uhr,dm)", auxdir="path/to/auxiliary/files")
```

Other simulations are created with `GadgetSimulation` itself, whose keyword argument `kind` sets the defaults for
cosmological boxes, zoom-in simulations, and isolated galaxies:
```julia
sim = GadgetSimulation("path/to/zoom"; name="Zoom", kind=:zoom)
```


## Updating from CASTSims 0.1

- The configs of the particles, halos, and subhalos are the default configs of GadgetReader 0.6, whose identifiers
  and units differ in some blocks from those of CASTSims 0.1; see
  [Updating from GadgetReader 0.5](https://lucasvalenzuela.github.io/GadgetReader.jl/stable/guide/#Updating-from-GadgetReader-0.5).
  The module `CASTSims.Properties` and `get_config` are removed.
- `CosmoBox`, `ZoomBox`, and `IsolatedBox` are removed; use `GadgetSimulation`:

  | CASTSims 0.1 | CASTSims 0.2 |
  |:--|:--|
  | `CosmoBox(name, dir; cachedir)` | `GadgetSimulation(dir; name, auxdir=cachedir)` |
  | `ZoomBox(name, dir; centered_around_zero=false)` | `GadgetSimulation(dir; name, kind=:zoom, centered=false)` |
  | `IsolatedBox(name, dir)` | `GadgetSimulation(dir; name, kind=:isolated)` |

- An unavailable resolution or type of a box throws an `ArgumentError` instead of returning `nothing`.
- The cache directory is called the auxiliary directory, as the keyword argument `auxdir` of GadgetReader: the
  environment variable `MAGNETICUM_CACHE_DIR` is `MAGNETICUM_AUX_DIR`, and `get_cache_dir` is
  [`CASTSims.get_aux_dir`](@ref).
- [`CASTSims.get_aux_dir`](@ref) returns `nothing` if no auxiliary directory exists, instead of the Magneticum
  directory, and the boxes then have no `auxdir`.
- The boxes are looked for under `/project` at the USM first, see [`CASTSims.get_magneticum_dir`](@ref).


## Reference

### Boxes

```@docs
Box0
Box1
Box2
Box2b
Box3
Box4
get_box1_versions
CASTSims.box_runs
CASTSims.clear_boxes!
```

### Directories

```@docs
CASTSims.get_magneticum_dir
CASTSims.get_aux_dir
CASTSims.box_dir
```
