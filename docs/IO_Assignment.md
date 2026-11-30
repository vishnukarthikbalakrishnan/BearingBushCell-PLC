# Simulated I/O assignment

No physical addresses are assigned. ST_Commands connects Cell.Cmd to Machine.Cmd in memory; ST_Sensors connects Machine.Sensors to Cell.Feedback. Do not map these variables to hardware for this project.

| Signal | Type/direction | Meaning |
|---|---|---|
| Feed | command BOOL | Request one component at inlet |
| Conveyor | command BOOL | Transport/eject under home/open permissives |
| ClampClose / ClampOpen | command BOOL | Mutually exclusive clamp directions |
| PressExtend / PressRetract | command BOOL | Mutually exclusive press directions |
| SortOK | command BOOL | TRUE routes accepted part, FALSE reject |
| Available | sensor BOOL | Part at inlet |
| AtStation | sensor BOOL | Part at press station, can be injected failed |
| PartPresent | sensor BOOL | Independent presence in modeled cell |
| ExitDetected | sensor BOOL | One-scan exit pulse |
| ClampClosed / ClampOpen | sensor BOOL | Independent clamp position feedback |
| PressHome / PressExtended | sensor BOOL | Independent press position feedback |
| MeasurementValid | sensor BOOL | Extended and no invalid-measurement injection |
| ForceN | sensor REAL | Force in newtons |
| DepthMm | sensor REAL | Insertion depth in millimetres |
| Location | sensor INT | 0 empty, 1 inlet/transport, 2 station/unload |

Operator variables are under PLC_PRG.HMI. Injection controls are under PLC_PRG.Injection. Configurable process parameters are under PLC_PRG.Config. Diagnostic, quality and production data are under PLC_PRG.Cell.

## Operator and injection variables (from `ST_HMI` and `ST_Injection`)

| Structure | Fields | Notes |
|---|---|---|
| `ST_HMI` | `Start`, `Reset`, `LoadComponent` | One-shot inputs; cleared by `PLC_PRG` after each scan |
| `ST_HMI` | `Stop`, `ManualSelected` | Maintained levels |
| `ST_HMI` | `JogConveyor`, `JogClampClose`, `JogClampOpen`, `JogPressExtend`, `JogPressRetract`, `JogUnload` | Maintained manual requests, subject to the interlocks |
| `ST_Injection` | `MissingPart`, `ConveyorJam`, `StationSensorFailed`, `ClampCloseBlocked`, `ClampFeedbackFailed`, `PressExtendBlocked`, `PressRetractBlocked`, `ClampOpenBlocked`, `UnloadBlocked`, `InvalidMeasurement`, `Contradiction` | 11 fault injections read only by the plant model |
| `ST_Injection` | `ForceN`, `DepthMm` | Simulated force and depth fed to the sensor structure (default 2000 N, 10 mm) |
| `ST_Config` | movement times, timeouts, force and depth limits | Hypothetical process parameters |
