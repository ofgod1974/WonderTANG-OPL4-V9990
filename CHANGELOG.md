# Changelog

## 2026-12-01 — HDMI preview2 hardware report and publication

- Publish the unchanged HDMI preview2 firmware with positive owner reports for Monkey Island 1/2, Go Figure, Life on Earth and Myths and Dragons.
- Record the owner's explicit validation of the same games on previous v0.2.0 (analog audio).
- Keep preview1 failure history and build-time reports; broader testing remains in progress.

## 0.3.0-hdmi-preview2 - 2026-11-26 (local experimental candidate)

- Port only the V9990TANG BLEND=0 nearest-neighbor scaler, including B4 read stepping.
- Keep stereo 16-bit / 48 kHz HDMI audio, video timings, UMA and memory map unchanged.
- Pass 24 scaler regression cases and HDMI packet/video/audio regression.
- Gowin analyzed setup/hold checks pass: minimum 0.143/0.060 ns.
- Record CLS 9874/10368 (preview1: 10281); hardware validation pending.
- Balance the sprite priority selector with 8,454,144 equivalence cases; preserve output latency and gating.
- Preserve v0.2.0 rollback; preview1 Monkey Island instability remains documented.

## 0.3.0-hdmi-preview1 - 2026-11-24 (local experimental candidate)

- Add OPL4 stereo LPCM over HDMI, 16 bit / 48 kHz, alongside existing mono SOUNDIN.
- Preserve the v0.2.0 video front end, clocks, V9990/OPL4 engines, P6 fix, UMA and memory map.
- Use an audio CDC handshake, block-RAM queue, static packet ROM and serial PCM/BCH generator.
- Pass the HDMI functional regression and analyzed setup/hold timing with Gowin 1.9.12, placement 2 / routing 0: minimum setup 0.004 ns, hold 0.060 ns.
- Record Logic 19,856/20,736, CLS 10,281/10,368, BSRAM 44/46. Hardware/TV testing remains pending.
- Include the tested v0.2.0 rollback and unchanged YRW801 flash offset 0x200000. No external PSG/SCC capture.


## 0.2.0 - 2026-11-24

- Publish the tested local "Versione 1" image without rebuilding or changing bytes.
- Correct Tiny9990 P#6 command-completion status to use CE_intr, not command busy.
- Retain the previous UMA controller, clocks and memory map; no HDMI audio.
- Record owner-reported Monkey Island 1 and 2 V9990/OPL4 results and limitations.
- Preserve the earlier combined firmware for rollback.

## Earlier unversioned integration

Combined MoonTANG OPL4 and tnCartWonder/Tiny9990 with shared SDRAM.
Previous published main: b9317d69b40d349a9acba6adf74cfb7e77614541.
