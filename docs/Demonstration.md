# Native simulation walkthrough

This walkthrough describes behaviour observed in the maintainer's native CODESYS project (CODESYS V3.5 SP21 Patch 1, built-in simulation), which is not published. It assumes that project, or a reconstruction of it (see [Reconstruction_Guide.md](Reconstruction_Guide.md), unverified). Debug → Start runs the PLC; open CellOverview.

## Automatic and animated demonstration

Click AUTO selection, RELEASE STOP if needed, then RESET / RECOVER and wait for Idle. Click Machine schematic and START once. Watch PART move from inlet to station, the clamp blocks close, RAM descend/retract, the clamp reopen, and PART travel toward OK. Production and OK bin increase once. At nominal 2000 N/10 mm the logical cycle is approximately 6.39 s. Overview retains all prior diagnostic commands, sensors, alarm and statistics, with stored inspection values added.

For NOK, open Fault injection → Low force → Overview/Machine schematic → START. The latched stored sample is 1400 N; the part takes the NOK route and Total/NOK increase without a machine fault. After the cycle choose Nominal: live force becomes 2000 N while the stored force and rejection result remain from inspection until the next cycle clears/evaluates quality.

## Complete positive manual workflow

From an empty Idle cell choose MANUAL selection → Manual controls. Ensure all six toggles are OFF; this arms manual movement. Click Load component once. It is accepted only in Manual with an empty cell, press home, clamp open and all jogs released.

1. Conveyor ON: wait for component at station, then Conveyor OFF.
2. Clamp close ON: wait for closed feedback, then OFF.
3. Press extend ON: wait for extended feedback, then OFF.
4. Press retract ON: wait for home feedback, then OFF.
5. Clamp open ON: wait for open feedback, then OFF.
6. Unload ON: wait until part absent and NOK bin increases, then OFF.

ManualExited increases once; automatic Total/OK/NOK stay unchanged. Use Machine schematic between steps if desired. Opposing commands and missing process permissives inhibit outputs. Load requests in Auto/Stopped or with a part present are rejected. Toggles are maintained requests, so turn each OFF before requesting its opposite.

## STOP and fault recovery

During a cycle press STOP. Movement requests turn off. RELEASE STOP then RESET / RECOVER retracts the press, opens the clamp and ejects any remaining component to NOK/Discarded; it does not count production or restart automatically. If the physical exit already occurred, production was already committed exactly once and recovery does not discard a nonexistent part.

For a timeout example, set ConveyorJam on FaultInjection, start Auto and wait for alarm 102. Clear ConveyorJam before RESET / RECOVER. Wait for Idle and issue a fresh START. Restore Nominal measurement settings afterward.

## Automated validation

Close the project before running Run-Codesys.ps1 validate and run_audit_tests. These stop and log out afterward. Read JSON expected/observed records and scan traces. The operator workflow is supplemental to deterministic automated coverage.
