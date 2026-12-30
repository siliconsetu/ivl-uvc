# Button UVC specification

Version 1.0. Requirement IDs are used in the verification plan.

## 1. Scope

A reusable UVM component for one digital input pin driven by a mechanical button or a similar GPIO source. It generates presses, contact bounce and noise, rebuilds them from the pin alone, and counts coverage. It does not drive reset or clock, and does not check any particular design.

## 2. Terms

| Term | Meaning |
| --- | --- |
| Sample | The pin value at a rising clock edge |
| N (`stable_cycles`) | Consecutive samples needed to accept a new state. N >= 3 |
| Active level | Pin value that means pressed: 1 (default) or 0 |
| State | Released or pressed, as accepted by the rule in REQ-PIN-2 |
| Rejected pulse | A run of 1 to N-1 samples opposite to the state, that then returns |

## 3. Pin rules

| ID | Requirement |
| --- | --- |
| REQ-PIN-1 | The driver changes the pin only at falling clock edges. |
| REQ-PIN-2 | The state changes on the N-th consecutive sample at the opposite level. |
| REQ-PIN-3 | A run shorter than N samples does not change the state. |
| REQ-PIN-4 | While reset is low the state is released and all run counts are zero. |
| REQ-PIN-5 | If the pin is active when reset ends, a press is reported after N samples. |

## 4. Transactions driven (`btn_item`)

| Kind | Fields | Pin activity |
| --- | --- | --- |
| `BTN_PRESS` | `bounces`, `bounce_w`, `hold`, `rel_bounces`, `gap` | Bounce, hold, bounce on release, then stay released |
| `BTN_GLITCH` | `hold` (< N), `gap` | One short active pulse |
| `BTN_IDLE` | `gap` | Stay released |

| ID | Requirement |
| --- | --- |
| REQ-DRV-1 | Each bounce pulse, high and low, lasts 1 to `bounce_w` samples, with `bounce_w` < N. |
| REQ-DRV-2 | A `BTN_PRESS` with `hold` >= N and `gap` >= N produces exactly one press and one release. |
| REQ-DRV-3 | A `BTN_GLITCH` produces no press. |
| REQ-DRV-4 | All randomness comes from `$urandom`, so a seed repeats a run. |

## 5. Events observed (`btn_event`)

| Kind | When | Fields |
| --- | --- | --- |
| `EV_PRESS` | State becomes pressed | `bounces`, `max_w`, `duration`, `cyc` |
| `EV_RELEASE` | State becomes released | same |
| `EV_NOISE` | Rejected pulses followed by N samples at the current state | `bounces`, `max_w`, `cyc` |

| ID | Requirement |
| --- | --- |
| REQ-MON-1 | The monitor uses only the pin, reset and clock. |
| REQ-MON-2 | `bounces` counts the rejected pulses since the previous event. |
| REQ-MON-3 | `max_w` is the width of the widest of those pulses. |
| REQ-MON-4 | `duration` is the number of samples since the previous state change or reset. |
| REQ-MON-5 | Every event is sent on the monitor's analysis port. |

## 6. Configuration (`btn_cfg`)

| Field | Default | Meaning |
| --- | --- | --- |
| `id` | 0 | Channel number, 0 to 7 |
| `stable_cycles` | 8 | N |
| `active_level` | 1 | Pressed pin value |
| `is_active` | 1 | 1: driver and sequencer built. 0: monitor only |
| `has_coverage` | 1 | Build the coverage component |

| ID | Requirement |
| --- | --- |
| REQ-CFG-1 | Several agents with different settings work in one testbench. |
| REQ-CFG-2 | A passive agent observes without driving. |

## 7. Out of scope

Edges not aligned to the clock (metastability), buses wider than one bit (use one agent per bit), analog effects.

## 8. Checks on the design

These are the rules `sva/btn_sva.sv` asserts on a debounced output (`level`, 1 = pressed) with L synchronizer flops (default 2).

| ID | Assertion | Rule |
| --- | --- | --- |
| REQ-CHK-1 | `a_reset_low` | Output is low during reset. |
| REQ-CHK-2 | `a_rise_after_n` | Output rises only after N active samples. |
| REQ-CHK-3 | `a_fall_after_n` | Output falls only after N inactive samples. |
| REQ-CHK-4 | `a_press_taken` | N active samples always set the output, L cycles later. |
| REQ-CHK-5 | `a_release_taken` | N inactive samples always clear it, L cycles later. |
| REQ-CHK-6 | `a_min_spacing` | Two output changes are at least N cycles apart. |
| REQ-CHK-7 | `a_not_early` | No change in the first N + L cycles after reset. |
