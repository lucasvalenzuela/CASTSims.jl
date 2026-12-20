module Properties

using CosmoReaderBase.ConfigManager
using Unitful, UnitfulAstro


particle_types = ParticleTypeConfig{Int}()
c = particle_types
add_particle_type!(c, 0, :gas, 1)
add_particle_type!(c, 1, :dm, 2)
add_particle_type!(c, 4, :stars, 5)
add_particle_type!(c, 5, :bh, 6)

particle_zoom_types = ParticleTypeConfig{Int}()
c = particle_zoom_types
add_particle_type!(c, 0, :gas, 1)
add_particle_type!(c, 1, :dm, 2)
add_particle_type!(c, 2, :bound1, 3)
add_particle_type!(c, 3, :bound2, 4)
add_particle_type!(c, 4, :stars, 5)
add_particle_type!(c, 5, :bh, 6)

particle_isolated_types = ParticleTypeConfig{Int}()
c = particle_isolated_types
add_particle_type!(c, 0, :gas, 1)
add_particle_type!(c, 1, :dm, 2)
add_particle_type!(c, 2, :bulge, 3)
add_particle_type!(c, 3, :disk, 4)
add_particle_type!(c, 4, :stars, 5)
add_particle_type!(c, 5, :bh, 6)

function convert_numdensity(h)
    xH = 0.76

    # conversion n_pat -> n_electrons
    n2ne = (xH + 0.5(1 - xH)) / (2xH + 0.75(1 - xH))

    # mean molecular weight in hydrogen mass
    μ = 4 / (5xH + 3)

    factor = n2ne / (μ * ustrip(u"Msun", u"mp"))

    return 1e10 * h.h0^2 * factor * ustrip(u"cm^-3", 1u"kpc^-3")
end

# NOTE: conversions to comoving!
mass = (h -> 1e10 / h.h0, u"Msun")
pos = (h -> 1 / h.h0, u"kpc")
vel = (h -> sqrt(h.z + 1), u"km/s")
spin = (nothing, u"kpc*km/s") # check units
energy = (nothing, nothing) # check units
density = (h -> 1e10 * h.h0^2, u"Msun/kpc^3")
# numdensity = (h -> h.h0^3, u"kpc^-3") # TODO: check for what convert_numdensity above is needed
numdensity = (nothing, nothing) # TODO: what should be the default here?
sfr = (nothing, u"Msun/yr")
temp = (nothing, u"K")
mag = (nothing, nothing) # check units
bh_accretionrate = (h -> 10.22712165045695, u"Msun/yr") # 1e10*u"km*yr/(kpc*s)" |> NoUnits # TODO: check if 364.25 or 365.25 days per year for conversion
none = (nothing, nothing)

# TODO: check if this is correct
simtime = (h -> 0.9777922216807892 / h.h0, u"Gyr") # ustrip(u"Gyr", 1u"kpc"/1u"km/s"); should theoretically also be divided by sqrt(h.s + 1), but z=0 for isolated simulations

particle_config = PropertyConfig{String}()
c = particle_config
add_property!(c, "_SIMULATION_HEADER", simtime, :simulation_time) # needed for the time of isolated simulations, given in the header
add_property!(c, "POS", pos, 1, :pos, :Coordinates, :POS)
add_property!(c, "VEL", vel, 1, :vel, :Velocities, :VEL)
add_property!(c, "ID", none, :id, :ParticleIDs, :ID)
add_property!(c, "MASS", mass, :mass, :Masses, :MASS)
add_property!(c, "U", energy, :u, :InternalEnergy, :U)
add_property!(c, "RHO", density, -3, :rho, :Density, :RHO)
add_property!(c, "NE", numdensity, -3, :ne, :ElectronAbundance, :NE)
add_property!(c, "NH", numdensity, -3, :nh, :NeutralHydrogenAbundance, :NH)
add_property!(c, "HSML", pos, 1, :hsml, :StellarHsml, :HSML)
add_property!(c, "SFR", sfr, :sfr, :StarFormationRate, :SFR)
add_property!(
    c,
    "AGE",
    none,
    :a_form,
    :GFM_StellarFormationTime,
    :StellarFormationTime,
    :BH_FormationTime,
    :FormationTime,
    :AGE,
) # note that this is changed for isolated simulations, see get_config(box::IsolatedBoxParams) in getters.jl
add_property!(c, "HSMS", pos, 1, :hsms, :ChemicalSpreading, :HSMS)
add_property!(c, "ACRS", (nothing, nothing), :acrs, :ACRS) # unclear units
add_property!(c, "BHMA", mass, :bhma, :BH_Mass, :BHMA)
add_property!(c, "BHMD", bh_accretionrate, :bhmd, :BH_Mdot, :BHMD)
add_property!(c, "BHPC", none, :bhpc, :BH_Progs, :BHPC)
add_property!(c, "ACRB", pos, 1, :acrb, :BH_SphereOFInfluence, :ACRB) # test if actually comoving distance
add_property!(c, "POT", (nothing, nothing), :pot, :Potential, :POT) # potential?
add_property!(c, "PHID", (nothing, nothing), :phid, :Potentialdot, :PHID) # dPotential/dt?
add_property!(c, "ABVC", (nothing, nothing), :abvc, :ArtificialBulkViscosityConstant, :ABVC) # viscosity constant?
add_property!(c, "VRMS", vel, 1, :vrms, :RMS_Velocity, :VRMS)
add_property!(c, "VBLK", vel, 1, :vblk, :MeanBulkVelocity, :VBLK)
add_property!(c, "TNGB", none, :tngb, :TrueNumberOfNeighbors, :TNGB)
add_property!(c, "iM", mass, :im, :GFM_InitialMass, :InitialMass, :iM)
add_property!(
    c,
    "Zs",
    mass,
    (:He, :C, :Ca, :O, :N, :Ne, :Mg, :S, :Si, :Fe, :Ej),
    :zs,
    :GFM_Metals,
    :Metals,
    :Zs,
)
add_property!(c, "CLDX", none, :cldx, :ColdFraction, :CLDX)
add_property!(c, "HOTT", temp, :hott, :HotTemperature, :HOTT)
add_property!(c, "TEMP", temp, :temp, :Temperature, :TEMP)
add_property!(c, "DETI", (nothing, nothing), :deti, :DETI) # unclear units

halo_config = PropertyConfig{String}()
c = halo_config
add_property!(c, "GLEN", none, :glen, :GroupLen, :GroupLength, :GLEN)
add_property!(c, "GOFF", none, :goff, :GroupOffset, :GOFF)
add_property!(c, "MTOT", mass, :mtot, :GroupMass, :MTOT)
add_property!(c, "GPOS", pos, 1, :pos, :GroupPos, :GroupPosition, :Position, :GPOS)
add_property!(c, "MTOP", mass, :mtop, :Group_M_TopHat200, :M_TopHat200, :MTOP)
add_property!(c, "RTOP", pos, 1, :rtop, :Group_R_TopHat200, :R_TopHat200, :RTOP)
add_property!(c, "MVIR", mass, :mvir, :Group_M_Virial, :M_Virial, :MVIR)
add_property!(c, "RVIR", pos, 1, :rvir, :Group_R_Virial, :R_Virial, :RVIR)
add_property!(c, "MMEA", mass, :mmea, :Group_M_Mean, :M_Mean, :MMEA)
add_property!(c, "RMEA", pos, 1, :rmea, :Group_R_Mean, :R_Mean, :RMEA)
add_property!(c, "M200", mass, :m200, :Group_M_Mean200, :M_Mean200, :M200)
add_property!(c, "R200", pos, 1, :r200, :Group_R_Mean200, :R_Mean200, :R200)
add_property!(c, "MCRI", mass, :mcri, :Group_M_Crit200, :M_Crit200, :MCRI, :m200cri)
add_property!(c, "RCRI", pos, 1, :rcri, :Group_R_Crit200, :R_Crit200, :RCRI, :r200cri)
add_property!(c, "M500", mass, :m500, :Group_M_Mean500, :M_Mean500, :M500)
add_property!(c, "R500", pos, 1, :r500, :Group_R_Mean500, :R_Mean500, :R500)
add_property!(c, "M5CC", mass, :m5cc, :Group_M_Crit500, :M_Crit500, :M5CC, :m500cri)
add_property!(c, "R5CC", pos, 1, :r5cc, :Group_R_Crit500, :R_Crit500, :R5CC, :r500cri)
add_property!(c, "M25K", mass, :m25k, :Group_M_Crit2500, :M_Crit2500, :M25K, :m2500cri)
add_property!(c, "R25K", pos, 1, :r25k, :Group_R_Crit2500, :R_Crit2500, :R25K, :r2500cri)
add_property!(c, "MGAS", mass, (:rvir, :rmea, :r500, :rcri, :r5cc, :r25k), :mgas, :Group_M_Gas, :M_Gas, :MGAS)
add_property!(
    c,
    "MSTR",
    mass,
    (:rvir, :rmea, :r500, :rcri, :r5cc, :r25k),
    :mstr,
    :Group_M_Stars,
    :M_Stars,
    :MSTR,
    :mstar,
)
add_property!(
    c,
    "TGAS",
    (nothing, u"keV"),
    (:rvir, :rmea, :r500, :rcri, :r5cc, :r25k),
    :tgas,
    :Group_T_Gas,
    :T_Gas,
    :TGAS,
)
add_property!(
    c,
    "LGAS",
    (h -> 1e37, u"J/s"),
    (:rvir, :rmea, :r500, :rcri, :r5cc, :r25k),
    :lgas,
    :Group_L_Gas,
    :L_Gas,
    :LGAS,
) # 1e44 erg/s
add_property!(c, "YGAS", none, (:rvir, :rmea, :r500, :rcri, :r5cc, :r25k), :ygas, :Group_Y_Gas, :Y_Gas, :YGAS)
add_property!(c, "NCON", none, :ncon, :Group_N_Contaminating, :N_Contaminating, :NCON)
add_property!(c, "MCON", mass, :mcon, :Group_M_Contaminating, :M_Contaminating, :MCON)
add_property!(c, "NSUB", none, :nsub, :GroupNsubs, :Nsubs, :NSUB)
add_property!(c, "FSUB", none, :fsub, :GroupFirstSub, :FirstSub, :FSUB)

subhalo_config = PropertyConfig{String}()
c = subhalo_config
add_property!(c, "SLEN", none, :slen, :SubhaloLen, :SubhaloLength, :SLEN)
add_property!(c, "SOFF", none, :soff, :SubhaloOffset, :SOFF)
add_property!(c, "SSUB", none, :ssub, :SubhaloParent, :SSUB)
add_property!(c, "MSUB", mass, :msub, :SubhaloMass, :Mass, :MSUB)
add_property!(c, "SPOS", pos, 1, :pos, :SubhaloPos, :SubhaloPosition, :Position, :SPOS)
add_property!(c, "SVEL", (h -> 1 + h.z, u"km/s"), 1, :vel, :SubhaloVel, :SubhaloVelocity, :Velocity, :SVEL) # saved in physical units
add_property!(c, "SCM", pos, 1, :scm, :SubhaloCM, :SubhaloCenterOfMass, :CenterOfMass, :SCM)
add_property!(c, "SPIN", spin, :spin, :SubhaloSpin, :SPIN) # TODO: test if actually spin and how it scales with comoving vs. physical
add_property!(
    c,
    "DSUB",
    vel,
    1,
    :dsub,
    :SubhaloVelDisp,
    :SubhaloVelocityDispersion,
    :VelDisp,
    :VelocityDispersion,
    :DSUB,
) # TODO: find out if dsub is km/s and not with weird sqrt factor
add_property!(c, "VMAX", vel, 1, :vmax, :SubhaloVmax, :Vmax, :VMAX)
add_property!(c, "RMAX", pos, 1, :rmax, :SubhaloVmaxRad, :VmaxRad, :RMAX)
add_property!(c, "RHMS", pos, 1, :rhms, :SubhaloHalfmassRad, :HalfmassRad, :RHMS)
add_property!(c, "SHMR", pos, 1, :shmr, :SubhaloHalfmassRadStars, :HalfmassRadStars, :SHMR)
add_property!(
    c,
    "REFF",
    (h -> (1 + h.z) / h.h0, u"kpc"),
    1,
    :reff,
    :SubhaloEffectiveRadius,
    :SubhaloEffRad,
    :EffectiveRadius,
    :EffRad,
    :REFF,
) # saved in physical units
add_property!(c, "MBID", none, :mbid, :SubhaloIDMostbound, :IDMostbound, :MBID)
add_property!(c, "GRNR", none, :grnr, :SubhaloGrNr, :GrNr, :SubhaloGroupNumber, :GroupNumber, :GRNR)
add_property!(
    c,
    "SMST",
    mass,
    (:gas, :dm, :bound1, :bound2, :stars, :bh),
    :smst,
    :SubhaloMassType,
    :MassType,
    :SMST,
)
add_property!(
    c,
    "SLUM",
    mag,
    (:u, :V, :g, :r, :i, :z, :Y, :J, :H, :K, :L, :M),
    :slum,
    :SubhaloStellarPhotometrics,
    :StellarPhotometrics,
    :SubhaloStellarPhotometricsRest,
    :StellarPhotometricsRest,
    :SLUM,
)
add_property!(
    c,
    "SLAT",
    mag,
    (:u, :V, :g, :r, :i, :z, :Y, :J, :H, :K, :L, :M),
    :slat,
    :SubhaloStellarPhotometricsObs,
    :StellarPhotometricsObs,
    :SLAT,
)
add_property!(
    c,
    "SLOB",
    mag,
    (:u, :V, :g, :r, :i, :z, :Y, :J, :H, :K, :L, :M),
    :slob,
    :SubhaloStellarPhotometricsDust,
    :StellarPhotometricsDust,
    :SubhaloStellarPhotometricsDustRest,
    :StellarPhotometricsDustRest,
    :SLOB,
)
add_property!(c, "DUST", (nothing, nothing), :dust, :SubhaloDust, :Dust, :DUST) # unclear units
add_property!(c, "SAGE", none, :sage, :SubhaloStarAge, :StarAge, :SubhaloStellarAge, :StellarAge, :SAGE)
add_property!(
    c,
    "SZ",
    none,
    :sz,
    :SubhaloStarMetallicity,
    :StarMetallicity,
    :SubhaloStellarMetallicity,
    :StellarMetallicity,
    :SZ,
) # unclear if actually stellar metallicity or gas metallicity
add_property!(c, "SSFR", sfr, :sfr, :SubhaloSFR, :SSFR, :SFR)
add_property!(
    c,
    "SANG",
    (nothing, u"kpc*km/s"),
    :sang,
    :SubhaloSpecificAngularMomentum,
    :SpecificAngularMomentum,
    :SANG,
)

# big groups: M > 10^14 M⊙
bighalo_config = PropertyConfig{String}()
c = bighalo_config
add_property!(c, "BGPO", pos, 1, :bgpo, :BigGroupPos, :BigGroupPosition, :Position, :BGPO, :bgpos)
add_property!(c, "BGMA", mass, :bgma, :BigGroupMass, :Mass, :BGMA, :bgmass)
add_property!(c, "BGRA", pos, 1, :bgra, :BigGroupRad, :Rad, :Radius, :BGRA, :bgrad)


tree_config = PropertyConfig{Symbol}()
c = tree_config
add_property!(
    c,
    :m_mean200,
    mass,
    :m200,
    :mmea,
    :Group_M_Mean200,
    :M_Mean200,
    :Group_M_Mean,
    :M_Mean,
    :M200,
    :MMEA,
    :m_mean200,
)
add_property!(c, :m_crit200, mass, :mcri, :Group_M_Crit200, :M_Crit200, :MCRI, :m200cri, :m_crit200)
add_property!(
    c,
    :m_tophat,
    mass,
    :mtop,
    :mvir,
    :Group_M_TopHat200,
    :M_TopHat200,
    :Group_M_Virial,
    :M_Virial,
    :MTOP,
    :MVIR,
    :m_tophat,
)
add_property!(
    c,
    :veldisp,
    vel,
    1,
    :dsub,
    :SubhaloVelDisp,
    :SubhaloVelocityDispersion,
    :VelDisp,
    :VelocityDispersion,
    :DSUB,
    :veldisp,
) # TODO: find out if dsub is km/s and not with weird sqrt factor
add_property!(c, :most_bound_id, none, :mbid, :SubhaloIDMostbound, :IDMostbound, :MBID, :most_bound_id)
add_property!(c, :subhalf_mass, pos, 1, :rhms, :SubhaloHalfmassRad, :HalfmassRad, :RHMS, :subhalf_mass)
add_property!(c, :submasstab, mass, :smst, :SubhaloMassType, :MassType, :SMST, :submasstab)
add_property!(c, :spin, spin, :spin, :SubhaloSpin, :SPIN) # test if actually spin
add_property!(c, :snapnum, none, :snapnum, :SnapNum)
add_property!(c, :filenr, none, :filenr, :FileNr)
add_property!(c, :subhalo_index, none, :subhalo_index, :SubfindIndex) # ID within single file (not global ID)
add_property!(c, :first_progenitor, none, :first_progenitor, :FirstProgenitorID)
add_property!(c, :next_progenitor, none, :next_progenitor, :NextProgenitorID)
add_property!(c, :descendant, none, :descendant, :DescendantID)
add_property!(c, :first_halo_in_fof_group, none, :first_halo_in_fof_group, :FirstSubhaloInFOFGroupID)
add_property!(c, :next_halo_in_fof_group, none, :next_halo_in_fof_group, :NextSubhaloInFOFGroupID)
add_property!(c, :len, none, :len, :Length)

end # module
