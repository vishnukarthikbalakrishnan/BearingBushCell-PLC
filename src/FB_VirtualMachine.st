FUNCTION_BLOCK FB_VirtualMachine
VAR_INPUT Cmd : ST_Commands; Inject : ST_Injection; Cfg : ST_Config; ScanTime : TIME := T#10ms; END_VAR
VAR_OUTPUT Sensors : ST_Sensors; OKBinCount : UDINT; NOKBinCount : UDINT; LastExitAccepted : BOOL;
 ComponentX : INT; ComponentY : INT; ClampOffset : INT; ClampRightOffset : INT; PressOffset : INT; END_VAR
VAR transportTimer : FB_TickTimer; closeT : FB_TickTimer; openT : FB_TickTimer;
 extT : FB_TickTimer; retT : FB_TickTimer; exitT : FB_TickTimer;
 loc : INT; clampPos : INT; pressPos : INT; exitPulse : BOOL; END_VAR
// @implementation
// Independent plant: only commands and configured physics generate feedback.
exitPulse := FALSE;
IF Cmd.Feed AND (loc = 0) AND NOT Inject.MissingPart THEN loc := 1; END_IF;
transportTimer(Enable := Cmd.Conveyor AND (loc = 1) AND NOT Inject.ConveyorJam, PT := Cfg.Transport, ScanTime := ScanTime);
IF transportTimer.Q THEN loc := 2; END_IF;
closeT(Enable := Cmd.ClampClose AND (clampPos <> 2) AND NOT Inject.ClampCloseBlocked, PT := Cfg.ClampClose, ScanTime := ScanTime);
openT(Enable := Cmd.ClampOpen AND (clampPos <> 0) AND NOT Inject.ClampOpenBlocked, PT := Cfg.ClampOpen, ScanTime := ScanTime);
IF Cmd.ClampClose AND (clampPos <> 2) AND NOT Inject.ClampCloseBlocked THEN clampPos := 1; END_IF;
IF closeT.Q THEN clampPos := 2; END_IF;
IF Cmd.ClampOpen AND (clampPos <> 0) AND NOT Inject.ClampOpenBlocked THEN clampPos := 1; END_IF;
IF openT.Q THEN clampPos := 0; END_IF;
extT(Enable := Cmd.PressExtend AND (pressPos <> 2) AND NOT Inject.PressExtendBlocked, PT := Cfg.PressExtend, ScanTime := ScanTime);
retT(Enable := Cmd.PressRetract AND (pressPos <> 0) AND NOT Inject.PressRetractBlocked, PT := Cfg.PressRetract, ScanTime := ScanTime);
IF Cmd.PressExtend AND (pressPos <> 2) AND NOT Inject.PressExtendBlocked THEN pressPos := 1; END_IF;
IF extT.Q THEN pressPos := 2; END_IF;
IF Cmd.PressRetract AND (pressPos <> 0) AND NOT Inject.PressRetractBlocked THEN pressPos := 1; END_IF;
IF retT.Q THEN pressPos := 0; END_IF;
exitT(Enable := Cmd.Conveyor AND (loc = 2) AND NOT Inject.UnloadBlocked, PT := Cfg.Unload, ScanTime := ScanTime);
IF exitT.Q THEN
 loc := 0; exitPulse := TRUE; LastExitAccepted := Cmd.SortOK;
 IF Cmd.SortOK THEN OKBinCount := OKBinCount + 1; ELSE NOKBinCount := NOKBinCount + 1; END_IF;
END_IF;
Sensors.Location := loc;
Sensors.Available := (loc = 1);
Sensors.PartPresent := loc <> 0;
Sensors.AtStation := (loc = 2) AND NOT Inject.StationSensorFailed;
Sensors.ExitDetected := exitPulse;
Sensors.ClampOpen := (clampPos = 0) OR Inject.Contradiction;
Sensors.ClampClosed := ((clampPos = 2) AND NOT Inject.ClampFeedbackFailed) OR Inject.Contradiction;
Sensors.PressHome := pressPos = 0;
Sensors.PressExtended := pressPos = 2;
Sensors.MeasurementValid := (pressPos = 2) AND NOT Inject.InvalidMeasurement;
Sensors.ForceN := Inject.ForceN; Sensors.DepthMm := Inject.DepthMm;
// Display-only geometry derived from model timers; never used as control feedback.
ComponentX := 0; ComponentY := 0;
IF loc = 1 THEN ComponentX := UDINT_TO_INT(TIME_TO_UDINT(transportTimer.ET) * 320 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.Transport))); END_IF;
IF loc = 2 THEN
 ComponentX := 320 + UDINT_TO_INT(TIME_TO_UDINT(exitT.ET) * 260 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.Unload)));
 IF Cmd.SortOK THEN ComponentY := -UDINT_TO_INT(TIME_TO_UDINT(exitT.ET) * 70 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.Unload)));
 ELSE ComponentY := UDINT_TO_INT(TIME_TO_UDINT(exitT.ET) * 70 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.Unload))); END_IF;
END_IF;
IF Cmd.ClampClose THEN ClampOffset := UDINT_TO_INT(TIME_TO_UDINT(closeT.ET) * 35 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.ClampClose))); END_IF;
IF Cmd.ClampOpen THEN ClampOffset := 35 - UDINT_TO_INT(TIME_TO_UDINT(openT.ET) * 35 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.ClampOpen))); END_IF;
IF clampPos = 0 THEN ClampOffset := 0; ELSIF clampPos = 2 THEN ClampOffset := 35; END_IF;
ClampRightOffset := -ClampOffset;
IF Cmd.PressExtend THEN PressOffset := UDINT_TO_INT(TIME_TO_UDINT(extT.ET) * 90 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.PressExtend))); END_IF;
IF Cmd.PressRetract THEN PressOffset := 90 - UDINT_TO_INT(TIME_TO_UDINT(retT.ET) * 90 / MAX(UDINT#1, TIME_TO_UDINT(Cfg.PressRetract))); END_IF;
IF pressPos = 0 THEN PressOffset := 0; ELSIF pressPos = 2 THEN PressOffset := 90; END_IF;
