# Simulation assumptions and known limitations

- All mechanics, timeouts, forces and depths are hypothetical. This educational software has no industrial validation or functional-safety certification.
- No physical I/O, PLC discovery, gateway scan, or hardware download is implemented. Simulation mode is asserted before login.
- The model uses fixed logical scan time, ideal position states and deterministic scalar measurements. It does not simulate inertia, electrical circuits, force-displacement curves, sensor debounce, sorting mechanics, wear, air pressure, or task jitter. A resumed partial move takes its full nominal delay again.
- Stop means simulated command removal and mechanical hold. It is not an emergency stop circuit or a safe-energy isolation model.
- Sorting is represented by a digital OK route; the default and recovery route is NOK. There is no separate physical sorter or bin feedback.
- One Start requests one cycle. This prevents unattended repeat cycling and makes beginner demonstrations easier to follow. Counters are volatile.
- Manual mode supports guarded simulated loading, transport, clamp/press jogging and separate unloading. Manual exits are recorded separately from inspected production. Jog buttons are toggles; release all requests before arming Manual. Production mode changes interrupt and require recovery.
- First-fault latching preserves the initial symptom through recovery failures. It is not a full historical alarm journal.
- Test fixtures accelerate logical time. Their results establish PLC logic behavior in CODESYS simulation, not physical-machine performance. The separate normal-time cycle checks the demonstration instance.
- The native CODESYS project was created from the vendor Standard template and updated to the 3.5.21.10 simulation device. The native project is not published in this repository; the readable sources are in `src/`.
- Native visualization pages are generated with the installed Visualization 4.7 API. Scripted creation does not prove GUI rendering or click behaviour; the observed GUI actions are in `tests/evidence/hmi_ui_check.md`.
- The embedded-browser/client-overlay renderer did not respond to automated input here. The supported native renderer is selected in the saved project and observed interactions are recorded in tests/evidence/hmi_ui_check.md. Other PCs and renderers were not tested. The schematic is illustrative timer-derived geometry, not a second physical model or position sensor.
