# Verification Architecture

## Transaction path

1. The test invokes the generator with directed arrays or randomized transaction settings.
2. The generator places write/read transaction objects into separate mailboxes.
3. Write and read drivers apply requests through the interface clocking blocks.
4. Passive monitors observe the interface and publish transactions.
5. The write monitor sends observed writes to the reference model and scoreboard write collector.
6. The read monitor sends captured read responses to the scoreboard and read requests to the reference model.
7. The reference model predicts read data and sends expected transactions to the scoreboard.
8. The scoreboard compares address, read data, and valid fields.
9. The coverage collector samples monitored transactions.

## Component responsibilities

- **Generator:** creates transaction objects and controls write-then-read stimulus phases.
- **Drivers:** translate transactions into pin-level activity.
- **Monitors:** observe actual interface activity rather than assuming generated stimulus was accepted.
- **Reference model:** stores expected memory contents and predicts read responses.
- **Scoreboard:** compares actual and expected read transactions.
- **Coverage:** tracks block selection, word position, data categories, written/unwritten state, and selected crosses.
- **Environment:** constructs, connects, and starts the components.

## Important implementation note

This is a custom class-based SystemVerilog testbench inspired by common UVM architecture. It does not instantiate UVM components or use UVM phases, factory registration, sequences, or the UVM configuration database.
