# Architecture and scan order

~~~mermaid
flowchart LR
 H[Native HMI / ST_HMI] --> C[FB_AssemblySequence]
 C --> M[FB_ModeManager]
 C --> Q[FB_QualityInspection]
 C --> F[FB_FaultManager]
 C --> P[FB_ProductionStatistics]
 C --> A[Conveyor / Clamp / Press controllers]
 A --> O[ST_Commands]
 O --> V[Independent FB_VirtualMachine]
 I[Fault injection] --> V
 V --> S[ST_Sensors]
 S --> C
 T[Test harness<br/>FB_TestHarness / FB_AuditTests] -.->|own instances of controller and plant| C
~~~

PLC_PRG calls the virtual machine first with the previous scan's Cell.Cmd, then the controller with the new sensor snapshot. Inputs therefore never depend on commands calculated later in the same scan. A state change is consumed by the next state branch on the following scan. Exit-event accounting runs before interruption priority: an evaluated pending automatic part is counted on the rising physical exit event in Unload. ConfirmExit only cleans up. Recovery and manual exit accounting use the same event boundary and separate categories. Test fixtures call the same plant/controller pair in the same order.

FB_TickTimer integrates a fixed ScanTime and saturates at PT. It resets Q and ET when disabled. The plant uses these timers once per logical scan. Sequence timeout Age resets on state entry. This is deterministic software-model time, not measurement of actual task jitter. At 10 ms nominal scheduling, normal operation approximates wall time; a delayed scan still advances the model by 10 ms. Standard R_TRIG handles operator and counter edges. A standard TON in PLC_PRG supplies a real-runtime heartbeat.

The harness runs 100 logical 10 ms scans per cyclic task call, using separate instances of the controller and plant, to execute 30 logical seconds per scenario quickly. The demonstration instance stays at one logical scan per actual 10 ms task. Accelerated tests verify logic and simulated timing, not the Windows scheduler or physical actuator timing.

Movement pauses freeze the modeled partial position; resuming a movement restarts its full nominal delay. Clamp and press remain mechanically held without commands in this educational model. Sorting is an ideal digital route with no separate actuator delay. Force/depth are deterministic injected scalar samples, not a force-displacement curve.
