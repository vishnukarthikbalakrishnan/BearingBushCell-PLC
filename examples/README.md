# Worked examples

The examples describe behaviour observed in the maintainer's native CODESYS project in the built-in simulation. That project is not published; a reconstruction would be needed to repeat them (see [docs/Reconstruction_Guide.md](../docs/Reconstruction_Guide.md), unverified). Values are hypothetical. Expected results are those recorded in `tests/evidence/` (test IDs in brackets) and in `tests/evidence/hmi_ui_check.md`.

## 1. Nominal accepted part

1. Open `CellOverview` → *AUTO selection* → *RELEASE STOP* if shown → *RESET / RECOVER*, wait for Idle.
2. Press *START* once.
3. Expected: the sequence passes WaitPart → Transport → CloseClamp → ExtendPress → Inspect → RetractPress → OpenClamp → Sort → Unload → ConfirmExit → Ready; Total = 1, OK = 1, no fault, last cycle about 6.39 s model time (test 1, 37, 51).

## 2. Rejected part (force too low)

1. Open `FaultInjection` → select *Low force* (1400 N).
2. Press *START*.
3. Expected: stored inspection force 1400 N, Accepted = 0, quality reason 3, the part goes to the NOK route, Total and NOK increase, no machine fault (tests 2, 44).
4. Select *Nominal* afterwards: the live force returns to 2000 N while the stored value stays 1400 N until the next cycle (tests 67, 68, 118–119, screenshot `hmi_live_stored_distinction.png`).

## 3. Conveyor jam, fault and recovery

1. In `FaultInjection` set *Conveyor jam*, press *START*.
2. Expected: after the 4 s transport timeout the cell enters Faulted with code 102 and all movement requests are off (test 13).
3. Clear the injected jam, then press *RESET / RECOVER*. Expected: press retracts, clamp opens, any remaining part is ejected, mode returns to Idle, and a fresh START is required (tests 24, 25, 45–48).

## 4. Manual loading and jogging

Choose *MANUAL selection* → *Manual controls*; make sure all six jog toggles are off, then press *Load component* once. Step through: conveyor on until the part is at the station, clamp close, press extend, press retract, clamp open, unload. Manual exits count in *Manual exits*, never in Total/OK/NOK (audit case 61, global ID 112).

## Things to try on your own

- Change the force limits in `ST_Config` and predict which of tests 6–11 would change before you run them.
- Trace one cycle in a CODESYS watch window and write down `Cell.State` per scan.
- Inject *Station sensor failed* and explain why Discarded becomes 1 even though no production is recorded (test 14, global ID 127).
