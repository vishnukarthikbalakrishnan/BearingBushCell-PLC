# Native PLC test specifications

Run tools/validate.py in CODESYS with the command in README. Tests instantiate the actual compiled FBs in FB_TestHarness; there is no Python reference-model execution. For cases 1–50, each fixture starts from copied pristine FB/structure states and executes 3001 logical scans at 10 ms, 100 per task invocation. Every case also checks that press extension never coexists with conveyor motion or absent/contradictory clamp-closed permissives. Tests 30–35 and 39–40 additionally exercise individual modules. Expected results and observed values are stored separately in tests/evidence/test_results.json.

| ID | Scenario | Expected |
|---:|---|---|
| 1 | Nominal | One accepted part, zero machine fault |
| 2 | Insufficient force | One rejected part, zero machine fault |
| 3 | Excessive force | One rejected part, zero machine fault |
| 4 | Insufficient depth | One rejected part, zero machine fault |
| 5 | Excessive depth | One rejected part, zero machine fault |
| 6 | Force minimum inclusive | One accepted part, zero machine fault |
| 7 | Force maximum inclusive | One accepted part, zero machine fault |
| 8 | Depth minimum inclusive | One accepted part, zero machine fault |
| 9 | Depth maximum inclusive | One accepted part, zero machine fault |
| 10 | Force just outside | One rejected part, zero machine fault |
| 11 | Depth just outside | One rejected part, zero machine fault |
| 12 | Missing component | Fault 101; zero production; actuators inhibited |
| 13 | Conveyor jam symptom | Fault 102; zero production; actuators inhibited |
| 14 | Station sensor failure symptom | Fault 102; zero production; actuators inhibited |
| 15 | Clamp close blocked | Fault 103; zero production; actuators inhibited |
| 16 | Clamp feedback absent | Fault 103; zero production; actuators inhibited |
| 17 | Press extension blocked | Fault 104; zero production; actuators inhibited |
| 18 | Press retraction blocked | Fault 105; zero production; actuators inhibited |
| 19 | Clamp opening blocked | Fault 106; zero production; actuators inhibited |
| 20 | Unload blocked | Fault 107; zero production; actuators inhibited |
| 21 | Invalid measurement | Fault 109; zero production; actuators inhibited |
| 22 | Contradictory sensors | Fault 108; zero production; actuators inhibited |
| 23 | Start and stop simultaneous | Stop wins; held start never restarts |
| 24 | Interrupted cycle recovery, held start | Recovery discards interrupted part and waits for a fresh start |
| 25 | Fault recovery followed by fresh cycle | Recover first part, accept next part exactly once |
| 26 | Invalid reset while idle | Reset is rejected and cannot start production |
| 27 | Reset with contradictory sensors | Contradiction blocks reset/recovery |
| 28 | Manual press permissive | No part and clamp feedback: press remains off |
| 29 | Mode selection during production | Mode selection stops interrupted automatic cycle |
| 30 | Statistics duplicate suppression | Held completion input counts exactly once |
| 31 | Deterministic timer saturation | Timer reaches and saturates at preset |
| 32 | Deterministic timer reset | Disabled timer resets elapsed time and Q |
| 33 | Invalid quality validity | Invalid sample cannot be accepted |
| 34 | Incomplete assembly quality | Incomplete assembly cannot be accepted |
| 35 | Quality result latch | Subsequent measurement changes do not overwrite result |
| 36 | Three automatic cycles | Three cycles, exact counts, plausible average cycle time |
| 37 | Cycle duration record | Cycle time includes mechanics and scan transitions |
| 38 | Controller cannot generate feedback | Controller with frozen initial sensors times out |
| 39 | Clamp conflicting manual requests | Opposing clamp commands are both inhibited |
| 40 | Press conflicting manual requests | Opposing press commands are both inhibited |
| 41 | Start stop reset simultaneous | Stop has highest operator-command priority |
| 42 | Start reset simultaneous | Reset suppresses start and is rejected while idle |
| 43 | Uncommanded plant remains initial | Independent plant cannot self-start |
| 44 | NOK counting and result retained | Product rejection retained after sorting |
| 45 | Recovery press-home timeout | Recovery checks press home and faults on timeout |
| 46 | Stale jog on mode selection | Manual mode requires release of stale jogs before arming |
| 47 | Recovery clamp-open timeout | Recovery checks clamp open and faults on timeout |
| 48 | Missing part recovery without discard | Empty-machine recovery clears fault without counting scrap |
| 49 | Start after long idle | Idle time cannot cause an immediate sequence timeout |
| 50 | Held start produces one cycle | No repeat cycle without fresh start edge |
| 51 | Normal task-time demonstration cycle | One OK component, no fault, valid cycle duration |

Test predicates are inspectable in tests/scenarios.json and compiled into tests/plc/FB_TestHarness.st. The Python script only starts simulation, writes RunTests, reads the completed results and records them. GUI click behavior, jitter under load, persistent storage, real machinery and functional safety are separate from these PLC logic tests.



## Audit regression extension

Original case definitions in scenarios.json remain unchanged. The compiled original harness now also checks continuous invariants. New local audit IDs map to global IDs below; expected outcomes come from audit_cases.json, while observations remain in tests/evidence/final_audit_tests.json.

| Global ID | Scenario | Expected |
|---:|---|---|
| 52 | OK exit STOP offset -2 | Interrupted before physical exit: recovered part discarded, no production |
| 53 | OK exit STOP offset -1 | Interrupted before physical exit: recovered part discarded, no production |
| 54 | OK exit STOP offset 0 | Completed physical exit counted once despite interruption |
| 55 | OK exit STOP offset 1 | Completed physical exit counted once despite interruption |
| 56 | OK exit STOP offset 2 | Completed physical exit counted once despite interruption |
| 57 | OK exit fault offset -2 | Interrupted before physical exit: recovered part discarded, no production |
| 58 | OK exit fault offset -1 | Interrupted before physical exit: recovered part discarded, no production |
| 59 | OK exit fault offset 0 | Completed physical exit counted once despite interruption |
| 60 | OK exit fault offset 1 | Completed physical exit counted once despite interruption |
| 61 | OK exit fault offset 2 | Completed physical exit counted once despite interruption |
| 62 | OK exit mode offset -2 | Interrupted before physical exit: recovered part discarded, no production |
| 63 | OK exit mode offset -1 | Interrupted before physical exit: recovered part discarded, no production |
| 64 | OK exit mode offset 0 | Completed physical exit counted once despite interruption |
| 65 | OK exit mode offset 1 | Completed physical exit counted once despite interruption |
| 66 | OK exit mode offset 2 | Completed physical exit counted once despite interruption |
| 67 | NOK exit STOP offset -2 | Interrupted before physical exit: recovered part discarded, no production |
| 68 | NOK exit STOP offset -1 | Interrupted before physical exit: recovered part discarded, no production |
| 69 | NOK exit STOP offset 0 | Completed physical exit counted once despite interruption |
| 70 | NOK exit STOP offset 1 | Completed physical exit counted once despite interruption |
| 71 | NOK exit STOP offset 2 | Completed physical exit counted once despite interruption |
| 72 | NOK exit fault offset -2 | Interrupted before physical exit: recovered part discarded, no production |
| 73 | NOK exit fault offset -1 | Interrupted before physical exit: recovered part discarded, no production |
| 74 | NOK exit fault offset 0 | Completed physical exit counted once despite interruption |
| 75 | NOK exit fault offset 1 | Completed physical exit counted once despite interruption |
| 76 | NOK exit fault offset 2 | Completed physical exit counted once despite interruption |
| 77 | NOK exit mode offset -2 | Interrupted before physical exit: recovered part discarded, no production |
| 78 | NOK exit mode offset -1 | Interrupted before physical exit: recovered part discarded, no production |
| 79 | NOK exit mode offset 0 | Completed physical exit counted once despite interruption |
| 80 | NOK exit mode offset 1 | Completed physical exit counted once despite interruption |
| 81 | NOK exit mode offset 2 | Completed physical exit counted once despite interruption |
| 82 | STOP entering WaitPart | No automatic restart; recovery discards remaining component |
| 83 | STOP entering Transport | No automatic restart; recovery discards remaining component |
| 84 | STOP entering CloseClamp | No automatic restart; recovery discards remaining component |
| 85 | STOP entering ExtendPress | No automatic restart; recovery discards remaining component |
| 86 | STOP entering Inspect | No automatic restart; recovery discards remaining component |
| 87 | STOP entering RetractPress | No automatic restart; recovery discards remaining component |
| 88 | STOP entering OpenClamp | No automatic restart; recovery discards remaining component |
| 89 | STOP entering Sort | No automatic restart; recovery discards remaining component |
| 90 | STOP entering Unload | No automatic restart; recovery discards remaining component |
| 91 | STOP entering ConfirmExit | Exit already committed; interruption does not lose production |
| 92 | fault entering WaitPart | No automatic restart; recovery discards remaining component |
| 93 | fault entering Transport | No automatic restart; recovery discards remaining component |
| 94 | fault entering CloseClamp | No automatic restart; recovery discards remaining component |
| 95 | fault entering ExtendPress | No automatic restart; recovery discards remaining component |
| 96 | fault entering Inspect | No automatic restart; recovery discards remaining component |
| 97 | fault entering RetractPress | No automatic restart; recovery discards remaining component |
| 98 | fault entering OpenClamp | No automatic restart; recovery discards remaining component |
| 99 | fault entering Sort | No automatic restart; recovery discards remaining component |
| 100 | fault entering Unload | No automatic restart; recovery discards remaining component |
| 101 | fault entering ConfirmExit | Exit already committed; interruption does not lose production |
| 102 | mode entering WaitPart | No automatic restart; recovery discards remaining component |
| 103 | mode entering Transport | No automatic restart; recovery discards remaining component |
| 104 | mode entering CloseClamp | No automatic restart; recovery discards remaining component |
| 105 | mode entering ExtendPress | No automatic restart; recovery discards remaining component |
| 106 | mode entering Inspect | No automatic restart; recovery discards remaining component |
| 107 | mode entering RetractPress | No automatic restart; recovery discards remaining component |
| 108 | mode entering OpenClamp | No automatic restart; recovery discards remaining component |
| 109 | mode entering Sort | No automatic restart; recovery discards remaining component |
| 110 | mode entering Unload | No automatic restart; recovery discards remaining component |
| 111 | mode entering ConfirmExit | Exit already committed; interruption does not lose production |
| 112 | Permitted manual complete workflow | Safe load, conveyor transport, clamp close, press extend/retract, clamp open and deliberate manual unload all actually occur |
| 113 | Load request rejected in automatic | Loading during automatic is rejected without adding a component |
| 114 | Occupied manual load rejected | Second request cannot replace or add to an occupied cell |
| 115 | Manual transport STOP | Manual motion is inhibited on STOP and recovery removes the loaded part |
| 116 | Manual load rejected while stopped | Stopped mode inhibits loading |
| 117 | Held manual load creates one part | Held load is edge-detected and does not produce repeat components |
| 118 | OK inspection snapshot survives live change | Inspection force/depth/validity and classification remain latched while live measurements change |
| 119 | NOK inspection snapshot survives live change | Inspection force/depth/validity and classification remain latched while live measurements change |
| 120 | Manual exit STOP at physical exit | Manual exit is accounted once even on concurrent interruption |
| 121 | Manual exit fault at physical exit | Manual exit is accounted once even on concurrent interruption |
| 122 | Recovery exit STOP at physical exit | Recovery discard is committed on physical exit before concurrent STOP/fault |
| 123 | Recovery exit fault at physical exit | Recovery discard is committed on physical exit before concurrent STOP/fault |
| 124 | Repeated sampled exit frame is not recounted | Three repeated exit-feedback samples do not duplicate production |
| 125 | Depth snapshot latched NOK | Stored NOK depth remains separate from later nominal live depth |
| 126 | Invalid inspection snapshot retained | Invalid sample is stored, never accepted and recovered as discard |
| 127 | Uninspected exit under failed station sensor | Uninspected physical exit is discarded exactly once; subsequent timeout/recovery adds no production or duplicate discard |
