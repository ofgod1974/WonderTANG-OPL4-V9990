# Rejected timing attempt

Same nearest-neighbor RTL as preview2; Gowin 1.9.12 placement 2 / routing 0.
Logic 17759/20736, CLS 9889/10368, BSRAM 44/46.
Setup worst slack -0.539 ns; 12 endpoints in the CLK_BASE group have
negative setup slack (total -4.273 ns). Hold checks passed.

This attempt is not a deliverable firmware. Its bitstream is not packaged.
Retained reports explain the subsequent placement change; no clock or timing
exception was relaxed to make this attempt appear to pass.
