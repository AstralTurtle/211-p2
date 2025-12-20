# Sequential Two's Complementer

This project implements a serial two's complementer using gate-level modeling.
## Design Intent

- The internal state `Q` is controlled by:
  - J = `~r & ~Q & x` (arm for the next cycle only when not resetting, state is 0, and input is 1)
  - K = `r` (synchronously reset to 0 whenever reset is asserted)
- The output is `y = Q ^ x` (pass-through until the first `1` with `r=0`, then inverts until the next reset).

## Files

- `flipflops.v`: Gate-level `D_Latch`, `D_FF` (master–slave), and `JK_FF`.
- `twos_complementer.v`: Gate-level top-level with one `JK_FF` and combinational J/K control and output gating.
- `twos_complementer_tb.v`: Self-checking testbench that drives sequences, prints mismatches, and writes `VCD`.

## Timing Estimates

Gate primitives include delays:

- `D_Latch` (in `flipflops.v`): 29 ns
- `D_FF` (in `flipflops.v`): 34 ns
- `JK_FF` (in `flipflops.v`): ~70 ns
- `twos_complementer` (combinational path): ~95 ns

The testbench uses a 100 ns clock period and samples `y` 96 ns after each posedge, providing sufficient margin for the worst-case combinational path.

## Testbench Behavior

- Initializes the DUT with reset for two cycles to ensure a known state.
- Drives 12 (`LEN=12`) bits of `x` and `r` in chronological order.
- Samples `y` 96 ns after each posedge of `clk` to allow gate-level settling and reports mismatches.
- Dumps `twos_complementer_tb.vcd` for visual inspection.

## Example Sequences

Testbench input sequence (chronological order):
- x: 1,0,1,0,1,1,0,1,0,0,1,1
- r: 1,0,0,0,1,0,0,0,0,0,0,0

Expected output with J = `~r & ~Q & x`, K = `r`, y = `Q ^ x`:
- y: 0,0,0,1,1,0,0,0,1,1,0,0

Behavior:
- Steps 0–1: Reset clears state; output stays 0 (passthrough with Q=0, x∈{1,0}).
- Step 2: First `1` with `r=0` sets state to 1 on next cycle, but output shows 0 (pre-transition).
- Step 3: State is now 1; output inverts (Q=1, x=0 → y=1).
- Step 4: Reset `r=1` clears state back to 0; output is 1 (pre-reset).
- Steps 5+: State remains 0 or holds based on subsequent inputs.

## State/Output Table

| r | x | Q (curr) | Q (next) | y |
|:-:|:-:|:-------:|:--------:|:-:|
| 0 | 0 |    0    |    0     |     0     |
| 0 | 1 |    0    |    1     |     1     |
| 0 | 0 |    1    |    1     |     1     |
| 0 | 1 |    1    |    1     |     0     |
| 1 | 0 |    0    |    0     |     0     |
| 1 | 1 |    0    |    0     |     1     |
| 1 | 0 |    1    |    0     |     0     |
| 1 | 1 |    1    |    0     |     1     |

## Notes

- All timing here is functional estimation based on gate delays in the source (`#` annotated primitives) and module-level comments; it is not P&R or STA timing.
- For different technology/conditions, adjust primitive delays accordingly if you want to explore timing sensitivity.
