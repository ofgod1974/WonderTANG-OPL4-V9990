# Hardware test record

## HDMI preview2 — hardware testing pending

Image: `wonder_opl4_v9990_hdmi_nearest_preview2.fs`, SHA256 `aab291ac0115f24c906dfe3e6d18663cdb3041f111a5834ac13700d94ee741ca`.
Nearest-neighbor BLEND=0; stereo 16-bit / 48 kHz HDMI audio unchanged.
24 scaler cases and the HDMI regression passed. Analyzed timing checks passed;
no physical test or resolution of the preview1 failure is claimed.

## HDMI preview1 — instability reported on 2026-11-26

Image: `wonder_opl4_v9990_hdmi_preview.fs`, SHA256
`fc140fe7434116ca1152b1afedb09c2fd7e960fa020a1dedaf8bb34e7bf62780`.
This is a failed/unstable hardware test, despite the recorded functional
regression and analyzed setup/hold checks passing. The cause is not established.

- Software: Monkey Island V9990/OPL4 conversion. Whether 1 or 2 and the exact
  conversion build remain unspecified; do not silently assign an edition.
- The tester reports initial HDMI video and audio, followed by a failure.
- A 33.23-second supplied video shows the Lucasfilm logo, then an island scene.
  Bright vertical columns corrupt the upper part of the scene by approximately
  8 seconds. The lower scene remains visible. The display becomes black at
  approximately 27 seconds.
- The tester confirms the black screen occurs spontaneously, without reset,
  power-off or TV-input change. The cable shown around 6 seconds is the
  WonderTANG HDMI cable and remains connected throughout.
- The tester subsequently presses keys to skip the intro and reports a
  continuous whistle with the display remaining black. This does not establish
  whether the entire MSX CPU has stopped, the cartridge is stuck, or the
  presentation/audio path is failing.

The video itself is kept outside the repository. No claim of a power/USB
disconnection, analog-audio unplugging, or a proven HDMI-protocol/SDRAM/timing
root cause should be inferred from this report. A 0.004 ns minimum analyzed
setup margin is a concern to investigate, not a diagnosis.

Next controlled comparison: the same software, storage, slots and cabling
with the previously tested v0.2.0 image, changing only the FPGA `.fs` and
retaining YRW801 at `0x200000`. That comparison has not yet been reported for
this incident. The older positive reports below are historical observations.


## Version 0.2.0 (local alias: Versione 1)

Report received in the project conversation on 2026-11-07. Reporter: project
owner ofgod1974. Setup in the established test context: Philips NMS8245,
Pico+ boot/storage and WonderTANG 2.02b / Tang Nano 20K in slot 2.

| Software | Graphics | Audio | Scope |
|---|---|---|---|
| Monkey Island 1 V9990/OPL4 conversion | Reported good | OPL4 reported good | Simultaneous video/audio; exact build and duration unspecified |
| Monkey Island 2 V9990/OPL4 conversion | Reported good | OPL4 reported good | Simultaneous video/audio; exact build and duration unspecified |

The tester confirmed incorrect colors and graphics glitches with the same
game before the flag-only correction, and improvement with this image.
No full playthrough, complete mode/command coverage or BASIC test results
were reported. These are tester observations, not independently reproduced
measurements. Do not describe the firmware as fully compatible or stable.

## Separate experiment (local alias: Versione 2)

Adds new shared-memory arbitration. No hardware result is recorded and it
is not part of the v0.2.0 release. It must not inherit the positive reports
above merely because it includes the completion-flag change.
