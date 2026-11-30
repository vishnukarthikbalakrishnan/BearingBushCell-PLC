# Automated Bearing Bush Assembly and Inspection Cell

German: Automatisierte Lagerbuchsen-Montage- und Prüfstation mit virtueller Inbetriebnahme.

Independent educational simulation inspired by generic industrial assembly practice. No proprietary machine design or confidential third-party information is used. No functional-safety claim is made. There is no physical I/O or hardware connection.

## Operating contract

Each fresh Start edge requests one component. The station waits for availability, transports the part, stops, closes and verifies the clamp, extends and verifies the press, samples force and depth, retracts and verifies home, opens and verifies the clamp, selects OK/NOK routing and unloads. A rising physical exit event commits the pending inspected part exactly once before interruption handling. ConfirmExit performs cleanup and returns Idle. A new edge is required for the next cycle. Keeping Start pressed cannot repeat production.

The PLC controller receives only ST_Sensors and operator commands. FB_VirtualMachine generates feedback using commands and its own movement state. No controller branch assigns successful sensor feedback. Quality is captured at Inspect and retained through unloading and afterwards until a new cycle clears it. Invalid measurement is a machine fault; valid out-of-tolerance product is NOK without a machine fault. NOK is the default routing command.

## Command priority and operating modes

Contradictory sensor feedback forces Faulted. Among operator commands, Stop wins over mode selection, Reset, and Start. Reset wins over Start. Edges are sampled even when suppressed, so held Start does not become a delayed restart.

Idle permits a fresh Start only with press home, clamp open, no remaining component and no fault. Manual permits jog requests through the same actuator interlocks. A one-shot simulated load requires armed Manual, empty plant, home press, open clamp and all jogs released. JogConveyor stops transport at the station; JogUnload explicitly requests downstream transport. Manual exits are separate from production. Mode selection during production stops the cycle. Changing to Manual requires all jog requests to be released before manual commands arm. Switching modes never resumes an interrupted cycle.

Stop freezes modeled positions and removes movement requests. Faulted removes movement requests and latches the first detected symptom. Release Stop, clear the injected problem, then issue Reset to request controlled recovery. Recovery retracts the press, opens the clamp, and rejects any remaining component. It verifies each position and component removal with timeouts. Only successful recovery clears the fault. Recovery returns Idle without restarting. The recovery discard counter is separate from production OK/NOK totals. Reset during Idle or unresolved contradictory feedback is rejected.

## Hypothetical process values

All parameters are educational assumptions, not validated industrial specifications.

| Movement | Nominal | Timeout |
|---|---:|---:|
| Availability | next simulated scan | 3 s |
| Conveyor transport | 2 s | 4 s |
| Clamp closing | 500 ms | 2 s |
| Press extension | 1 s | 3 s |
| Press retraction | 800 ms | 3 s |
| Clamp opening | 500 ms | 2 s |
| Unload | 1.5 s | 3 s |

Nominal force is 2000 N; inclusive acceptance range 1500–2500 N. Nominal depth is 10 mm; inclusive range 9.8–10.2 mm. A valid sample and completed press stroke with clamp feedback are also required. MainTask interval is 10 ms. Nominal mechanical duration sums to 6.3 s; scan transitions add overhead.

FB_ConveyorController requires press home and clamp open. FB_ClampController requires press home and conveyor off; closing also requires a part at station. FB_PressController allows extension only with clamp closed, clamp-open feedback false, part at station, and conveyor off. Opposing requests inhibit both directions.

## Statistics

FB_AssemblySequence edge-detects the physical exit and consumes a pending production token before STOP/fault/mode handling. FB_ProductionStatistics also edge-detects completion. Total = OK + NOK. Independent plant OK bin = production OK; plant NOK bin = production NOK + Discarded + ManualExited. Last and average times use completed production cycles only. A part interrupted before exit becomes a recovery discard; one already exited remains completed production. Counters are volatile and reset when the application is reinitialized; persistence is outside this scope.

Uninspected physical exits, including pass-through under failed station feedback, increment Discarded on the exit edge. Later timeout/recovery cannot discard that absent component again. The plant still follows its independent commands and physics; accounting does not change plant bin counters.

StoredForceN, StoredDepthMm, StoredValid and StoredAssemblyComplete are captured during inspection alongside the latched result. HMI live measurements are displayed separately. MachineView adds illustrative native movement bindings while CellOverview retains diagnostics.
