# Synchronous FIFO: Design and Class-Based Verification

**Status: in progress.** The FIFO RTL, interface and transaction class are done; the rest of the testbench is being built step by step.

A parameterized synchronous FIFO in SystemVerilog, verified with a class-based, UVM-style testbench: constrained-random stimulus, a self-checking scoreboard, functional coverage and SystemVerilog Assertions (SVA). The testbench uses the UVM structure (driver, monitor, scoreboard, environment) in plain SystemVerilog; a port to the UVM library is planned next.

## Design (`rtl/sync_fifo.sv`)

| Parameter | Default | Meaning |
|---|---|---|
| `WIDTH` | 8 | Bits per entry |
| `DEPTH` | 16 | Number of entries (power of 2) |

| Signal | Dir | Description |
|---|---|---|
| `clk`, `rst_n` | in | Clock, active-low asynchronous reset |
| `push`, `wdata` | in | Write request and data |
| `pop` | in | Read request |
| `rdata` | out | Oldest entry (first-word fall-through) |
| `full`, `empty` | out | Status flags |
| `count` | out | Entries stored, 0 to `DEPTH` |

Behavior:
- A push while full and a pop while empty are ignored (`do_push = push && !full`, `do_pop = pop && !empty`).
- A push and a pop in the same cycle both happen, and `count` stays the same.
- Read and write pointers are `$clog2(DEPTH)` bits wide, so they wrap around the circular buffer on overflow.

## Verification plan

| Feature | Stimulus | Check |
|---|---|---|
| Data comes out in order | Random push/pop | Scoreboard compares `rdata` with a queue reference model |
| `count`, `full`, `empty` correct | All phases | Scoreboard and SVA |
| Push when full is ignored | Push-heavy random phase | Scoreboard and SVA |
| Pop when empty is ignored | Pop-heavy random phase | Scoreboard and SVA |
| Push and pop in the same cycle | Mixed random phase | Scoreboard and SVA |

## Progress

- [x] FIFO RTL
- [x] Configuration package, interface and transaction class
- [ ] Driver and monitor
- [ ] Scoreboard with reference model
- [ ] Generator, environment, top module
- [ ] Constraints and functional coverage
- [ ] SVA properties
- [ ] Planted bugs and results
- [ ] Port to UVM

## Layout

```
rtl/   design
tb/    testbench (interface, classes, top module)
sva/   assertions
docs/  verification plan and results
```
