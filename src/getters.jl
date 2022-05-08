const _snapshot_manager = GadgetReader.DefaultSnapshotManager.snapshot_manager
function _mergertree_manager()
    GadgetReader.DefaultMergerTreeManager.mergertree_manager(copy(P.tree_props), copy(P.tree_units))
end

"""
    get_config(box::GadgetBoxParams) -> GadgetReaderConfig

Return a configuration object from the parameters.
"""
@memoize function get_config(box::CosmoBoxParams)
    GadgetReaderConfig(
        box.name,
        true,
        false,
        copy(P.particle_types) |> Bijection,
        copy(P.particle_props) |> Bijection,
        copy(P.particle_units),
        copy(P.halo_props) |> Bijection,
        copy(P.subhalo_props) |> Bijection,
        copy(P.subfind_units),
        copy(P.propexp),
        _snapshot_manager,
        _mergertree_manager(),
    )
end

@memoize function get_config(box::ZoomBoxParams)
    GadgetReaderConfig(
        box.name,
        true,
        true,
        copy(P.particle_zoom_types) |> Bijection,
        copy(P.particle_props) |> Bijection,
        copy(P.particle_units),
        copy(P.halo_props) |> Bijection,
        copy(P.subhalo_props) |> Bijection,
        copy(P.subfind_units),
        copy(P.propexp),
        _snapshot_manager,
        _mergertree_manager(),
    )
end

"""
    get_box(box::GadgetBoxParams) -> GadgetSimulation

Returns the simulation box from the parameters.

This is not exported.
"""
@memoize function get_box(box::GadgetBoxParams)
    return GadgetSimulation(get_config(box), box.dir)
end

"""
    CosmoBox([name="Generic Cosmo Box",] dir) -> GadgetSimulation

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
  defined Dicts or Bijections can be modified after loading the box.
"""
@memoize CosmoBox(name, dir) = get_box(CosmoBoxParams(name, dir))
CosmoBox(dir) = CosmoBox("Generic Cosmo Box", dir)

"""
    ZoomBox([name="Generic Zoom Box",] dir) -> GadgetSimulation

Returns a periodic cosmological zoom simulation with the given `name` at the directory `dir`.

The properties are the same as for [`CosmoBox`](@ref), except that `iszoom=true`. This is necessary for proper
usage with the Peano-Hilbert keys, which are shifted relative to the box corners by half the box length in all
three directions.
"""
@memoize ZoomBox(name, dir) = get_box(ZoomBoxParams(name, dir))
ZoomBox(dir) = ZoomBox("Generic Zoom Box", dir)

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
"""
@memoize Box3(res=:hr, type=:bao) = get_box(box3_params(res, type))

"""
    Box4(res=:uhr, type=:bao)

Returns Box4.
"""
@memoize Box4(res=:uhr, type=:bao) = get_box(box4_params(res, type))
