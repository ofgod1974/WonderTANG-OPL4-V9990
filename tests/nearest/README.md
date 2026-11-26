# Scaler regression

Adapted from Papipapito/V9990TANG commit
`312e2691fe61a64373bebfea5a13d84f5693a021`, under the BSD license in
`LICENSES/V9990TANG-BSD-3-Clause.txt`. Upstream paths:

- `fpga/tb/video/tb_video.sv`: synthetic source, timing/pixel assertions.
- `fpga/tb/video/dpb_sim.sv`: simulation-only DPB primitive model.

The testbench is restricted here to the existing NTSC interface: PAL input
connections were removed and PAL/mode-sequence arguments are rejected.
`video_upscan_orig.sv` and both DVI wrappers are preserved baseline code
from this integration; only module names were changed to instantiate them
together. The DVI stub exposes the RGB/DE input; it does not test physical TMDS.

Run from the project root with Verilator, Zig C++ and Python 3 installed:

```powershell
./tests/run_nearest_sim.ps1 -VerilatorRoot C:/tools/verilator -Zig C:/tools/zig/zig.exe -Python C:/tools/python/python.exe
```

Separate generation/compilation is supported with `-GenerateOnly` and
`-CompileOnly`. The latter rejects changes to the RTL/testbench input hashes.
`windows_macros.h` removes Windows IN/OUT annotation macros that collide with
generated C++ names, without changing the RTL being simulated.

The matrix checks B1-B4, progressive/interlaced, ramp/alternating/noise patterns,
two checked frames after warm-up. It verifies BLEND=1 against the baseline and
BLEND=0 pixel, read-address, line/frame and sync properties. This is not a full
V9990 command-engine, MSX bus, OPL4 or physical HDMI simulation.
