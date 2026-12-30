# Using this as a template for another UVC

## Steps

1. Write the specification first, with a numbered ID on every requirement.
2. Copy the folder and rename `btn` to your prefix.
3. Replace, in this order: interface, item and event, monitor, driver, sequences, coverage, agent.
4. Write a small example design and a scoreboard that predicts it.
5. Write assertions from the specification.
6. Add a directed test with expected values you worked out by hand.
7. Plant bugs. A test that has never failed has not been shown to work.
8. Fill in the traceability table and say what is not verified.

## Rules that keep code working on IVL_UVM

These were found with the Icarus and IVL_UVM versions listed in the README; newer releases may lift some.

| Instead of | Do this |
| --- | --- |
| `randomize()` and constraints | `$urandom_range` in the sequence |
| `covergroup` | Counter array and a report script |
| `` `uvm_do `` | `create`, `start_item`, assign, `finish_item` |
| Arrays or queues inside a class | Package-level array indexed by an id |
| `a.b.c` through handles | Copy to a local handle first |
| `$value$plusargs` into a class member | Read into a local variable |
| `assert property` in the Icarus run | Record pins, replay in Verilator |

## Checklist before you submit

- [ ] Active and passive mode
- [ ] Two or more instances in one testbench
- [ ] `make sim`, `make sva`, `make mutants` pass from a clean clone
- [ ] Every assertion seen to fail at least once
- [ ] README states measured results and limits
- [ ] Your name in the README

## Grading suggestion

| Item | Marks |
| --- | --- |
| Specification with IDs | 20 |
| UVC (driver, monitor, sequences, agent) | 30 |
| Coverage and assertions | 20 |
| Planted-bug test | 20 |
| Documentation | 10 |
