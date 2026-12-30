# Verification plan

## Design under test

`example/rtl/debouncer.sv`: two synchronizer flops and a counter. `btn_out` takes the new value after STABLE consecutive synchronized samples and is low in reset. Chipyatra's `debouncer.v` behaves the same way with STABLE = 2^CNT_WIDTH.

## Environment

Channel 0 is active-high and channel 1 active-low (the pin is inverted before the design). Each has an active agent and a scoreboard that predicts every output change and its cycle. A third, passive agent watches channel 0 and must count the same events.

## Tests

| Test | Stimulus |
| --- | --- |
| `fields_test` | Directed, with hand-calculated event details |
| `press_test` | Clean presses |
| `bounce_test` | Press and release bounce pairings |
| `boundary_test` | N-1, N, N+1 |
| `noise_test` | Glitch bursts |
| `random_test` | Random mix |
| `reset_test` | Random mix with 25 resets at random times |

## Traceability

| Requirement | Verified by |
| --- | --- |
| REQ-PIN-1 | By construction: the driver uses `negedge` only |
| REQ-PIN-2 | Scoreboard timing; `boundary_test` |
| REQ-PIN-3 | `noise_test`, `boundary_test` |
| REQ-PIN-4 | `reset_test`, scoreboard reset check |
| REQ-PIN-5 | `reset_test` (no directed case) |
| REQ-DRV-1 | By construction in the sequences (no separate check) |
| REQ-DRV-2 | Intended against observed presses, and releases against presses, in all tests except `reset_test` |
| REQ-DRV-3 | `noise_test`: any press fails the count check |
| REQ-DRV-4 | By construction; `SEED` plusarg |
| REQ-MON-1 | By construction |
| REQ-MON-2, 3, 4 | `fields_test` |
| REQ-MON-5 | Scoreboard count check |
| REQ-CFG-1 | Two channels with opposite polarity |
| REQ-CFG-2 | Passive agent count comparison |
| REQ-CHK-1 to 7 | `sva/btn_sva.sv`, `make sva` |

## Functional coverage (39 bins per channel)

Event kind (3), bounces before press and before release (4 each: 0, 1, 2-3, 4+), gap before press (3), hold length (3: up to N+1, up to 2N, longer), widest rejected pulse (3: 1, middle, N-1), noise burst size (3), press bounce x release bounce (16).

Not covered by a bin: reset arriving while pressed or bouncing. `reset_test` exercises it at random, but nothing proves each case happened. Adding those bins is a good first exercise.

## Exit criteria

All tests pass, every coverage bin hit, no assertion failures, every planted bug caught, 100 seeds pass (`make regress`).
