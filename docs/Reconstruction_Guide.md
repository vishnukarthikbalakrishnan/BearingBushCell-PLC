# Reconstruction guide (UNVERIFIED)

> **Status: unverified.** The native CODESYS project is not published. This outline describes how the application could be rebuilt from the published Structured Text. It has **not** been carried out in a clean environment, so it may contain gaps. Cloning the repository does not give an executable application.

## 1. Environment

- CODESYS Development System V3.5 SP21 Patch 1 (3.5.21.10), with the Visualization package (version 4.7 was used). The original project retained a compiler compatibility setting of 3.5.19.40 (taken from the maintainer's working notes, not re-checked); a new project can use the default.
- Standard (blank) project with a **CODESYS Control Win V3** device (device type 4096, version 3.5.21.10), named `EducationalSimulation`, in **simulation mode**. A PLC logic application named `Application` below it.
- No physical controller, gateway scan or download to hardware is involved.

## 2. Libraries

The ST code uses only IEC standard functions and the `Standard` library function blocks `TON` and `R_TRIG`. The standard template adds this library and the device and visualization libraries automatically. No other explicit library is known to be required. The enumerations carry `{attribute 'to_string'}`, which `TO_STRING` in `PLC_PRG` relies on.

## 3. Importing the sources

Each file in `src/` has the object declaration, then a line `// @implementation`, then the body. Create one object per file and paste the two parts into the declaration and implementation editors. Object kinds:

| Kind | Files |
|---|---|
| Enumerations (DUT) | `E_Mode`, `E_State` |
| Structures (DUT) | `ST_Commands`, `ST_Config`, `ST_HMI`, `ST_Injection`, `ST_Sensors` |
| Function blocks | `FB_TickTimer`, `FB_ModeManager`, `FB_FaultManager`, `FB_QualityInspection`, `FB_ProductionStatistics`, `FB_ClampController`, `FB_ConveyorController`, `FB_PressController`, `FB_VirtualMachine`, `FB_AssemblySequence` |
| Program | `PLC_PRG` |

The two test-harness function blocks are in `tests/plc/`: `FB_TestHarness` and `FB_AuditTests`. `PLC_PRG` declares instances of both, so either import them too, or remove those two instances and their calls, which changes `PLC_PRG` from the published version.

## 4. Program instances and task

`PLC_PRG` contains the instances `Machine : FB_VirtualMachine`, `Cell : FB_AssemblySequence`, `HMI : ST_HMI`, `Injection : ST_Injection`, `Config : ST_Config`, and, for the tests, `Tests`, `Audit`, `RunTests`, `RunAudit`. Create a cyclic task `MainTask` with an interval of **10 ms** that calls `PLC_PRG`. The 10 ms is also hard-coded as `ScanTime := T#10ms` in the calls inside `PLC_PRG`, so the model time per call and the task interval must agree for the cycle to run in real time (about 6.4 s per cycle).

## 5. Execution order

Inside `PLC_PRG` each scan: (1) `Machine` runs with `Cell.Cmd` from the previous scan; (2) `Cell` runs with `Machine.Sensors`; (3) the one-shot HMI inputs `Start`, `Reset` and `LoadComponent` are cleared; (4) labels and heartbeat; (5) tests if requested. Keep this order; the tests depend on it. See [Architecture.md](Architecture.md).

## 6. HMI (manual reconstruction)

The visualization pages are not published; only screenshots and the HMI observations in `tests/evidence/hmi_ui_check.md`. Four pages would have to be built by hand: `CellOverview`, `FaultInjection`, `MachineView`, `ManualControls`. The variables to bind are the fields of `PLC_PRG.HMI` (operator inputs), `PLC_PRG.Injection` (fault injection and force/depth values), `PLC_PRG.Cell` (mode, state, fault, quality, statistics) and `PLC_PRG.Machine` (sensors, bin counts, display offsets `ComponentX/Y`, `ClampOffset`, `PressOffset`). Which element is bound to which variable is not documented beyond the screenshots, and must be chosen by the person rebuilding. The original project had the Visualization Manager option *Support client animations and overlay of native elements* switched off because input did not work with it on.

## 7. Checks to run after reconstruction

1. Rebuild: expect 0 errors and 0 warnings. If there are differences, record them.
2. Login to the simulation, start, set `PLC_PRG.HMI.Start` once: one cycle with total 1 and OK 1 and cycle time about 6.39 s model time.
3. Set `PLC_PRG.RunTests` and compare results with `tests/evidence/test_results.json`; set `PLC_PRG.RunAudit` and compare with `tests/evidence/final_audit_tests.json`. The scripts in `tools/` automate this and expect the project at `codesys/BearingBushCell.project`.

Until someone has done these steps in a clean environment, the reconstruction remains unverified.
