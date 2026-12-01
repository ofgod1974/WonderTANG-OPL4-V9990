# Hardware test record

## HDMI preview2 — positive owner tests reported on 2026-12-01

Image: `wonder_opl4_v9990_hdmi_nearest_preview2.fs`, SHA256
`aab291ac0115f24c906dfe3e6d18663cdb3041f111a5834ac13700d94ee741ca`.
Reporter: ofgod1974. Established setup: Philips NMS8245, Pico+ boot/storage,
WonderTANG 2.02b / Tang Nano 20K in slot 2. No setup change was reported.
The owner confirms this HDMI version works and explicitly validates the same
game list for the previous v0.2.0 version. The latter has analog audio only.

| Software | HDMI preview2 | v0.2.0 previous version |
|---|---|---|
| Monkey Island 1 | Reported working, HDMI video/audio | Reported working; analog audio |
| Monkey Island 2 | Reported working, HDMI video/audio | Reported working; analog audio |
| Go Figure | Reported working, HDMI video/audio | Reported working; analog audio |
| Life on Earth | Reported working, HDMI video/audio | Reported working; analog audio |
| Myths and Dragons | Reported working, HDMI video/audio | Reported working; analog audio |

The HDMI routing is reported working with these games. Exact software builds,
test duration, complete playthroughs and a separate stereo channel-isolation
test were not supplied. Further testing remains in progress. This is a positive
owner report, not independent or exhaustive validation of MSX compatibility.
The old preview1 failure below is retained; these results do not retroactively
validate that unstable HDMI image or establish its failure's root cause.
Build-time RTL and timing reports remain unchanged as historical evidence.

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

Update 2026-12-01: the owner explicitly validates all five games in the table
above for this previous version as well. Audio on v0.2.0 remains analog.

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
