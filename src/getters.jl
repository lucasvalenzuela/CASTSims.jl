function _mergertree_manager()
    GadgetReader.DefaultMergerTreeManager.LHaloOrPoorMansTreeManager(copy(P.tree_config), 3)
end

"""
    get_config(box::GadgetBoxParams; kwargs...) -> GadgetReaderConfig

Return a configuration object from the parameters.

# Keyword Arguments
- `snapdirprefix="snapdir_"`: prefix for snapshot directories
- `snapprefix="snap_"`: prefix for snapshot files
- `subdirprefix="groups_"`: prefix for SubFind directories
- `subprefix="sub_"`: prefix for SubFind files

# Keyword Arguments for `ZoomBoxParams`
- `centered_around_zero=true`: whether the coordinates are centered around the origin `[0, 0, 0]`. If `false`,
  it is assumed that the origin is the lower leftmost corner of the box (as for non-zoom simulations)
"""
@memoize function get_config(box::CosmoBoxParams; format=GadgetFormat2(), kwargs...)
    config = GadgetReaderConfig(
        box.name,
        true,
        false,
        true,
        format,
        copy(P.particle_types),
        copy(P.particle_config),
        copy(P.halo_config),
        copy(P.subhalo_config),
        GadgetReader.DefaultSnapshotManager.get_snapshot_manager(; kwargs...),
        _mergertree_manager(),
        GadgetReader.GadgetCache(box.cachedir),
    )
    add_metals!(config.particle_config, box.dir)
    return config
end

@memoize function get_config(box::ZoomBoxParams; centered_around_zero=true, format=GadgetFormat2(), kwargs...)
    config = GadgetReaderConfig(
        box.name,
        true,
        centered_around_zero,
        true,
        format,
        copy(P.particle_zoom_types),
        copy(P.particle_config),
        copy(P.halo_config),
        copy(P.subhalo_config),
        GadgetReader.DefaultSnapshotManager.get_snapshot_manager(; kwargs...),
        _mergertree_manager(),
        GadgetReader.GadgetCache(box.cachedir),
    )
    add_metals!(config.particle_config, box.dir)
    return config
end

@memoize function get_config(
    box::IsolatedBoxParams;
    centered_around_zero=true,
    format=GadgetFormat2(),
    kwargs...,
)
    config = GadgetReaderConfig(
        box.name,
        false,
        centered_around_zero,
        false,
        format,
        copy(P.particle_isolated_types),
        copy(P.particle_config),
        copy(P.halo_config),
        copy(P.subhalo_config),
        GadgetReader.DefaultSnapshotManager.get_snapshot_manager(; kwargs...),
        _mergertree_manager(),
        GadgetReader.GadgetCache(box.cachedir),
    )

    # correct age property for isolated simulations
    pconfig = config.particle_config
    delete!(pconfig, "AGE")
    CosmoReaderBase.ConfigManager.add_property!(
        pconfig,
        "AGE",
        P.simtime,
        :t_form,
        :GFM_StellarFormationTime,
        :StellarFormationTime,
        :BH_FormationTime,
        :FormationTime,
        :AGE,
    )
    add_metals!(config.particle_config, box.dir)

    return config
end

function add_metals!(pconfig, dir)
    file = joinpath(dir, "metals.dat")
    filegz = joinpath(dir, "metals.dat.gz")

    if isfile(file)
        f = open(file, "r")
    elseif isfile(filegz)
        f = GZip.open(filegz)
    else
        return pconfig
    end

    elements = readlines(f)
    close(f)

    last(elements) == "H" && pop!(elements) # remove H if last element

    set_rownames!(pconfig, "Zs", Tuple(Symbol(e) for e in elements))

    return pconfig
end

"""
    get_box(box::GadgetBoxParams; kwargs...) -> GadgetSimulation

Returns the simulation box from the parameters.

See [`get_config`](@ref) for the available keyword arguments.

This is not exported.
"""
@memoize function get_box(box::GadgetBoxParams; kwargs...)
    return GadgetSimulation(get_config(box; kwargs...), box.dir)
end

"""
    CosmoBox([name="Generic Cosmo Box",] dir; kwargs...) -> GadgetSimulation

Returns a periodic cosmological simulation with the given `name` at the directory `dir`.

The simulation object is created with the following default properties:
- `name`: passed name to this function
- `isperiodic=true`
- `iszoom=false`
- `snapshot_manager`: the default one defined by
  [`GadgetReader.jl`](https://gitlab.com/juliacosmosims/GadgetReader.jl/-/blob/main/src/snapshotmanager.jl)
  is used
- The other configuration parameters are the ones defined in
  [`properties.jl`](https://gitlab.com/juliacosmosims/CASTSims.jl/-/blob/main/src/properties.jl). Any of the
  defined Dicts or configuration objects can be modified after loading the box.

# Keyword Arguments
- `cachedir=nothing`: cache directory for the simulation, e.g. for PoorMansTrees
- `format=GadgetFormat2()`: Gadget format that the snapshots are saved in
- `snapdirprefix="snapdir_"`: prefix for snapshot directories
- `snapprefix="snap_"`: prefix for snapshot files
- `subdirprefix="groups_"`: prefix for SubFind directories
- `subprefix="sub_"`: prefix for SubFind files
"""
@memoize CosmoBox(name, dir; cachedir=nothing, kwargs...) =
    get_box(CosmoBoxParams(name, dir, cachedir); kwargs...)
CosmoBox(dir; kwargs...) = CosmoBox("Generic Cosmo Box", dir; kwargs...)

"""
    ZoomBox([name="Generic Zoom Box",] dir; kwargs...) -> GadgetSimulation

Returns a periodic cosmological zoom simulation with the given `name` at the directory `dir`.

The properties are the same as for [`CosmoBox`](@ref), except that `iszoom=true`. This is necessary for proper
usage with the Peano-Hilbert keys, which are shifted relative to the box corners by half the box length in all
three directions.

# Keyword Arguments
- `cachedir=nothing`: cache directory for the simulation, e.g. for PoorMansTrees
- `format=GadgetFormat2()`: Gadget format that the snapshots are saved in
- `snapdirprefix="snapdir_"`: prefix for snapshot directories
- `snapprefix="snap_"`: prefix for snapshot files
- `subdirprefix="groups_"`: prefix for SubFind directories
- `subprefix="sub_"`: prefix for SubFind files
- `centered_around_zero=true`: whether the coordinates are centered around the origin `[0, 0, 0]`. If `false`,
  it is assumed that the origin is the lower leftmost corner of the box (as for non-zoom simulations)
"""
@memoize ZoomBox(name, dir; cachedir=nothing, kwargs...) =
    get_box(ZoomBoxParams(name, dir, cachedir); kwargs...)
ZoomBox(dir; kwargs...) = ZoomBox("Generic Zoom Box", dir; kwargs...)

"""
    IsolatedBox([name="Generic Isolated Box",] dir; kwargs...) -> GadgetSimulation

Returns a non-periodic isolated simulation with the given `name` at the directory `dir`.

The properties are the same as for [`CosmoBox`](@ref), except that `isperiodic=false` and
`is_cosmological=false`. This is relevant for the simulation time, which is not dependent on redshift.

# Keyword Arguments
- `cachedir=nothing`: cache directory for the simulation, e.g. for PoorMansTrees
- `format=GadgetFormat2()`: Gadget format that the snapshots are saved in
- `snapdirprefix="snapdir_"`: prefix for snapshot directories
- `snapprefix="snap_"`: prefix for snapshot files
- `subdirprefix="groups_"`: prefix for SubFind directories
- `subprefix="sub_"`: prefix for SubFind files
- `centered_around_zero=true`: whether the coordinates are centered around the origin `[0, 0, 0]`. If `false`,
  it is assumed that the origin is the lower leftmost corner of the box (as for non-isolated simulations)
"""
@memoize IsolatedBox(name, dir; cachedir=nothing, kwargs...) =
    get_box(IsolatedBoxParams(name, dir, cachedir); kwargs...)
IsolatedBox(dir; kwargs...) = IsolatedBox("Generic Isolated Box", dir; kwargs...)

"""
    Box0(res=:mr, type=:bao)

Returns Box0.
"""
@memoize Box0(res=:mr, type=:bao) = get_box(box0_params(res, type))

"""
    Box1(res=:mr, type=:bao)
    Box1(vals::NamedTuple)

Returns Box1.

For the second method, `vals` needs to have the following fields: `Ωm`, `Ωb`, `σ8`, `h`, and as last field a
postfix for the filename. The available parameter values can be obtained with [`get_box1_versions`](@ref).
This loads the cosmological test boxes of Box1 (mr).
"""
@memoize Box1(res=:mr, type=:bao) = get_box(box1_params(res, type))
@memoize Box1(vals::NamedTuple) = get_box(box1_params(vals))

"""
    Box2(res=:hr, type=:bao)

Returns Box2.
"""
@memoize Box2(res=:hr, type=:bao) = get_box(box2_params(res, type))

"""
    Box2b(res=:hr, type=:bao)

Returns Box2b.
"""
@memoize Box2b(res=:hr, type=:bao) = get_box(box2b_params(res, type))

"""
    Box3(res=:hr, type=:bao)

Returns Box3.

The `type` can also be `:lisa` for `res=:uhr` (the default for `:uhr`) and `res=:hr`.
"""
@memoize Box3(res=:hr, type=:bao) = get_box(box3_params(res, type))

"""
    Box4(res=:uhr, type=:bao)

Returns Box4.
"""
@memoize Box4(res=:uhr, type=:bao) = get_box(box4_params(res, type))
