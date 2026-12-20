# Verification Plan

## DUT summary

Four memory blocks, each containing 32 words of 8 bits. The 7-bit address uses bits [6:5] for block selection and [4:0] for the word index. Read responses are signaled with `valid`; the supplied RTL implements a one-cycle synchronous read response. Reset is active-low and asynchronous.

## Implemented scenarios

| Scenario | Main checks |
|---|---|
| Random | Randomized write addresses/data and readback comparisons |
| Full sweep | All 128 addresses are written and read |
| Block boundary | First and last word in each decoder block |
| Walking-1 | Each data bit is set individually |
| Fixed patterns | 00, FF, AA, and 55 in every block |
| Read unwritten | Selected addresses return the reset value |
| Combined regression | Runs all scenarios in one simulation and accumulates coverage |

## Current coverage model

Write coverage samples block, word offset category, and data category, including crosses of block with offset and block with data. Read coverage samples block, offset, whether the address was previously written, zero/nonzero read data, and selected crosses.

## Recommended extensions

- Walking-0 data patterns.
- Same-address overwrite and read-after-overwrite.
- Back-to-back read and write requests.
- Randomized read/write interleaving.
- Simultaneous read/write behavior, including same-address access.
- Reset during active traffic.
- Explicit checks for unmatched or outstanding transactions at end of test.
- Review reference-model synchronization and monitor response alignment.
- Coverage-bin closure analysis.
- Fault injection/mutation tests to establish that the checker detects representative RTL defects.

## Result interpretation

The checked-in README transcribes the supplied simulation screenshots. A passing scoreboard run is evidence for the observed transactions and compared fields in that run; it is not a proof of exhaustive correctness. Functional coverage is limited to the covergroups implemented in the current testbench.
