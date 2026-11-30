# Fault catalogue

Diagnostics identify observed symptoms. They do not establish a physical root cause. Injections are known test causes; the controller never reads them. First fault remains latched during failed recovery attempts; a secondary recovery symptom does not overwrite it. A Stop event sets Stopped without inventing a machine fault.

| Code | Detected symptom | Possible causes, not confirmed | Recovery prerequisite |
|---:|---|---|---|
| 101 | Availability timeout | Missing component, failed availability sensing, feeding problem | Check inlet availability |
| 102 | Station timeout | Conveyor jam or position sensor failure | Check transport and station feedback |
| 103 | Clamp closed timeout | Blocked clamp or absent closed feedback | Check clamp mechanics and sensing |
| 104 | Press extended timeout | Blocked extension or absent extended feedback | Check extension feedback |
| 105 | Press home timeout | Blocked retraction or absent home feedback | Check home feedback |
| 106 | Clamp open timeout | Blocked opening or absent open feedback | Check opening feedback |
| 107 | Component exit timeout | Unload blockage or missing exit/presence change | Check component path |
| 108 | Contradictory feedback | Sensor/model fault | Remove contradiction before reset |
| 109 | Invalid measurement | Invalid acquisition status | Restore valid measurement |

Clear injected faults on FaultInjection, release Stop, then click Reset / Recover. Press retracts first, clamp opens second, remaining component is ejected to reject, then the controller returns Idle. If a feedback timeout persists, recovery faults again. Never infer that clearing a Boolean proves physical safety.

Quality reasons: 0 accepted/no outstanding reason; 1 invalid measurement; 2 incomplete assembly; 3 force outside range; 4 depth outside range. Invalid measurement also latches machine fault 109. Valid force/depth rejection remains a product NOK, not a machine malfunction.
