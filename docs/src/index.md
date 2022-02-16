```@meta
CurrentModule = CASTSims
```

# CASTSims

[CASTSims.jl](https://gitlab.com/juliacosmosims/CASTSims.jl) provides the configuration and paths for a number of
simulations used by the CAST group, in particular from the Magneticum Pathfinder simulation suite.
Configuration settings for zoom simulations are also provided.


## Quick Start

To set up any of the Magneticum boxes, simply call one of the `Box` functions:

```julia
box = Box4()                # by default uhr and baryonic
box_dm = Box4(:uhr, :dm)    # load the corresponding DM-only box
```

To load your own simulations, simply pass the directory and optionally a name for the simulation:

```julia
box = CosmoBox("/dir/to/simulation")
box = CosmoBox("My Great Box", "/dir/to/simulation")

zoom_box = ZoomBox("My Great Zoom Box", "/dir/to/zoom/simulation")  # zoom simulations have shifted Peano-Hilbert keys
```

## API

```@docs
CosmoBox
ZoomBox
Box0
Box1
get_box1_versions
Box2
Box2b
Box3
Box4
get_box
```
