# CASTSims

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://lucasvalenzuela.github.io/CASTSims.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://lucasvalenzuela.github.io/CASTSims.jl/dev/)
[![Build Status](https://github.com/lucasvalenzuela/CASTSims.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/lucasvalenzuela/CASTSims.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/lucasvalenzuela/CASTSims.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/lucasvalenzuela/CASTSims.jl)
[![Aqua](https://raw.githubusercontent.com/JuliaTesting/Aqua.jl/master/badge.svg)](https://github.com/JuliaTesting/Aqua.jl)

## Installation

This package is available through the public registry
[CosmoAnalysisRegistry](https://github.com/lucasvalenzuela/CosmoAnalysisRegistry). Add the registry
once per Julia installation, together with the General registry, which provides the dependencies:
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
for dark matter only, and returns a `GadgetSimulation` of
[GadgetReader.jl](https://github.com/lucasvalenzuela/GadgetReader.jl):
```julia
using CASTSims, GadgetReader

box = Box4()              # Box4 (uhr) with baryons
box_dm = Box4(:uhr, :dm)  # the dark-matter-only run
```
The environment variables `MAGNETICUM_DIR` and `MAGNETICUM_AUX_DIR` set the directories of the boxes and of their
auxiliary files. See the [documentation](https://lucasvalenzuela.github.io/CASTSims.jl/stable/) for more.
