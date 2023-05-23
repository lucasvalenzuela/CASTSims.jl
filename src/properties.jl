module Properties

using Bijections
using Unitful, UnitfulAstro

particle_types = Bijection(Dict(:gas => 0, :dm => 1, :stars => 4, :bh => 5))
particle_zoom_types = Bijection(Dict(:gas => 0, :dm => 1, :bound1 => 2, :bound2 => 3, :stars => 4, :bh => 5))
# particle_galaxy_types = Bijection(Dict(:gas => 0, :dm => 1, :bulge => 2, :disk => 3, :stars => 4, :bh => 5))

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
numdensity = (convert_numdensity, u"cm^-3")
sfr = (nothing, nothing) # check units
temp = (nothing, u"K")
mag = (nothing, nothing) # check units

particle_props = Bijection(
    Dict(
        :pos => "POS",
        :vel => "VEL",
        :id => "ID",
        :mass => "MASS",
        :u => "U",
        :rho => "RHO",
        :ne => "NE",
        :nh => "NH",
        :hsml => "HSML",
        :sfr => "SFR",
        :a_form => "AGE",
        :hsms => "HSMS",
        :acrs => "ACRS",
        :bhma => "BHMA",
        :bhmd => "BHMD",
        :bhpc => "BHPC",
        :acrb => "ACRB",
        :pot => "POT",
        :phid => "PHID",
        :abvc => "ABVC",
        :vrms => "VRMS",
        :vblk => "VBLK",
        :tngb => "TNGB",
        :iM => "iM",
        :zs => "Zs",
        :cldx => "CLDX",
        :hott => "HOTT",
        :temp => "TEMP",
        :deti => "DETI",
    ),
)

particle_units = Dict(
    :pos => pos,
    :vel => vel,
    :mass => mass,
    :u => energy,
    :rho => density,
    :ne => numdensity,
    :nh => numdensity,
    :hsml => pos, # test if actually distance
    :sfr => sfr,
    :hsms => pos, # test if actually distance
    :acrs => (nothing, nothing), # unclear units
    :bhma => mass,
    :bhmd => (nothing, nothing), # accretion rate?
    :acrb => pos, # test if actually distance
    :pot => (nothing, nothing), # Potential?
    :phid => (nothing, nothing), # dPotential/dt?
    :abvc => (nothing, nothing), # viscosity constant?
    :vrms => vel,
    :vblk => vel,
    :iM => mass,
    :zs => mass,
    :hott => temp,
    :temp => temp,
    :deti => (nothing, nothing), # unclear units
)

halo_props = Bijection(
    Dict(
        :glen => "GLEN",
        :goff => "GOFF",
        :mtot => "MTOT",
        :pos => "GPOS",
        :mtop => "MTOP",
        :rtop => "RTOP",
        :mvir => "MVIR",
        :rvir => "RVIR",
        :mmea => "MMEA",
        :rmea => "RMEA",
        :m200 => "M200",
        :r200 => "R200",
        :mcri => "MCRI",
        :rcri => "RCRI",
        :m500 => "M500",
        :r500 => "R500",
        :m5cc => "M5CC",
        :r5cc => "R5CC",
        :m25k => "M25K",
        :r25k => "R25K",
        :mgas => "MGAS",
        :mstr => "MSTR",
        :tgas => "TGAS",
        :lgas => "LGAS",
        :ygas => "YGAS",
        :ncon => "NCON",
        :mcon => "MCON",
        :nsub => "NSUB",
        :fsub => "FSUB",
    ),
)

bighalo_props = Bijection(Dict( #
    :bgpo => "BGPO",
    :bgma => "BGMA",
    :bgra => "BGRA",
))

subhalo_props = Bijection(
    Dict(
        :slen => "SLEN",
        :soff => "SOFF",
        :ssub => "SSUB",
        :msub => "MSUB",
        :pos => "SPOS",
        :vel => "SVEL",
        :scm => "SCM",
        :spin => "SPIN",
        :dsub => "DSUB",
        :vmax => "VMAX",
        :rmax => "RMAX",
        :rhms => "RHMS",
        :shmr => "SHMR",
        :reff => "REFF",
        :mbid => "MBID",
        :grnr => "GRNR",
        :smst => "SMST",
        :slum => "SLUM",
        :slat => "SLAT",
        :slob => "SLOB",
        :dust => "DUST",
        :sage => "SAGE",
        :sz => "SZ",
        :sfr => "SSFR",
        :sang => "SANG",
    ),
)

subfind_units = Dict(
    :mtot => mass,
    :pos => pos,
    :mtop => mass,
    :rtop => pos,
    :mvir => mass,
    :rvir => pos,
    :mmea => mass,
    :rmea => pos,
    :m200 => mass,
    :r200 => pos,
    :mcri => mass,
    :rcri => pos,
    :m500 => mass,
    :r500 => pos,
    :m5cc => mass,
    :r5cc => pos,
    :m25k => mass,
    :r25k => pos,
    :mgas => mass,
    :mstr => mass,
    :tgas => (nothing, nothing), # [KeV]?
    :lgas => (1e44, u"erg/s"),
    :mcon => mass,
    :bgpo => pos,
    :bgma => mass,
    :bgra => pos,
    :msub => mass,
    :vel => (h -> 1 + h.z, u"km/s"), # saved in physical units
    :scm => pos,
    :spin => spin, # test if actually spin
    :dsub => (nothing, nothing), # velocity dispersion?
    :vmax => vel,
    :rmax => pos,
    :rhms => pos,
    :shmr => pos,
    :reff => (h -> (1 + h.z) / h.h0, u"kpc"), # saved in physical units
    :smst => mass,
    :slum => mag,
    :slat => mag,
    :slob => mag,
    :dust => (nothing, nothing), # units unclear
    :sage => (nothing, nothing), # expansion factor parameter
    :sfr => (nothing, u"Msun/yr"),
    :sang => spin,
)

tree_props = Dict( #
    :m200 => :m_mean200, # ask if correct
    :mmea => :m_mean200, # ask if correct
    :mcri => :m_crit200, # ask if correct
    :mtop => :m_tophat, # ask if correct
    :mvir => :m_tophat, # ask if correct
    :dsub => :veldisp, # ask if correct
    :mbid => :most_bound_id,
    :rhms => :subhalf_mass, # ask if correct
    :smst => :submasstab,
)

tree_units = Dict(
    :m200 => mass,
    :mmea => mass,
    :mcri => mass,
    :mtop => mass,
    :mvir => mass,
    :pos => pos,
    :vel => vel,
    :dsub => (nothing, nothing), # velocity dispersion?
    :vmax => vel,
    :spin => spin,
    :rhms => mass,
    :smst => mass,
)

propexp = Dict(
    :pos => 1,
    :vel => 1,
    :vrms => 1,
    :vblk => 1,
    :pos => 1,
    :rtop => 1,
    :rvir => 1,
    :rmea => 1,
    :r200 => 1,
    :rcri => 1,
    :r500 => 1,
    :r5cc => 1,
    :r25k => 1,
    :bgpo => 1,
    :bgra => 1,
    :vel => 1,
    :scm => 1,
    :vmax => 1,
    :rmax => 1,
    :rhms => 1,
    :shmr => 1,
    :reff => 1,
    :rho => -3,
    :ne => -3,
    :nh => -3,
)

end
