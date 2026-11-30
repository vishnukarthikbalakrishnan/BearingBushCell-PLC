# Test results and what they do (not) show

This page separates test categories. Counts from different categories are **not** added together.

## Summary

| # | Category | Executed | Result | Evidence | Reproduced during publication preparation? |
|---|---|---:|---|---|---|
| 1 | Native CODESYS simulation: regression cases 1–51 | 51 | 51 pass | `tests/evidence/test_results.json` | Yes, 51/51 pass, observed strings identical |
| 2 | Native CODESYS simulation: audit cases 52–127 (local IDs 1–76) | 76 | 76 pass | `tests/evidence/final_audit_tests.json` | Yes, 76/76 pass, observed strings identical, 152,076 scan frames, all invariant masks 0 |
| – | **Rows 1 + 2 = the "127 simulation tests"** | **127** | **127 pass** | `tests/evidence/acceptance_results.json` | Yes |
| 3 | Pre-fix reproduction of the exit-accounting race | 12 | 12 FAIL (before the fix), by design | `tests/evidence/audit_reproduction.json`; cases in `tests/exit_reproduction_cases.json`, fixture `tests/ExitRaceReproduction.st` | No (needs the pre-fix project, not published) |
| 4 | Static checks: compiler build | 1 build | 0 errors, 0 warnings | `tests/evidence/revision_build.log`, `finalize_project.log` | Yes, rebuild gave 0 errors, 0 warnings |
| 5 | Static checks: native export and PLCopen XML import and rebuild | 2 | pass, 0 errors/warnings | `tests/evidence/export_roundtrip.log` | No |
| 6 | Python reference-model tests | 0 | – | none exist | – |
| 7 | Communication tests | 0 | – | none exist (no fieldbus, OPC UA or Modbus) | – |
| 8 | HMI observations (manual GUI) | 8 table rows | observed as described | `tests/evidence/hmi_ui_check.md`, `screenshots/` | No (GUI observations are not repeatable by script) |
| 9 | Unexecuted scenarios | – | – | listed below | – |

Rows 3, 5 and 8 are separate evidence and are **not** part of 127. Row 4 is not a test count.

## How the 127 are made up

- **Cases 1–50** (`tests/scenarios.json`): each runs 3001 model scans of 10 ms (30 s model time), 100 scans per task call, then checks a predicate on the final state. They cover the force/depth limits (1–11), one case per fault (12–22), priority and recovery behaviour (23–29, 41–48), unit tests of single blocks (30–35, 39, 40), multi-cycle and timing (36, 37, 49, 50), controller/plant separation (38, 43).
- **Case 51**: a normal-time cycle on the demonstration instance in the 10 ms cyclic task, checked by the script (one accepted part, no fault, cycle time 6.3–7.0 s).
- **Cases 52–127** (`tests/audit_cases.json`): 30 exit-boundary cases (OK/NOK × STOP/fault/mode change × exit offset −2…+2 scans), 30 interruption cases (ten sequence states × STOP/fault/mode change), 16 others (manual workflow, load rejection, stored inspection snapshots, manual and recovery exits, repeated exit frame, uninspected exit with failed station sensor).

Consequences for how to quote the number:

- It is a count of **executed test cases** in the CODESYS simulation. 60 of the 76 audit cases are parameterised variants of two scenarios, so "127 independent scenarios" would overstate it.
- The continuous scan checks (150,050 + 152,076 = 302,126 frames) are **frames**, each evaluating several invariants. They are not 302,126 tests.
- Fixtures run accelerated model time; the results show PLC *logic* in simulation, not real-time behaviour, hardware behaviour or functional safety.

## A history point that matters

Original case 14 ("Station sensor failure symptom") passed in v1. After the continuous conservation invariant was added, it failed on the revised code until a defect in uninspected-exit accounting was corrected (`tests/evidence/regression_station_exit_gap.json`/`.log`: 50 pass, case 14 fail). The final run passes 51/51. The "51 original regression tests" therefore passed on the corrected v2 code, and case 14's stated expectation was checked more strictly in v2 than in v1. The original 51 case definitions in `scenarios.json` are unchanged.

## Verified from existing evidence versus reproduced

- **Reproduced during publication review** (2026-11-30, CODESYS V3.5 SP21 Patch 1, on copies of the native project, using the scripts in `tools/`): rebuild with 0 errors/0 warnings; regression 51/51 pass; audit 76/76 pass; every observed result string identical to the recorded evidence; scan-frame counts 150,050 and 152,076; all invariant masks `DWORD#0`; the 20 `.st` files (18 application files in `src/`, 2 test-harness files in `tests/plc/`) match the object declarations and bodies in the project. The reproduction was run with the maintainer's own tooling, not by an independent third party.
- **Verified from existing evidence only:** the pre-fix reproduction (12 fails), export/PLCopen round trips, the HMI observations and screenshots.
- **Project checksums.** The recorded evidence was produced with a native project with SHA256 `A987878BBAA868FC0BFB83D8095EE95301F749CD0146D6A80890948EA50ACCF2`. For the review, the project was cleaned, rebuilt and re-saved from a neutral directory (SHA256 `4D9D1A6B4A72DEB0AF14918A90B9E7EFD969796AFBF85A07DABD66C192DFF837`) and the same results were obtained. The native project is not part of this repository.

## Unexecuted or untested

- Real-time scheduling under load, task jitter.
- Any physical hardware, I/O mapping, sensor debounce.
- Communication (OPC UA, Modbus, fieldbus).
- Functional safety.
- Other CODESYS versions or other PCs; other HMI renderers (the overlay renderer did not accept input in the maintainer's installation).
- Every HMI button/jog. Only the actions in `tests/evidence/hmi_ui_check.md` were observed. The last label-only text update to the HMI was compiler-verified but the whole GUI was not clicked through again afterwards.
- Persistence of counters (they are volatile by design).
