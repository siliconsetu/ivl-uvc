# Button UVC: a template UVM component for IVL_UVM

A small, complete UVM verification component for a mechanical button on a digital pin, with contact bounce and noise. It runs on Icarus Verilog with [IVL_UVM](https://blog.asfigo.com/2026/12/ivluvm-uvm-testbenches-running-on.html), and on Verilator for assertions and code coverage. It is meant to be copied as the starting point for other UVCs.

## What is in it

| Folder | Contents |
| --- | --- |
| `uvc/` | The reusable part: interface, item, sequences, driver, monitor, coverage, agent |
| `sva/` | Reusable assertions for a debounced output |
| `example/` | A debouncer design, a UVM environment with a scoreboard, 7 tests, the Verilator replay |
| `docs/` | Specification, user guide, verification plan, template guide |
| `scripts/` | Coverage reports, assertion run, planted-bug test |

## Quick start

Needs a recent Icarus Verilog development build, an IVL_UVM clone that has `ivl_uvm_src/uvm_pkg.sv`, Python 3, and Verilator 5 for `make sva`.

```sh
export IVL_UVM_HOME=$HOME/ivl_uvm
make sim        # 7 tests and functional coverage
make sva        # assertions and code coverage
make mutants    # planted bugs, each must be caught
```

## Results

Measured with Verilator 5.050, a development build of Icarus and IVL_UVM commit 1e9e229, N = 8.

| Check | Result |
| --- | --- |
| Tests | 7/7 pass |
| Functional coverage | 78/78 bins (two channels) |
| Assertions | 14 instances, 0 failures; 6/6 cover points hit |
| Code coverage of the example design | line 5/5, branch 4/4, toggle 18/18 |
| Planted design bugs | 8/8 caught by the tests, and 8/8 by the assertions |
| Random seeds | 100 seeds of the random and reset tests pass |

Also passing: all tests at N = 3, 4, 16 and 64 (N = 3 has one fewer coverage bin per channel). The unchanged `01_rtl/debouncer.v` from Chipyatra-v1 passes the tests at N = 4, 8 and 16:

```sh
make doorbell CHIPYATRA=/path/to/Chipyatra-v1
make sva RTL=/path/to/Chipyatra-v1/01_rtl/debouncer.v DUTDEF=-DDOORBELL
```

## Limits

- One bit per agent.
- Pin edges are aligned to the clock, so metastability is not modeled.
- No constraints or `covergroup`: randomness is `$urandom`, coverage is counters.
- Assertions run on a replay of recorded pins, not inside the UVM run.
