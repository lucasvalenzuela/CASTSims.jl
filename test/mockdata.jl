# Mock output of a Magneticum box: a snapshot 000 in Gadget format 2 with two gas particles, in the file layout of
# GadgetReader's default snapshot manager.

using GadgetIO: InfoLine, SnapshotHeader, write_block, write_header, write_info_block
using Logging: Logging

function write_mock_snapshot(dir)
    snapdir = joinpath(dir, "snapdir_000")
    mkpath(snapdir)
    h = SnapshotHeader()
    h.npart = Int32[2, 0, 0, 0, 0, 0]
    h.nall = UInt32[2, 0, 0, 0, 0, 0]
    h.massarr = zeros(6)
    h.time = 1.0
    h.z = 0.0
    h.num_files = 1
    h.boxsize = 100.0
    h.omega_0 = 0.3
    h.omega_l = 0.7
    h.h0 = 0.7
    gas = Int32[1, 0, 0, 0, 0, 0]
    info = [
        InfoLine("POS", Float32, Int32(3), gas),
        InfoLine("VEL", Float32, Int32(3), gas),
        InfoLine("ID", UInt32, Int32(1), gas),
        InfoLine("MASS", Float32, Int32(1), gas),
    ]
    # GadgetIO logs each block that it writes
    Logging.with_logger(Logging.NullLogger()) do
        open(joinpath(snapdir, "snap_000.0"), "w") do f
            write_header(f, h)
            write_info_block(f, info)
            write_block(f, Float32[10 20; 30 40; 50 60], "POS")
            write_block(f, zeros(Float32, 3, 2), "VEL")
            write_block(f, UInt32[1, 2], "ID")
            write_block(f, Float32[0.1, 0.2], "MASS")
        end
    end
    return dir
end
