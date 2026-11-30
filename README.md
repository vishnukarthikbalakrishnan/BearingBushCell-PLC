# BearingBushCell-PLC

IEC 61131-3 Structured Text controller for a **simulated** bearing-bush assembly and inspection cell: transport, clamping, pressing, force/depth inspection, OK/NOK sorting. It runs in the CODESYS simulation together with a separate virtual machine model, and ships with a PLC-resident test suite.

> **Scope.** Educational simulation. No physical equipment, no hardware I/O, no communication interface, no physical validation. Force and depth are **simulated values, not measurements**. Interlocks and Stop are ordinary application logic, **not certified safety functions**. The native CODESYS project is **not included**, and rebuilding the application from the published sources has **not been tested**.

![Machine view during unloading: accepted part moving to the OK bin, stored force 2000 N, depth 10 mm, production total 2](screenshots/hmi_machine_ok_route.png)

*MachineView in the CODESYS simulation: an accepted part moves toward the OK bin while the stored inspection values (2000 N, 10.000 mm) and counters are shown. The schematic is driven by model timers and is illustrative.*

## Project highlights

| | |
|---|---|
| Platform | CODESYS V3.5 SP21 Patch 1 (3.5.21.10), built-in simulation device |
| Language | IEC 61131-3 Structured Text, 18 application source files |
| Tests | **127 of 127** recorded automated simulation test cases passed (PLC-resident, 51 regression + 76 audit) |
| Compilation | 0 errors, 0 warnings (recorded; re-run during publication review) |
| Operation | Automatic cycle, manual mode with guarded load/jog/unload, Stop, Reset and recovery |
| Faults | 11 injectable fault types, diagnostic codes 101–109, first-fault latching, stepwise recovery |
| Architecture | Controller and virtual machine model are separate; the controller only sees sensor signals |
| Quality and statistics | Inclusive force/depth limits, latched OK/NOK result, stored inspection snapshot, counters with conservation checks |

**Kurzfassung (DE):** Simulierte Lagerbuchsen-Montage- und Prüfzelle (Transport, Spannen, Einpressen, Kraft-/Wegprüfung, OK/NIO-Sortierung) als IEC-61131-3-Programm in Structured Text für CODESYS. Steuerung und virtuelles Maschinenmodell sind getrennt. Enthalten sind Betriebsarten Automatik/Hand, simuliertes Stoppen (kein Not-Halt), Störungserkennung mit Wiederanlauf, CODESYS-Visualisierung und 127 in der CODESYS-Simulation ausgeführte Testfälle. Keine reale Anlage, keine Inbetriebnahme, keine zertifizierte Sicherheitsfunktion. Das native CODESYS-Projekt ist nicht enthalten.

## Engineering competencies demonstrated

- Structuring a station controller as function blocks with clear responsibilities, in Structured Text.
- Scan-cycle reasoning: execution order, one-scan command latency, edge detection, deterministic model time.
- Operating modes with explicit priorities; actuator interlocks that apply in every mode.
- Feedback supervision with timeouts, fault diagnosis and controlled recovery.
- Simulation-based testing: a separate plant model, fault injection, boundary-value and timing-variant tests, per-scan invariants.
- Finding and correcting a timing-related accounting defect with reproducible evidence: see the [case study](docs/Case_Study_Exit_Accounting.md).

Not demonstrated: physical commissioning, fieldbus or OPC UA communication, hardware I/O, functional safety, Siemens or Beckhoff tooling.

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

`PLC_PRG` calls the plant first, using the commands computed in the previous scan, then the controller with the new sensor snapshot. Model time advances by a fixed 10 ms per call. Details: [docs/Architecture.md](docs/Architecture.md).

## Operating sequence

One Start edge requests one cycle; holding Start does not repeat production.

```mermaid
stateDiagram-v2
  [*] --> Ready
  Ready --> WaitPart: Start edge, permissives met
  WaitPart --> Transport: component available
  Transport --> CloseClamp: part at station
  CloseClamp --> ExtendPress: clamp closed
  ExtendPress --> Inspect: press extended
  Inspect --> RetractPress: valid sample, result latched
  RetractPress --> OpenClamp: press home
  OpenClamp --> Sort: clamp open
  Sort --> Unload: route selected
  Unload --> ConfirmExit: exit detected
  ConfirmExit --> Ready: cleanup, Idle
  state Recovery {
    [*] --> RecoverPress
    RecoverPress --> RecoverClamp: press home
    RecoverClamp --> RecoverEject: clamp open
    RecoverEject --> [*]: cell empty
  }
```

Modes: Idle, Automatic, Manual, Stopped, Faulted, Recovery. Priority: contradictory feedback > Stop > mode change > Reset > Start. Stopped and Faulted need a Reset edge, which starts Recovery; recovery never restarts a cycle. See [docs/State_Machine.md](docs/State_Machine.md), [docs/Functional_Specification.md](docs/Functional_Specification.md), [docs/IO_Assignment.md](docs/IO_Assignment.md) and [docs/Fault_Catalogue.md](docs/Fault_Catalogue.md).

## Verified test results

**127 automated test cases** (51 regression + 76 audit, no overlap) were executed as PLC code in the CODESYS simulation and all passed. 127 is a count of test cases, not of independent scenarios: 60 are timing variants of two scenarios, and 8 are block-level unit tests.

| Kind | Count | IDs |
|---|---:|---|
| Block-level unit tests | 8 | 30–35, 39, 40 |
| System-level regression scenarios | 43 | 1–29, 36–38, 41–51 |
| Parameterised timing variants | 60 | 52–111 |
| Other audit scenarios | 16 | 112–127 |

| Evidence status | |
|---|---|
| Recorded in the original run | All 127 results with expected and observed values: [tests/evidence/](tests/evidence/) |
| Re-run during publication review (not by an independent party) | Rebuild without errors or warnings, all 127 cases passed with identical observed results |
| Recorded only, not re-run | HMI observations, export round trips, the 12-case pre-fix reproduction |
| Not tested | Communication, hardware, real-time jitter, functional safety |

Details and sources: [docs/TEST_RESULTS.md](docs/TEST_RESULTS.md), [tests/Test_Specification.md](tests/Test_Specification.md), [docs/Requirements_Traceability.md](docs/Requirements_Traceability.md).

## Screenshots

| | | |
|---|---|---|
| ![Press extended](screenshots/hmi_machine_press.png) | ![Live and stored values](screenshots/hmi_live_stored_distinction.png) | ![Manual controls](screenshots/hmi_manual_loaded.png) |
| Press extended during a cycle | Live versus stored force | Manual load of a component |

All images show the CODESYS IDE with the simulation running; more in [screenshots/](screenshots/). HMI observations: [tests/evidence/hmi_ui_check.md](tests/evidence/hmi_ui_check.md).

## Known limitations

- Simulation only: no hardware I/O, no commissioning, no physical validation, no communication interface.
- Force and displacement (depth) are constants injected per test or demo, not derived from the press movement.
- Interlocks and Stop are application logic, not certified. There is no emergency-stop or functional-safety implementation.
- Fixed logical scan time; no inertia, debounce, jitter or wear; sorting is an ideal digital route.
- The test harness sits in the same CODESYS application as the controller; most tests check the final state of a fixture.
- Counters are volatile; one Start gives one cycle.
- Only CODESYS V3.5 SP21 Patch 1 was used. GUI behaviour was observed on one PC with one renderer setting.

Full list: [docs/Known_Limitations.md](docs/Known_Limitations.md).

## Reproduction

Cloning this repository does **not** give an executable application. The native project is not published. The Structured Text sources are in `src/`; a step-by-step reconstruction outline is in [docs/Reconstruction_Guide.md](docs/Reconstruction_Guide.md) and is **unverified**.

## Repository layout

```
src/          18 application sources (controller, plant model, data types)
tests/        scenario definitions, 2 PLC test-harness sources (tests/plc), recorded results
docs/         documentation index: docs/README.md
screenshots/  HMI observations
examples/     demonstration examples
tools/        CODESYS scripting-engine helpers used to compile and run the tests
```

## Third-party notices

CODESYS is a product and trademark of CODESYS GmbH. This repository is independent of CODESYS GmbH and contains no CODESYS software, libraries or project files. The program references CODESYS standard libraries and the Control Win V3 simulation device by name. No licence file is included; all rights are reserved by the project maintainer.

## Project maintainer

Vishnu Karthik – M.Sc. Intelligent Manufacturing, TU Clausthal.
