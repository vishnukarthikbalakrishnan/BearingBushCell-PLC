# Native HMI verification — audited revision

CODESYS V3.5 SP21 Patch 1, built-in simulation. These observations followed actual desktop mouse inputs, independently of the PLC test harness.

## Renderer comparison

With Visualization Manager → Settings → Support client animations and overlay of native elements checked, neither the existing Execute ST action nor isolated direct Tap/Toggle probes produced observed changes. Valid actions and successful compilation did not prove input delivery.

In the HMIInputProbe checkpoint project (not included in this repository), clearing that supported checkbox and downloading to simulation enabled working native input: ST clicks visibly changed to 1, and navigation visibly opened FaultInjection. See hmi_native_button_increment.png and hmi_navigation_native_renderer.png. The internal cause of failed embedded-renderer input remains undetermined.

The same checkbox was cleared and saved in the main project (hmi_main_renderer_setting.png). No IDE upgrade, licence, security or system setting was changed. Probe variables/elements are confined to the probe project.

## Final main-project observations

| Input/check | Expected | Observed | Screenshot |
|---|---|---|---|
| START on MachineView | Leave Idle and complete one cycle | Automatic/CloseClamp with PART at station and clamp displaced; then Ready, OK bin=1, production=1 | hmi_machine_clamp.png; hmi_machine_completed.png |
| Repeat START, observe geometry | Component and actuator movement | Different transport positions; RAM lowered with clamp closed during ExtendPress; home/open after cycle | hmi_machine_transport.png; hmi_machine_press.png; hmi_machine_idle.png |
| Accepted sorting | Move toward upper OK bin | Unload, Accepted=1, component displaced right/up; OK counts subsequently increased | hmi_machine_ok_route.png |
| Fault injection navigation | Show FaultInjection | Page and controls changed to FaultInjection | hmi_main_navigation.png |
| Low force, then Overview | Live measurement changes independently | Live force=1400 N, previous stored force=2000 N, Accepted=1 | hmi_live_stored_distinction.png |
| MachineView START with low force | Inspect and reject | Unload, Accepted=0, stored force=1400 N, component moving on lower route; then production=4, OK bin=3, NOK bin=1 | hmi_machine_nok_route.png; hmi_machine_nok_completed.png |
| MANUAL selection, Manual controls, Load component | Guarded manual loading | Available and Part present changed from 0 to 1 with all jogs off | hmi_manual_loaded.png |
| Conveyor toggle ON then OFF | Permitted manual transport | Request became 1; Available became 0 while Part present stayed 1; request returned to 0 on release | hmi_manual_transported.png |

Full positive manual clamp/press/retract/open/unload is also exercised by native PLC audit case 61 (global ID 112), whose predicate requires every permitted movement. These GUI checks do not claim every button/jog, screen resolution or another computer was tested.

The GUI simulation was stopped and logged out. Final scripted validation runs fresh instances afterward. The schematic uses ordinary PLC-driven Absolute movement bindings, with client interpolation disabled.

Reference: [CODESYS movement properties](https://content.helpme-codesys.com/en/CODESYS%20Visualization/_visu_elem_check_box.html). Original unresolved-input notes are preserved under the v1 baseline evidence (not included in this repository).
