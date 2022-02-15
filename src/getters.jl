_snapshot_manager = GadgetReader.DefaultSnapshotManager.snapshot_manager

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
    )
end

"""
    get_box(box::GadgetBoxParams) -> GadgetSimulation

Return the simulation box from the parameters.
"""
@memoize function get_box(box::GadgetBoxParams)
    return GadgetSimulation(get_config(box), box.dir)
end

"""
    CosmoBox([name="Generic Cosmo Box",] dir) 

Return a periodic cosmological simulation with the given `name` at the directory `dir`.
"""
@memoize CosmoBox(name, dir) = get_box(CosmoBoxParams(name, dir))
CosmoBox(dir) = CosmoBox("Generic Cosmo Box", dir)

"""
    ZoomBox([name="Generic Zoom Box",] dir) 

Return a periodic cosmological zoom simulation with the given `name` at the directory `dir`.
"""
@memoize ZoomBox(name, dir) = get_box(ZoomBoxParams(name, dir))
ZoomBox(dir) = ZoomBox("Generic Zoom Box", dir)

"""
    Box0(res=:mr, type=:bao)

Return Box0.
"""
@memoize Box0(res=:mr, type=:bao) = get_box(box0_params(res, type))

"""
    Box1(res=:mr, type=:bao)
    Box1(vals::NamedTuple)

Return Box1.

For the second method, `vals` needs to have the following fields: `Ωm`, `Ωb`, `σ8`, `h`, and as last field a
postfix for the filename. The available parameter values can be obtained with [`get_box1_versions`](@ref).
This loads the cosmological test boxes of Box1 (mr).
"""
@memoize Box1(res=:mr, type=:bao) = get_box(box1_params(res, type))
@memoize Box1(vals::NamedTuple) = get_box(box1_params(vals))

"""
    Box2(res=:hr, type=:bao)

Return Box2.
"""
@memoize Box2(res=:hr, type=:bao) = get_box(box2_params(res, type))

"""
    Box2b(res=:hr, type=:bao)

Return Box2b.
"""
@memoize Box2b(res=:hr, type=:bao) = get_box(box2b_params(res, type))

"""
    Box3(res=:hr, type=:bao)

Return Box3.
"""
@memoize Box3(res=:hr, type=:bao) = get_box(box3_params(res, type))

"""
    Box4(res=:uhr, type=:bao)

Return Box4.
"""
@memoize Box4(res=:uhr, type=:bao) = get_box(box4_params(res, type))
