FUNCTION_BLOCK FB_AssemblySequence
VAR_INPUT Feedback : ST_Sensors; H : ST_HMI; Cfg : ST_Config; ScanTime : TIME := T#10ms; END_VAR
VAR_OUTPUT Cmd : ST_Commands; Mode : E_Mode := E_Mode.Idle; State : E_State := E_State.Ready;
 Fault : FB_FaultManager; Quality : FB_QualityInspection; Stats : FB_ProductionStatistics;
 Age : TIME; CycleTime : TIME; ResetRejected : BOOL; LoadAccepted : BOOL; LoadRejected : BOOL; END_VAR
VAR op : FB_ModeManager; conv : FB_ConveyorController; clamp : FB_ClampController; press : FB_PressController;
 req : ST_Commands; empty : ST_Commands; previous : E_State := E_State.Ready;
 symptom : INT; complete : BOOL; aborted : BOOL; clearFault : BOOL;
cycleActive : BOOL; hadPart : BOOL; contradiction : BOOL; manualArmed : BOOL;
 productionPending : BOOL; exitEdge : R_TRIG; loadEdge : R_TRIG; manualExitPulse : BOOL; END_VAR
// @implementation
op(H := H);
req := empty; symptom := 0; complete := FALSE; aborted := FALSE; clearFault := FALSE; ResetRejected := FALSE;
LoadAccepted := FALSE; LoadRejected := FALSE; manualExitPulse := FALSE;
exitEdge(CLK := Feedback.ExitDetected); loadEdge(CLK := H.LoadComponent);
contradiction := (Feedback.ClampClosed AND Feedback.ClampOpen) OR (Feedback.PressHome AND Feedback.PressExtended);
IF op.SelectionChanged THEN manualArmed := FALSE;
ELSIF NOT (H.JogConveyor OR H.JogUnload OR H.JogClampClose OR H.JogClampOpen OR H.JogPressExtend OR H.JogPressRetract) THEN manualArmed := TRUE; END_IF;
IF State <> previous THEN Age := T#0ms; previous := State; ELSE Age := Age + ScanTime; END_IF;
IF cycleActive THEN CycleTime := CycleTime + ScanTime; END_IF;
// Commit the physical exit observation before operator/fault priority can change mode.
// This records a completed qualified part even when STOP/fault arrives in this scan.
IF exitEdge.Q AND productionPending AND Quality.Evaluated AND (State = E_State.Unload) AND NOT Feedback.PartPresent THEN
 complete := TRUE; productionPending := FALSE; cycleActive := FALSE;
ELSIF exitEdge.Q AND hadPart AND (State = E_State.RecoverEject) THEN aborted := TRUE; hadPart := FALSE;
ELSIF exitEdge.Q AND (Mode = E_Mode.Manual) THEN manualExitPulse := TRUE;
ELSIF exitEdge.Q AND NOT Feedback.PartPresent THEN
 // An uninspected part can pass a failed station sensor while transport continues.
 // It took the default NOK route; record a discard even before timeout/recovery.
 aborted := TRUE; hadPart := FALSE; productionPending := FALSE; cycleActive := FALSE;
END_IF;
IF contradiction THEN symptom := 108; Mode := E_Mode.Faulted;
ELSIF H.Stop THEN Mode := E_Mode.Stopped;
ELSIF op.SelectionChanged THEN
 IF (Mode = E_Mode.Idle) OR (Mode = E_Mode.Manual) THEN
  IF Feedback.PartPresent OR NOT Feedback.PressHome OR NOT Feedback.ClampOpen THEN Mode := E_Mode.Stopped;
  ELSIF H.ManualSelected THEN Mode := E_Mode.Manual; ELSE Mode := E_Mode.Idle; END_IF;
 ELSE Mode := E_Mode.Stopped; END_IF;
ELSIF op.ResetPulse THEN
 IF (Mode = E_Mode.Stopped) OR (Mode = E_Mode.Faulted) THEN
  Mode := E_Mode.Recovery; State := E_State.RecoverPress; Age := T#0ms; hadPart := Feedback.PartPresent; cycleActive := FALSE; productionPending := FALSE;
 ELSE ResetRejected := TRUE; END_IF;
ELSIF op.StartPulse AND (Mode = E_Mode.Idle) AND NOT H.ManualSelected AND Feedback.PressHome AND Feedback.ClampOpen AND NOT Feedback.PartPresent AND (Fault.Code = 0) THEN
 Mode := E_Mode.Automatic; State := E_State.WaitPart; Age := T#0ms; CycleTime := T#0ms; cycleActive := TRUE; productionPending := TRUE;
END_IF;
IF contradiction AND op.ResetPulse THEN ResetRejected := TRUE; END_IF;
IF Mode = E_Mode.Automatic THEN
 CASE State OF
 E_State.WaitPart:
  req.Feed := TRUE;
  IF Feedback.Available THEN State := E_State.Transport;
  ELSIF Age > Cfg.PartTimeout THEN symptom := 101; END_IF;
 E_State.Transport:
  req.Conveyor := TRUE;
  IF Feedback.AtStation THEN State := E_State.CloseClamp;
  ELSIF Age > Cfg.TransportTimeout THEN symptom := 102; END_IF;
 E_State.CloseClamp:
  req.ClampClose := TRUE;
  IF Feedback.ClampClosed THEN State := E_State.ExtendPress;
  ELSIF Age > Cfg.ClampTimeout THEN symptom := 103; END_IF;
 E_State.ExtendPress:
  req.PressExtend := TRUE;
  IF Feedback.PressExtended THEN State := E_State.Inspect;
  ELSIF Age > Cfg.PressTimeout THEN symptom := 104; END_IF;
 E_State.Inspect:
  IF NOT Feedback.MeasurementValid THEN symptom := 109; ELSE State := E_State.RetractPress; END_IF;
 E_State.RetractPress:
  req.PressRetract := TRUE;
  IF Feedback.PressHome THEN State := E_State.OpenClamp;
  ELSIF Age > Cfg.PressTimeout THEN symptom := 105; END_IF;
 E_State.OpenClamp:
  req.ClampOpen := TRUE;
  IF Feedback.ClampOpen THEN State := E_State.Sort;
  ELSIF Age > Cfg.ClampTimeout THEN symptom := 106; END_IF;
 E_State.Sort: State := E_State.Unload;
 E_State.Unload:
  req.Conveyor := TRUE;
  IF Feedback.ExitDetected THEN State := E_State.ConfirmExit;
  ELSIF Age > Cfg.UnloadTimeout THEN symptom := 107; END_IF;
 E_State.ConfirmExit:
  IF NOT Feedback.PartPresent THEN cycleActive := FALSE; State := E_State.Ready; Mode := E_Mode.Idle; END_IF;
 END_CASE;
ELSIF Mode = E_Mode.Recovery THEN
 CASE State OF
 E_State.RecoverPress:
  req.PressRetract := TRUE;
  IF Feedback.PressHome THEN State := E_State.RecoverClamp;
  ELSIF Age > Cfg.PressTimeout THEN symptom := 105; END_IF;
 E_State.RecoverClamp:
  req.ClampOpen := TRUE;
  IF Feedback.ClampOpen THEN State := E_State.RecoverEject;
  ELSIF Age > Cfg.ClampTimeout THEN symptom := 106; END_IF;
 E_State.RecoverEject:
  req.Conveyor := Feedback.PartPresent;
  IF NOT Feedback.PartPresent THEN
   clearFault := TRUE; aborted := aborted OR hadPart; hadPart := FALSE; State := E_State.Ready; Mode := E_Mode.Idle;
  ELSIF Age > Cfg.TransportTimeout + Cfg.UnloadTimeout THEN symptom := 107; END_IF;
 END_CASE;
ELSIF (Mode = E_Mode.Manual) AND manualArmed THEN
 // Transport jog stops at station. Unload is a separate deliberate manual request.
 req.Conveyor := (H.JogConveyor AND NOT Feedback.AtStation) OR H.JogUnload;
 req.ClampClose := H.JogClampClose; req.ClampOpen := H.JogClampOpen;
 req.PressExtend := H.JogPressExtend; req.PressRetract := H.JogPressRetract;
 IF loadEdge.Q THEN
  LoadAccepted := Feedback.PressHome AND Feedback.ClampOpen AND NOT Feedback.PartPresent AND NOT (H.JogConveyor OR H.JogUnload OR H.JogClampClose OR H.JogClampOpen OR H.JogPressExtend OR H.JogPressRetract);
  LoadRejected := NOT LoadAccepted; req.Feed := LoadAccepted;
 END_IF;
END_IF;
IF loadEdge.Q AND NOT LoadAccepted THEN LoadRejected := TRUE; END_IF;
// Evaluate only on the Inspect scan, before any sorting. Result remains latched.
Quality(Evaluate := (Mode = E_Mode.Automatic) AND (previous = E_State.Inspect), Valid := Feedback.MeasurementValid,
 AssemblyComplete := Feedback.PressExtended AND Feedback.ClampClosed, ForceN := Feedback.ForceN, DepthMm := Feedback.DepthMm, Cfg := Cfg,
 Clear := (Mode = E_Mode.Automatic) AND (State = E_State.WaitPart));
IF symptom <> 0 THEN Mode := E_Mode.Faulted; END_IF;
IF (Mode = E_Mode.Faulted) OR (Mode = E_Mode.Stopped) OR op.SelectionChanged THEN req := empty; cycleActive := FALSE; END_IF;
Fault(Symptom := symptom, Clear := clearFault);
conv(Request := req.Conveyor, PressHome := Feedback.PressHome, ClampOpen := Feedback.ClampOpen);
clamp(CloseRequest := req.ClampClose, OpenRequest := req.ClampOpen, PressHome := Feedback.PressHome, ConveyorOff := NOT conv.Run, PartAtStation := Feedback.AtStation);
press(ExtendRequest := req.PressExtend, RetractRequest := req.PressRetract, ClampClosed := Feedback.ClampClosed AND NOT Feedback.ClampOpen, ConveyorOff := NOT conv.Run, PartAtStation := Feedback.AtStation);
Cmd.Feed := req.Feed; Cmd.Conveyor := conv.Run; Cmd.ClampClose := clamp.Close; Cmd.ClampOpen := clamp.Open;
Cmd.PressExtend := press.Extend; Cmd.PressRetract := press.Retract;
Cmd.SortOK := (Mode = E_Mode.Automatic) AND Quality.Evaluated AND Quality.Accepted AND ((State = E_State.Sort) OR (State = E_State.Unload) OR (State = E_State.ConfirmExit));
Stats(Complete := complete, Accepted := Quality.Accepted, Cycle := CycleTime, Aborted := aborted, ManualExit := manualExitPulse);
