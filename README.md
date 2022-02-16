# CASTSims

[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://juliacosmosims.gitlab.io/CASTSims.jl/dev)
[![Build Status](https://gitlab.com/juliacosmosims/CASTSims.jl/badges/main/pipeline.svg)](https://gitlab.com/juliacosmosims/CASTSims.jl/pipelines)
[![Coverage](https://gitlab.com/juliacosmosims/CASTSims.jl/badges/main/coverage.svg)](https://gitlab.com/juliacosmosims/CASTSims.jl/commits/main)
[![Coverage](https://codecov.io/gh/juliacosmosims/CASTSims.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/juliacosmosims/CASTSims.jl)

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
