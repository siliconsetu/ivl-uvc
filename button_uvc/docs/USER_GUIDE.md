# User guide

## Add the UVC to your testbench

Compile `uvc/btn_if.sv` and `uvc/btn_pkg.sv` with `-Iuvc`, after `uvm_pkg.sv`.

1. Instantiate the interface and connect the pin.

```systemverilog
btn_if b0 (clk, rst_n);
my_dut u0 (.clk(clk), .rst_n(rst_n), .button(b0.pin));
```

2. Pass it down from the top module.

```systemverilog
uvm_config_db#(virtual btn_if)::set(null, "uvm_test_top", "v0", b0);
```

3. In the test or env, make a `btn_cfg`, set it and the interface for the agent, and create the agent. `base_test.build_phase` in `example/tb/ex_pkg.sv` shows this for three agents.

4. Connect `agent.mon.ap` to your scoreboard. Copy handles to local variables first, as `connect_phase` in the example does.

5. Start a sequence.

```systemverilog
btn_random_seq s;
uvm_sequencer #(btn_item) q;
s = btn_random_seq::type_id::create("s");
s.n = 8;          // the channel's stable_cycles
s.count = 30;
q = agent.sqr;
s.start(q);
```

## Sequences

| Sequence | Use |
| --- | --- |
| `btn_press_seq` | Clean presses |
| `btn_bounce_seq` | 0, 1, 3 and 6 bounces on press crossed with the same on release |
| `btn_boundary_seq` | Widths and gaps at N-1, N, N+1; long hold |
| `btn_noise_seq` | Bursts of short glitches |
| `btn_random_seq` | Mix of all three item kinds |

## Write your own sequence

Extend `btn_base_seq` and call `send(kind, bounces, bounce_w, hold, rel_bounces, gap)`. Keep `bounce_w` and glitch `hold` below `n`, and gaps after a glitch below `n` if you want them counted as one burst.

## Passive mode

Set `is_active = 0` and the agent builds only the monitor. Set `has_coverage = 0` if an active agent already covers that pin.

## Debugging

| Symptom | Check |
| --- | --- |
| `uvm_pkg.sv` not found | Update the IVL_UVM clone and check `IVL_UVM_HOME` |
| Fatal `no cfg` or `no vif` | The config_db instance name must match the agent name |
| Fewer presses than driven | `stable_cycles` differs from the sequence's `n` or the design's N |
| Re-run a random failure | `make test TEST=random_test SEED=<n>` |
