```@meta
CurrentModule = CASTSims
```

# CASTSims

[CASTSims.jl](https://gitlab.com/juliacosmosims/CASTSims.jl) provides the configuration and paths for a number of
simulations used by the CAST group, in particular from the Magneticum Pathfinder simulation suite.
Configuration settings for zoom simulations are also provided.


## Installation

This package is only available through the local registry
[CosmoSimsRegistry](https://gitlab.com/juliacosmosims/CosmoSimsRegistry), for which access first needs to be
granted. It is recommended that an ssh key pair is created with the following command (which can be saved
as `id_rsa_github`, for example):
```
ssh-keygen -t rsa -b 4096 -m PEM
```

For the package manager to pick up on the ssh key, either `ssh-agent` has to be used, or the following two
environment variables should be set (e.g., by setting them in the `.bashrc` file with `export` in front of each
line):
```
SSH_KEY_PATH=~/.ssh/id_rsa_gitlab
SSH_PUB_KEY_PATH=~/.ssh/id_rsa_gitlab.pub
```

The package registry can be loaded from the Julia REPL with the Julia package manager:
```julia
using Pkg
pkg"registry add https://github.com/lucasvalenzuela/CosmoSimsRegistry"
```
This only needs to be done once per Julia installation.

The latest version of the package is available for Julia 1.7 and newer versions and can be installed with:
```julia
using Pkg
Pkg.add("CASTSims")
```


## Quick Start

Load this package and [`GadgetReader.jl`](https://gitlab.com/juliacosmosims/GadgetReader.jl) (which also has to
be installed):

```julia
using CASTSims, GadgetReader
```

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

To add or change the default configuration of the simulations, refer to the
[config documentation](https://juliacosmosims.gitlab.io/CosmoReaderBase.jl/dev/configutils/).
For example, to modify the properties of the particles, halos, and subhalos, do the following:
```julia
sim = CosmoBox("/dir/to/simulation")
pconfig = sim.config.particle_config
add_property!(pconfig, "NEWPROP", (h -> 1e10 / h.h0, u"Msun"), :newprop, :NEWPROP, :np)
add_identifier!(pconfig, "MASS", :my_mass)
delete!(pconfig, "TEMP")

# halo and subhalo configuration objects
hconfig = sim.config.halo_config
sconfig = sim.config.subhalo_config
```

For information on how to access the contents of the simulations, refer to the documentations of
[`CosmoReaderBase.jl`](https://gitlab.com/juliacosmosims/CosmoReaderBase.jl) and
[`GadgetReader.jl`](https://gitlab.com/juliacosmosims/GadgetReader.jl).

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
get_config
```
