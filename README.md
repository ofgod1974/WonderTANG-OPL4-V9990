> **0.3.0-hdmi-preview2 — OPL4 stereo su HDMI, con test hardware positivi.**
> Base v0.2.0 / Versione 1. Provata dal proprietario con cinque giochi; test ancora in corso.
> Vedere [progetto HDMI e verifiche](docs/hdmi-preview2.md).
> La documentazione v0.2.0 sotto descrive la base; gli esiti hardware della
> Versione 1 non costituiscono una prova del nuovo trasmettitore HDMI.

# WonderTANG OPL4 + V9990 (experimental)

Integration of MoonTANG OPL4 sound and tnCartWonder/Tiny9990 graphics on a
WonderTANG 2.0b / 2.02b with Tang Nano 20K (GW2AR-LV18QN88C8/I7).

**Work in progress. Hardware compatibility is incomplete. This is not a stable release.**

- Tiny9990 graphics with command engine, HDMI video using the existing 27 MHz raster.
- OPL4 FM + PCM, 2 MiB YRW801 wave ROM plus 2 MiB sample RAM.
- OPL4 stereo PCM audio over HDMI (16 bit / 48 kHz), plus the existing mono J3 / MSX SOUNDIN output.
- No Nextor, memory mapper, SCC, OPLL or MSX-Audio in this build.
- Boot and storage provided by a separate cartridge, such as Pico+.

## Baseline and rollback: version 0.2.0 / tested "Versione 1"

The previous v0.2.0 release is the **flag-only** build tested by the project owner. Download
[`wonder_opl4_v9990_v0.2.0.fs`](firmware/wonder_opl4_v9990_v0.2.0.fs)
and verify [SHA256SUMS](firmware/SHA256SUMS).
It fixes the Tiny9990 command-completion flag; it retains the previous UMA
arbitration and does not add HDMI audio. The separate experimental build with
new arbitration (locally called "Versione 2") is **not included**.

See [release notes](docs/releases/v0.2.0.md) for programming and rollback,
and [hardware test records](docs/hardware-tests.md) for the scope of validation.

## Upstream projects

This integration derives from two separate projects. It is not an official release
of either project. Exact source revisions and firmware checksum are recorded in
[UPSTREAMS.json](UPSTREAMS.json).

| Source | Starting revision | Integrated code |
|---|---|---|
| [herraa1/tnCartWonder](https://github.com/herraa1/tnCartWonder), itself derived from [buppu3/tnCart](https://github.com/buppu3/tnCart) | `d3a54f1b0df9e56c0d27ce1d0460f79f593d5568` | `rtl/` |
| [Papipapito/MoonTANG](https://github.com/Papipapito/MoonTANG) | `b2770265d02cdf30c721a8ace12793e63ec6e776` | `moon/` |
| [Papipapito/V9990TANG](https://github.com/Papipapito/V9990TANG) | `312e2691fe61a64373bebfea5a13d84f5693a021` | BLEND=0 scaler port only; local sprite priority optimization is separate |

The WonderTANG hardware project is [lfantoniosi/WonderTANG](https://github.com/lfantoniosi/WonderTANG).
Original per-file copyright and license notices are retained.

## Credits and thanks

This integration builds on the work of the following authors and projects:

| Author / project | Contribution used here |
|---|---|
| **Papipapito (Albert)** — [MoonTANG](https://github.com/Papipapito/MoonTANG) / MSXimus | V9990TANG BLEND=0 scaler port (pinned in UPSTREAMS.json); standalone OPL4 integration, PCM glue, wave-memory interface, YRW801 loader, mixer, I2S hand-off and MSX test programs. MoonTANG credits **Claude (Anthropic)** as a pair-programming co-author of that upstream port. |
| **Shinobu Hashimoto (buppu3)** — [tnCart](https://github.com/buppu3/tnCart) | Tiny9990 graphics, command engine, MSX bus front-end, SDRAM/UMA controller and video infrastructure. |
| **Albert Herranz (herraa1)** — [tnCartWonder](https://github.com/herraa1/tnCartWonder) | WonderTANG port, wt200b board mapping and clocking, and I2S transmitter. |
| **Luis Felipe Antoniosi (lfantoniosi)** — [WonderTANG](https://github.com/lfantoniosi/WonderTANG) | Cartridge hardware and pinout; the original SPI flash reader underlying MoonTANG's flash interface. |
| **Greg Taylor (gtaylormb)** — [OPL3 FPGA](https://github.com/gtaylormb/opl3_fpga) | OPL3 FM core. Its upstream credits include Robson Cozendey, Steffen Ohrendorf, Nuke.YKT and carbon14/opl3 for algorithm and reverse-engineering origins. |
| **Jokin Miragaia (antxiko)** — mangOPL4 | Gowin adaptations and the OPL3/MoonSound cartridge wrapper inherited through MoonTANG. |
| **srg320** — [Arcade-PsikyoSH2_MiSTer](https://github.com/srg320/Arcade-PsikyoSH2_MiSTer) | YMF278B PCM/wavetable engine, derived from MAME's ymf278b implementation by **R. Belmont, Olivier Galibert and hap**. |
| **Dan Gisselquist** — Gisselquist Technology | Asynchronous FIFO used by the FM host interface. |
| **Sameer Puri** — [hdl-util/hdmi](https://github.com/hdl-util/hdmi), via MoonTANG | HDMI packetization, BCH, InfoFrames, IEC 60958 and TMDS/TERC4 coding. MIT license retained in `LICENSES/HDMI-MIT.txt`; local adaptations documented in `docs/hdmi-preview.md`. |
| **Gowin Semiconductor** and **Sipeed** | Gowin FPGA primitives (including OSER10 and TLVDS_OBUF), Tang Nano 20K hardware and tool support. The inherited DVI_TX IP remains in the source tree but is not compiled in this HDMI variant. |

Original source notices and license texts are retained in the files and in
[LICENSES](LICENSES/). The integration changes are described below under
[Integration changes](#integration-changes); upstream work is attributed to its
original authors, and no upstream endorsement is implied.

For the inherited component history, see the [MoonTANG credits at our starting
revision](https://github.com/Papipapito/MoonTANG/blob/b2770265d02cdf30c721a8ace12793e63ec6e776/CREDITS.md)
and the preserved [third-party notices](LICENSES/MoonTANG-third-party.md).
Those notices also cover other MoonTANG builds: this combined build uses the
tnCart SDRAM/UMA controller and adapted MoonTANG/hdl-util HDMI packet modules.
The autonomous HDMI raster and upstream serializer are not used; MSX-Audio and
alternate-board components are outside this build.


## Current HDMI validation

HDMI firmware: [`wonder_opl4_v9990_hdmi_nearest_preview2.fs`](firmware/wonder_opl4_v9990_hdmi_nearest_preview2.fs).
The scaler uses nearest-neighbor `BLEND=0` from Papipapito/V9990TANG;
audio remains stereo 16-bit / 48 kHz. Analyzed setup/hold violations: zero;
minimum setup 0.143 ns, hold 0.060 ns. Scaler regression: 24/24 cases;
HDMI regression passed. [Validation and programming](docs/hdmi-preview2.md).

On 2026-12-01 the owner reports HDMI preview2 working with Monkey Island 1 and 2,
Go Figure, Life on Earth, and Myths and Dragons, and explicitly validates the
same games for v0.2.0 (analog audio). Further testing is in progress; exact builds,
duration and full playthroughs are unspecified. See [hardware records](docs/hardware-tests.md).
Preview1's failure is retained in the history. v0.2.0 remains the rollback.
[Download the HDMI release](https://github.com/ofgod1974/WonderTANG-OPL4-V9990/releases/tag/v0.3.0-hdmi-preview2).
Only the FPGA `.fs` changes; YRW801 remains at `0x200000`.
The local sprite priority selector is balanced without adding registers or latency; 8,454,144 equivalence cases passed.

## Baseline validation and known problems

Version 0.2.0: Gowin 1.9.12, placement 2 / routing 0. The analyzed paths have
zero setup and hold violations, with **0.009 ns minimum setup slack**.
This very small margin and the inherited constraints do not establish full
hardware correctness. There has been no full event-driven RTL simulation.

Hardware reports from the project owner, Philips NMS8245, Pico+ and WonderTANG:

| Test on version 0.2.0 | Observation |
|---|---|
| Monkey Island 1, V9990/OPL4 conversion | Tester reports good V9990 graphics and OPL4 audio together. Previous firmware showed incorrect colors and graphics glitches with the same game. |
| Monkey Island 2, V9990/OPL4 conversion | Tester reports good V9990 graphics and OPL4 audio together. Exact conversion versions and test duration were not supplied. |
| BASIC FM / PCM / wave ROM / RAM tests | No completed results recorded. |
| Go Figure; Life on Earth; Myths and Dragons | Owner validates these games for v0.2.0 on 2026-12-01; further tests in progress. |
| Complete playthroughs and all V9990 modes | Not established by the reported tests. |

These are user-reported observations, not independent or exhaustive validation.
The new-arbitration experiment remains separate and has no recorded MSX test.

### Historical observations on the earlier firmware

The following reports predate the completion-flag fix. They have not all been
retested on 0.2.0 and must not be read as current results for this release.

| Test | Observation |
|---|---|
| Pinball Fantasies demo, build b0129, dated 2026-10-10 | Reports OPL4 detected and V9990 not detected; stops. OPL4 detection does not prove audio or wave ROM playback. |
| Galaga V9990, photographed | Severe repeated blocks / corrupted image. |
| Wolf3D demo V9990, video supplied by tester | Reported to work on this firmware; exact program still unknown. |
| V9990 logo animation test, exact program unknown | Logos are drawn but do not move as expected. |
| OPL4 BASIC FM / PCM / wave ROM / RAM tests | **Pending**. |


## Build and test

Install Gowin FPGA Designer with a valid license. From the repository root:

```text
gw_sh build.tcl
```

The expected output is `impl/pnr/wonder_opl4_v9990_hdmi_preview.fs`. Check the new timing and
resource reports for each build; do not reuse an old output after a failed build.

The tested prebuilt image is in `firmware/`, with its SHA-256 checksum.
For publication, the original `wonder_opl4_v9990_flagfix.fs` was renamed to
`wonder_opl4_v9990_v0.2.0.fs` without changing any bytes.
Current Italian instructions: [HDMI test and rollback](docs/prova-hdmi.md).
The [older build guide](docs/build-and-test.it.md) describes the v0.2.0 baseline.
Reports are in `reports/`; BASIC checks are in `test-msx/`.
The Python tests in `tests/` check arithmetic equivalence of the FIFO and envelope
optimizations. The completion-flag test checks the actual source expression
against its truth table. These older checks do not simulate the full FPGA. The new `hdmi_audio_tb.sv` regression simulates the HDMI wrapper and packet logic with output-primitive stubs; it is also not a full-system or physical HDMI test.

**YRW801 ROM is not included.** The firmware expects a user-supplied 2,097,152-byte
image in SPI flash at byte offset `0x200000`. The FPGA bitstream starts at `0x000000`.
SDRAM addresses are managed by the FPGA and are not Programmer flash addresses.
Check the saved Programmer Start Address (`0x0200000`, equivalently `0x200000`); do not infer it from the shortened address formatting in the log.

## Integration changes

- HDMI preview: externally timed HDMI packet insertion, 48 kHz stereo handshake from the existing OPL4 mixer, fixed N/CTS, reset-safe audio buffers and packet-completion-driven IEC counter. Analog audio, video front end, memory map and UMA remain unchanged.

- Version 0.2.0: P#6.CE uses `CE_save | STATUS.CE_intr`, separating command completion from P#5 command-busy status.

- Shared tnCart UMA / SDRAM controller for video RAM and OPL4 wave memory.
- New wave-memory bridge with byte writes, aligned word reads, refresh and watchdog.
- Combined I/O bus, interrupt, wait, reset and clock wiring.
- OPL4 loader and mixer retained; private MoonTANG SDRAM controller replaced by shared access.
- Three synchronous OPL4 register banks mapped to BSRAM.
- FIFO pointers and shared read/write rotations reduce video logic usage.
- Envelope product replaced with equivalent shifts for table values 0, 1, 2, 4 and 8.

Both the baseline and HDMI preview use a 54 MHz PCM engine with clock enable 392/625
(33.8688 MHz effective). Alternative clock / FSM experiments are not included.

## Licensing

Integration changes are provided under GPL-3.0-or-later; see [LICENSE](LICENSE).
Upstream components retain their original licenses (including LGPL and BSD).
See [third-party notices](LICENSES/MoonTANG-third-party.md),
[tnCartWonder license](LICENSES/tnCartWonder-BSD-3-Clause.txt) and source headers.
The third-party notice is retained from MoonTANG and also describes components
that are not part of this build. The original Yamaha sample ROM is not redistributed.
