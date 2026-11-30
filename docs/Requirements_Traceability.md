# Requirements traceability

IDs group the detailed user requirements into reviewable engineering contracts. Test numbers refer to Test_Specification.md; evidence indicates executed artifacts, with final results in tests/evidence/test_results.json.

| ID | Requirement | Implementation | Verification |
|---|---|---|---|
| ENV-01 | Use SP21 Patch 1 without upgrade | Project created with the CODESYS scripting interface (scripts not published); README | tests/evidence/executable_version.txt; revision_build.log |
| ENV-02 | Native create/compile/run and visualization scripting | tools/*.py | tests/evidence/revision_build.log; test_results.json |
| SEQ-01 | Availability and transport | WaitPart, Transport | 12–14 |
| SEQ-02 | Clamp feedback and press insertion | CloseClamp, ExtendPress | 1, 15–18 |
| SEQ-03 | Inspect, retract, open and sort | Inspect through Sort | 1–11, 19, 44 |
| SEQ-04 | Exit, exactly-once counters and cycle time | Rising exit event/pending token before priority; FB_ProductionStatistics | 30, 36–37, 50–51, 52–81, 120–124 |
| MOD-01 | Idle, Auto, Manual, Stopped, Faulted, Recovery | FB_AssemblySequence | 23–29, 41–49 |
| MOD-02 | Stop/reset/start priority | FB_ModeManager | 23–24, 41–42, 50 |
| MOD-03 | Manual permissives and stale jog prevention | Actuator FBs, manualArmed | 28–29, 39–40, 46 |
| MOD-04 | Controlled recovery and remaining component | RecoverPress/Clamp/Eject | 24–25, 45, 47–48 |
| SIM-01 | Independent deterministic plant and injection | FB_VirtualMachine | 12–22, 38, 43 |
| QUA-01 | Valid completed assembly and inclusive thresholds | FB_QualityInspection | 1–11, 21, 33–35 |
| QUA-02 | Latched result and OK/NOK distinction | Quality, SortOK | 2–5, 35, 44 |
| FLT-01 | Movement timeout diagnostics and contradiction | FB_FaultManager | 12–22 |
| FLT-02 | Invalid reset and no restart | Mode manager, Recovery | 24, 26–27, 42, 50 |
| TIM-01 | Deterministic timers and standard edge use | FB_TickTimer, R_TRIG, TON | 30–32, 37, 51 |
| HMI-01 | Native diagnostic/manual/testing/animated pages | CellOverview, ManualControls, FaultInjection, MachineView | Native scripting and observed GUI actions in tests/evidence/hmi_ui_check.md |
| DOC-01 | Reproduction, sources, evidence and learning | docs, learning, tests, automation | Repository review |

## Audit additions

| Contract | Implementation | Verification |
|---|---|---|
| Physical-event accounting under STOP/fault/mode change | Exit R_TRIG and productionPending; separate recovery/manual categories | 12 original failures, 12 corrected passes; global IDs 52–81 and 120–124 |
| Interruptions throughout sequence | Existing mode priority and controlled recovery | IDs 82–111: ten states × three interruptions |
| Positive manual workflow and guarded loading | LoadComponent, JogUnload, manualArmed, shared actuator permissives | IDs 112–117 plus observed HMI load/transport |
| Stored force/depth/validity alongside result | FB_QualityInspection snapshot outputs, HMI live/stored labels | IDs 118–119 and 125–126; observed live/stored distinction |
| Continuous scan invariants | tests/plc/FB_TestHarness.st and FB_AuditTests.st | Actual scan counts and invariant masks in tests/evidence/*.json and docs/TEST_RESULTS.md |
| Native interaction and schematic | Supported native renderer; Absolute movement bindings | Native GUI screenshots and input record; not inferred from compilation |
| Preservation and final hashes | v1 baseline kept outside this repository | Project checksums recorded in docs/TEST_RESULTS.md |
| Uninspected pass-through with failed station feedback | Unqualified physical exit increments Discarded before timeout/recovery | Original regression 14 plus dedicated audit local 76 / global 127; counter_consistency.json |
