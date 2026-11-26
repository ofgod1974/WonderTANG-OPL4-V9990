// Windows annotations collide with Verilated RTL port names IN and OUT.
// Include the runtime first, then remove only the annotations in this test.
#include "verilated.h"
#include "verilated_timing.h"
#undef IN
#undef OUT
