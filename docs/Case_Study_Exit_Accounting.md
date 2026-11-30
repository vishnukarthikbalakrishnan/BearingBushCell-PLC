# Case study: exit accounting under interruption

A production counter that loses or duplicates a part is a typical defect in sequence controllers. This page describes one that was found in this project, how it was reproduced, corrected and verified. All results quoted are recorded in `tests/evidence/`; the 12-case pre-fix reproduction is recorded, not re-run.

## Original problem

In the first version (v1), the controller counted a finished part one scan after the part had physically left the cell. When the sequence saw the exit signal in state `Unload`, it only changed state to `ConfirmExit`; the production counter was triggered inside `ConfirmExit`, on the next scan.

The virtual machine, however, increments its OK or NOK bin immediately at the exit. If a Stop, a contradictory-feedback fault or a mode change arrived in the exit scan or in the following `ConfirmExit` scan, the part was already in the bin but the count was never made.

## Why Stop, fault or mode change mattered

Mode arbitration runs at the top of `FB_AssemblySequence`, before the state `CASE`, and the automatic sequence only executes while the mode is Automatic. A Stop, a fault (symptom 108) or a mode-selection change therefore moved the mode away from Automatic before the `Unload` or `ConfirmExit` branch could act. The branch that set the completion flag never ran, so the part left the cell and was not counted.

## Role of scan order

`PLC_PRG` runs the plant first and the controller second, in the same scan. The exit pulse produced by the plant in scan N is therefore visible to the controller in scan N, but a state change made in scan N only takes effect in scan N+1. Counting in the next state put the accounting decision one scan behind the physical event, and an operator or fault event in that one-scan window could win.

## Correction

The current code in `src/FB_AssemblySequence.st` commits the physical event first, before any operator, fault or mode priority is processed:

- The exit signal is edge-detected (`R_TRIG`), so a signal that stays high for more than one scan cannot count twice.
- A `productionPending` token is set when an automatic cycle starts. On the rising exit edge, if the token is set, the inspection result exists, the state is `Unload` and the cell is empty, the part is counted and the token is cleared in the same scan.
- `ConfirmExit` now only does clean-up.
- Exits that are not a normal production exit are classified at the same boundary and counted in separate categories: a recovery exit as discarded, a manual exit as manual exits, and an exit of an uninspected part as discarded.
- A disturbance that arrives before the physical exit still interrupts the cycle; recovery then discards the part, as expected.

## Verification

| Evidence | Result |
|---|---|
| `tests/evidence/audit_reproduction.json` (12 cases: OK/NOK × Stop, fault, mode change × exit scan or `ConfirmExit` scan) | All 12 **failed** on the v1 behaviour. Every case observed one entry in a virtual bin and zero production. |
| The same 12 cases after the correction | Passed (recorded in the original working evidence, not published here) |
| Audit cases 52–81 (30 parameterised timing variants, `tests/audit_cases.json`) | All passed. Disturbance two and one scans before the exit gives zero production and one discarded part; disturbance on the exit scan or later gives one counted part, once. |
| Per-scan invariants, 152,076 frames in the audit suite and 150,050 in the regression suite | Failure masks all zero. Rules: Total = OK + NOK; plant OK bin = OK count; plant NOK bin = NOK + discarded + manual exits. |

The invariants also exposed a second gap during final regression: original case 14 (failed station sensor) let an uninspected part reach the NOK bin before the transport timeout without a matching count. The failing run is recorded in `tests/evidence/regression_station_exit_gap.json`; after correction case 14 and the new case 127 pass (see [Audit_Revision.md](Audit_Revision.md)).

## What this demonstrates

- Reasoning about event boundaries and execution order in a cyclic program, not only about steady states.
- Counting a physical event at one place, on its edge, with a token, instead of inferring it from a later state.
- Using an invariant checked in every scan as the test oracle, which found a defect that final-state checks had missed.
- Reproducing a defect with failing evidence before correcting it.

It does not demonstrate behaviour on real equipment: the exit event, the bins and the timing come from the simulated plant model.
