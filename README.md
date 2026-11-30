# BearingBushCell-PLC

A CODESYS Structured Text (IEC 61131-3) controller for a **simulated** bearing-bush assembly and inspection cell, together with an independent virtual machine model, a CODESYS HMI and a PLC-resident test suite. The native CODESYS project is not published; the Structured Text sources, test definitions and recorded results are.

> **Scope and status.** Independent educational simulation. **The native CODESYS project is not included, and rebuilding the application from the published source files has not been tested.** Never connected to physical equipment; no hardware I/O; no communication interface; no physical validation; no certified safety function. All process values are hypothetical, and **force and depth are simulated values, not measurements**.

**Contents:** [Objective](#engineering-objective) · [Architecture](#architecture) · [Sequence and modes](#operating-sequence) · [I/O](#simulated-io) · [Reproduction](#reproduction) · [Functionality](#implemented-functionality) · [Test results](#verified-test-results) · [Limitations](#known-limitations) · [Third-party notices](#third-party-notices)

**Kurzfassung (DE):** Simulierte Lagerbuchsen-Montage- und Prüfzelle (Transport, Spannen, Einpressen, Kraft-/Wegprüfung, OK/NIO-Sortierung) als IEC-61131-3-Programm in Structured Text für CODESYS. Steuerung und virtuelles Maschinenmodell sind getrennt. Enthalten sind Betriebsarten Automatik/Hand, simuliertes Stoppen (kein Not-Halt), Störungserkennung mit Wiederanlauf, CODESYS-Visualisierung und 127 in der CODESYS-Simulation ausgeführte Testfälle. Keine reale Anlage, keine Inbetriebnahme, keine zertifizierte Sicherheitsfunktion.

## Engineering objective

Practise the structure of a small station controller: a sequence with feedback supervision and timeouts, operating modes with defined priorities, actuator interlocks, fault diagnosis with controlled recovery, an accept/reject decision from force and depth limits, and production counters that stay consistent under interruptions. The controller is tested against a separate plant model so that it cannot "invent" its own feedback.

## Architecture

```mermaid
flowchart LR
  HMI[Native HMI<br/>ST_HMI] --> C[FB_AssemblySequence]
  C --> MM[FB_ModeManager]
  C --> Q[FB_QualityInspection]
  C --> F[FB_FaultManager]
  C --> P[FB_ProductionStatistics]
  C --> A[Conveyor / Clamp / Press<br/>interlock blocks]
  A --> CMD[ST_Commands]
  CMD --> VM[FB_VirtualMachine<br/>plant model]
  INJ[Fault injection<br/>ST_Injection] --> VM
  VM --> SEN[ST_Sensors]
  SEN --> C
```

| Part | Files | Role |
|---|---|---|
| Controller | `src/FB_AssemblySequence.st` and the mode, fault, quality, statistics and actuator blocks | Sequence, modes, interlocks, faults, quality, counters |
| Plant model | `src/FB_VirtualMachine.st`, `src/FB_TickTimer.st` | Conveyor, clamp, press and component movement from commands, timers and injected faults |
| Top level | `src/PLC_PRG.st` | Calls plant (with the previous scan's commands), then controller; heartbeat; test triggers |
| Data types | `src/ST_*.dut.st`, `src/E_*.dut.st` | Commands, sensors, HMI, configuration, fault injection, modes, states |
| Tests inside the PLC | `tests/plc/FB_TestHarness.st`, `tests/plc/FB_AuditTests.st` | Run the real function blocks in the CODESYS simulation |

Scan order: `PLC_PRG` calls the plant first, using the commands computed in the previous scan, and then the controller with the new sensor snapshot. Controller inputs therefore never depend on commands computed later in the same scan. Model time advances by a fixed `ScanTime` (10 ms) per call, not by the wall clock; see [docs/Architecture.md](docs/Architecture.md).

## Operating sequence

One Start edge requests one cycle. Holding Start does not repeat production.

```mermaid
stateDiagram-v2
  [*] --> Ready
  Ready --> WaitPart: Start edge, press home, clamp open, cell empty, no fault
  WaitPart --> Transport: component available
  Transport --> CloseClamp: part at station
  CloseClamp --> ExtendPress: clamp closed feedback
  ExtendPress --> Inspect: press extended feedback
  Inspect --> RetractPress: valid sample, result latched OK or NOK
  RetractPress --> OpenClamp: press home
  OpenClamp --> Sort: clamp open
  Sort --> Unload: route selected
  Unload --> ConfirmExit: exit detected
  ConfirmExit --> Ready: cleanup, return to Idle
  state Recovery {
    [*] --> RecoverPress
    RecoverPress --> RecoverClamp: press home
    RecoverClamp --> RecoverEject: clamp open
    RecoverEject --> [*]: cell empty
  }
```

Operating modes (`E_Mode`): Idle, Automatic, Manual, Stopped, Faulted, Recovery.

- **Priority:** contradictory sensor feedback (Faulted) > Stop > mode change > Reset > Start. Edges are sampled even while Stop suppresses them, so a held Start cannot restart the cell later.
- **Stopped / Faulted** remove all movement requests. Leaving them requires a Reset edge, which starts Recovery (press home, clamp open, eject remaining part to the reject route). Recovery never restarts a cycle.
- **Manual** allows jogging through the same actuator interlocks, a guarded one-shot "load component", and a separate "unload". Manual exits are counted separately from production.
- **Faults** are detected symptoms (codes 101–109, see [docs/Fault_Catalogue.md](docs/Fault_Catalogue.md)); the first symptom is latched until recovery succeeds.

## Simulated I/O

No physical addresses exist. The structures below connect controller and plant in memory only. Full table: [docs/IO_Assignment.md](docs/IO_Assignment.md).

| Signal | Direction (controller view) | Type | Meaning |
|---|---|---|---|
| Feed | output | BOOL | Request one component at the inlet |
| Conveyor | output | BOOL | Transport / eject (needs press home and clamp open) |
| ClampClose / ClampOpen | output | BOOL | Mutually exclusive clamp directions |
| PressExtend / PressRetract | output | BOOL | Mutually exclusive press directions |
| SortOK | output | BOOL | TRUE routes the part to the OK bin, FALSE to NOK |
| Available, AtStation, PartPresent | input | BOOL | Inlet, station and presence sensing |
| ExitDetected | input | BOOL | One-scan exit pulse |
| ClampClosed / ClampOpen | input | BOOL | Clamp position feedback |
| PressHome / PressExtended | input | BOOL | Press position feedback |
| MeasurementValid | input | BOOL | Sample valid (press extended, no injected fault) |
| ForceN, DepthMm | input | REAL | Simulated force [N] and insertion depth [mm] |

Hypothetical inspection limits: force 1500–2500 N, depth 9.8–10.2 mm (inclusive).

## Software requirements

- To run the program: CODESYS Development System **V3.5 SP21 Patch 1 (3.5.21.10)** with the Control Win V3 simulation device and Visualization 4.7, and a native project containing the sources in `src/`. The maintainer's project was built and tested with this version only.
- Not required: PLC hardware, runtime licence, Python or Node.js on the desktop. The `.py` files in `tools/` run inside CODESYS' own scripting engine.

## Reproduction

The native CODESYS project is not part of this repository. What is published:

- `src/` – the application's Structured Text declarations and bodies. Each file holds the declaration, then `// @implementation`, then the body, as exported from the project objects.
- `tests/plc/` – the PLC-resident test harness; `tests/*.json` – scenario definitions with expected results.
- `tests/evidence/` – recorded results (expected and observed per case), build logs, HMI observations.
- `tools/` – the scripts used to compile the project and run both test suites in the CODESYS scripting engine, headless, on the simulation device. They expect a native project at `codesys/BearingBushCell.project`, which you would have to recreate from `src/`; this path has not been tested.
- [docs/Demonstration.md](docs/Demonstration.md) and [examples/README.md](examples/README.md) describe the automatic, NOK, manual, stop and fault-recovery behaviour as seen in the CODESYS simulation.

The saved HMI setting *Support client animations and overlay of native elements* was disabled in the maintainer's project because button input did not work with it enabled on the maintainer's installation; the cause was not diagnosed ([tests/evidence/hmi_ui_check.md](tests/evidence/hmi_ui_check.md)).

## Implemented functionality

- Sequential control with feedback supervision and per-step timeouts.
- Idle / Automatic / Manual / Stopped / Faulted / Recovery modes with defined priorities.
- Interlocks: conveyor needs press home and clamp open; clamp needs press home and conveyor off (closing also needs a part at the station); press extension needs clamp closed, part present and conveyor off; opposing requests inhibit both directions.
- Edge detection (`R_TRIG`) for Start, Reset, load request and exit event; a fixed-step software timer for deterministic model time; a standard `TON` for the heartbeat.
- Fault codes 101–109 with first-fault latching and stepwise recovery.
- Force/depth inspection with inclusive limits, a latched OK/NOK result and a stored snapshot of the inspected values.
- Counters: total, OK, NOK, discarded, manual exits, last and average cycle time, with conservation rules checked every scan in the tests.
- Plant model independent of the controller, with injectable faults (blocked movements, failed sensors, contradiction, invalid measurement, missing part, force/depth values).
- Native CODESYS visualization: overview, manual controls, fault injection, and a simple machine schematic driven by model timers (illustrative, not a physical position sensor).

## Verified test results

Details and sources: [docs/TEST_RESULTS.md](docs/TEST_RESULTS.md). Counts of different kinds are listed separately and are not added up beyond the first row.

**127 automated test cases** (51 regression + 76 audit, no overlap), all passed in the CODESYS simulation. They run as PLC code in the CODESYS simulation runtime and check the controller against the simulated plant.

| Kind of case within the 127 | Count | IDs | Meaning |
|---|---:|---|---|
| Block-level unit tests | 8 | 30–35, 39, 40 | Single blocks (statistics, timer, quality, clamp, press) in a fixture |
| System-level regression scenarios | 43 | 1–29, 36–38, 41–51 | Limits, faults, priorities, recovery, counting, one normal-time cycle (51) |
| Parameterised timing variants | 60 | 52–111 | Exit-boundary timing (OK/NOK × Stop/fault/mode change × offsets −2…+2 scans) and interruption in each of ten states |
| Other audit scenarios | 16 | 112–127 | Manual workflow, stored inspection snapshot, manual and recovery exits, uninspected exit |

Because 60 cases are variants of two scenarios, 127 is a count of test cases, not of independent scenarios.

| Evidence status | Items |
|---|---|
| **Re-run during publication review** (second CODESYS session on copies of the native project) | Rebuild: 0 errors, 0 warnings. All 127 cases pass with observed results identical to the recorded ones. 150,050 + 152,076 scan frames checked; all invariant masks zero. The 20 `.st` files equal the objects in the native project. |
| **Recorded in the original run only, not reproduced** | The 12-case pre-fix reproduction (12 failures by design), native-export and PLCopen round trips, and the HMI observations below |
| **HMI observations (manual, not reproduced)** | 8 GUI actions on one PC with the native renderer (navigation, START, load, conveyor toggle, live/stored values), documented with screenshots in [tests/evidence/hmi_ui_check.md](tests/evidence/hmi_ui_check.md). Not a test count; not every button was exercised |
| **Not tested** | Communication (no OPC UA/Modbus/fieldbus exists), Python reference model (none exists), physical hardware, real-time jitter, functional safety |

The scan-frame figure counts frames, each evaluating several invariants, not assertions. The simulated plant is part of this project, so the tests show logic consistency with that model, not behaviour on a machine.

## Screenshots

| | |
|---|---|
| ![Overview with stored and live measurements](screenshots/hmi_live_stored_distinction.png) | ![Machine schematic after a cycle](screenshots/hmi_machine_completed.png) |
| Overview: live force versus stored inspection value | Machine schematic after one accepted part |

More images: [`screenshots/`](screenshots/). They show the CODESYS IDE with the simulation running.

## Known limitations

- Simulation only. No hardware I/O, no commissioning, no physical validation, no communication. The interlocks and the Stop function are ordinary application logic: they are **not safety functions, not certified** (no IEC 61508/ISO 13849 claim), and "Stop" is not an emergency-stop circuit.
- Force and displacement (depth) are constants injected per test or demo, not derived from the press movement; there is no force-displacement curve and no sensor model. The inspection logic (limits, latch, routing) is implemented; the "measurements" are simulated.
- Fixed logical scan time; delayed real scans are not reflected. No inertia, sensor debounce, jitter or wear. A resumed partial movement restarts its full delay.
- Sorting is an ideal digital route without a sorter actuator or bin sensor.
- Counters are volatile. One Start gives one cycle.
- The test code lives in the same CODESYS application as the controller (`PLC_PRG.RunTests` / `RunAudit`); a production project would separate them.
- Many tests assert the final state of a fixture; only the added scan invariants are evaluated continuously.
- GUI behaviour was observed on one PC with the native renderer only.
- `src/PLC_PRG.st` contains a garbled comment (`scan'startEdge`); it has no functional effect. It is kept as exported so that the sources match the native project.
- Only CODESYS V3.5 SP21 Patch 1 was used. Other versions are untested. Compiling the project on another machine was not tested.

More detail: [docs/Known_Limitations.md](docs/Known_Limitations.md), [docs/Audit_Revision.md](docs/Audit_Revision.md).

## Possible future work

- Derive force and displacement from the press movement and apply limits to the force-displacement curve.
- Move the test harness out of the application, e.g. into a separate test project or library.
- Run the controller as a CODESYS Control runtime on a soft PLC with a simulated fieldbus or OPC UA link to the model.
- Persistent production data and an alarm journal.
- Hardware-oriented I/O mapping and a documented risk assessment before any physical use.

## Repository layout

```
src/          Structured Text sources (controller, plant model, data types)
tests/        scenario definitions, PLC test harness sources, recorded results
docs/         architecture, specification, fault catalogue, audit notes, test results
screenshots/  HMI observations (CODESYS IDE, simulation running)
examples/     worked demonstration examples
tools/        CODESYS scripting-engine helpers used to compile and run the tests
```

## Third-party notices

CODESYS is a product and trademark of CODESYS GmbH. This repository is independent of CODESYS GmbH and contains no CODESYS software, libraries or project files. The program references CODESYS standard libraries and the Control Win V3 simulation device by name. No licence file is included; all rights are reserved by the project maintainer.

## Project maintainer

Vishnu Karthik – M.Sc. Intelligent Manufacturing, TU Clausthal.
