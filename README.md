# SystemVerilog Decoder-Based RAM Verification

A modular, class-based SystemVerilog testbench for a decoder-based **128 × 8 RAM**, using transaction objects, mailboxes, drivers, passive monitors, a reference model, a scoreboard, and functional coverage.

> **Scope:** This is a SystemVerilog class-based, UVM-inspired environment. It does not use the UVM library. The supplied Synopsys VCS reports show successful execution of the included scenarios; see [Simulation Results](#simulation-results).

## Design under test

The DUT contains four blocks, each holding 32 words of 8 bits.

| Property | Value |
|---|---:|
| Organization | 4 blocks × 32 words × 8 bits |
| Capacity | 128 × 8 bits (1,024 bits) |
| Address width | 7 bits |
| Block select | `addr[6:5]` |
| Word select | `addr[4:0]` |
| Read latency | 1 clock cycle |
| Reset | Active-low asynchronous (`rst_n`) |

The DUT supports write enable (`we`), read enable (`re`), address, write data, read data, and a response-valid signal.

## Verification architecture

```text
                         Test
                          |
                       Generator
                          |
                  +-------+-------+
                  |               |
             Write mailbox   Read mailbox
                  |               |
             Write driver    Read driver
                  |               |
                  +------ DUT ----+
                          |
                    RAM interface
                          |
                  +-------+-------+
                  |               |
              Write monitor   Read monitor
                  |               |
            +-----+-----+    +----+-----+
            |           |    |          |
        Scoreboard  Reference model    |
            |           |               |
            +------ expected/actual ----+
                          |
                    Pass / Fail

        Monitored transactions also feed functional coverage.
```

| Component | Responsibility |
|---|---|
| `design.sv` | Decoder-based RAM RTL. |
| `interface.sv` | DUT signals, clocking blocks, and driver/monitor modports. |
| `transaction.sv` | Transaction object for operation, address, data, and response fields. |
| `generator.sv` | Creates directed/random transactions and sends them through mailboxes. |
| `write_driver.sv`, `read_driver.sv` | Drive write and read requests to the DUT. |
| `write_monitor.sv`, `read_monitor.sv` | Observe bus activity and publish monitored transactions. |
| `referance_model.sv` | Maintains the software memory model and predicts read data. The filename preserves the spelling used by the current include directive. |
| `scoreboard.sv` | Compares actual read responses with expected responses and tracks counts. |
| `coverage.sv` | Samples monitored transactions using covergroups, coverpoints, bins, and crosses. |
| `environment.sv` | Builds, connects, and starts verification components. |
| `test.sv` | Defines directed, randomized, and combined test scenarios. |
| `testbench.sv` | Top-level module: clock, interface, DUT, test selection, and simulation control. |

## Implemented test scenarios

| Test | Purpose |
|---|---|
| `ram_random_test` | 64 randomized writes followed by 64 reads; read addresses include previously written locations and randomized addresses. |
| `ram_full_sweep_test` | Writes and reads all 128 addresses. |
| `ram_block_boundary_test` | Exercises first and last words of all four memory blocks. |
| `ram_walking1_data_test` | Applies the eight walking-1 data patterns across all blocks. |
| `ram_pattern_test` | Applies `00`, `FF`, `AA`, and `55` patterns in each block. |
| `ram_read_unwritten_test` | Reads selected locations after reset and before any write. |
| `ram_all_tests` | Runs the six scenarios sequentially in one simulation, accumulating coverage. |

Select a test with the `TESTNAME` plusarg:

```text
+TESTNAME=ram_all_tests
```

Supported values are the six individual names above and `ram_all_tests`. If omitted, the top-level testbench defaults to `ram_random_test`.

## Simulation results

The VCS report screenshots supplied with the source archive were used to transcribe the results below. The screenshot image files themselves are **not yet present in this GitHub repository**; add them under `Simulation_output/` to make the evidence directly viewable here. The combined report records:

| Metric | Reported result |
|---|---:|
| Writes observed | 248 |
| Read comparisons passed | 256 |
| Read comparisons failed | 0 |
| Write functional coverage | 100.00% |
| Read functional coverage | 96.43% |
| Scoreboard status | `TEST PASSED` |

The individual report screenshots show zero read mismatches for each included scenario. Functional coverage percentages refer only to the coverpoints and crosses implemented in `coverage.sv`; they are not code coverage or proof of exhaustive verification. The combined run accumulates coverage across the scenarios.

## Running the simulation

### EDA Playground

1. Open [EDA Playground](https://www.edaplayground.com/).
2. Select SystemVerilog and a simulator supporting classes, mailboxes, covergroups, and plusargs. The supplied screenshots were generated with Synopsys VCS.
3. Add `design.sv` to the Design pane.
4. Add the testbench source files to the Testbench pane as separate files/tabs, preserving their filenames.
5. Set the run option, for example `+TESTNAME=ram_all_tests`.
6. Run and inspect the console output. The top-level testbench requests a `dump.vcd` waveform.

The current `testbench.sv` uses `include` directives for the supporting files. When using EDA Playground, add all included files to the project and ensure the simulator's include search path can resolve them.

### Local simulator

Compile the RTL and testbench with a SystemVerilog simulator that supports the constructs used by the environment. Exact compile commands depend on the simulator and installed version.

## Repository layout

```text
.
├── README.md
├── rtl/
│   └── design.sv
├── testbench/
│   ├── interface.sv
│   ├── transaction.sv
│   ├── generator.sv
│   ├── write_driver.sv
│   ├── read_driver.sv
│   ├── write_monitor.sv
│   ├── read_monitor.sv
│   ├── referance_model.sv
│   ├── scoreboard.sv
│   ├── coverage.sv
│   ├── environment.sv
│   ├── test.sv
│   └── testbench.sv
├── docs/
│   ├── verification-plan.md
│   └── architecture.md
└── Simulation_output/
    └── VCS report screenshots
```

## Current scope and future improvements

The implemented tests mainly use a write phase followed by a read phase, plus a read-before-write test. The following are planned extensions, not features claimed as implemented:

- Add walking-0 data patterns.
- Add same-address overwrite and read-after-overwrite tests.
- Add back-to-back read and write tests.
- Add randomized read/write interleaving.
- Define and verify simultaneous read/write behavior, especially same-address access.
- Add reset-during-traffic testing and reset handling in the reference model.
- Strengthen end-of-test checks for outstanding or unmatched transactions.
- Review monitor/reference-model synchronization and response timing under back-to-back traffic.
- Investigate uncovered coverage bins.
- Use fault injection/mutation testing to validate that the testbench detects injected RTL defects.

## Learning outcomes

This project provides practice with decoder-based memory organization, SystemVerilog interfaces and clocking blocks, class-based testbench structure, mailboxes, directed/random stimulus, drivers, monitors, reference models, scoreboards, functional coverage, plusarg-based test selection, and simulation-result analysis.

**Summary:** A four-block, 128 × 8 decoder RAM is exercised by a modular SystemVerilog verification environment. The included simulation reports document the current test results, while the future-work list identifies areas for additional robustness and coverage.
