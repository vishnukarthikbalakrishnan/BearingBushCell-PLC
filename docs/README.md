# Documentation index

Suggested reading order, from overview to detail.

## 1. Overview and design

| Document | Content |
|---|---|
| [Functional_Specification.md](Functional_Specification.md) | Operating contract, modes, priorities, hypothetical process values, statistics |
| [Architecture.md](Architecture.md) | Block diagram, scan order, timing model |
| [State_Machine.md](State_Machine.md) | Sequence and recovery states |

## 2. Interfaces and faults

| Document | Content |
|---|---|
| [IO_Assignment.md](IO_Assignment.md) | Simulated signals, operator and injection variables |
| [Fault_Catalogue.md](Fault_Catalogue.md) | Diagnostic codes 101–109 and recovery prerequisites |

## 3. Verification

| Document | Content |
|---|---|
| [Requirements_Traceability.md](Requirements_Traceability.md) | Requirements mapped to implementation and test IDs |
| [../tests/Test_Specification.md](../tests/Test_Specification.md) | Test case definitions |
| [TEST_RESULTS.md](TEST_RESULTS.md) | What was recorded, what was re-run, what was not tested |
| [Case_Study_Exit_Accounting.md](Case_Study_Exit_Accounting.md) | One defect from reproduction to verified correction |
| [Audit_Revision.md](Audit_Revision.md) | Findings and corrections of the audit revision |

## 4. Operation and limits

| Document | Content |
|---|---|
| [Demonstration.md](Demonstration.md) | Walkthrough in the CODESYS simulation |
| [Reconstruction_Guide.md](Reconstruction_Guide.md) | Outline for rebuilding from the sources (unverified) |
| [Known_Limitations.md](Known_Limitations.md) | Simulation assumptions and limits |

Recorded results: [../tests/evidence/](../tests/evidence/). Worked examples: [../examples/README.md](../examples/README.md).
