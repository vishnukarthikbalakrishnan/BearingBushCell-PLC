FUNCTION_BLOCK FB_AuditTests
VAR_OUTPUT Done : BOOL; Index : INT := 1; Passed : INT; Failed : INT;
 Result : ARRAY[1..12] OF BOOL; Actual : ARRAY[1..12] OF STRING(255);
 Trace : ARRAY[1..180] OF STRING(255); TraceCount : INT; END_VAR
VAR c : FB_AssemblySequence; m : FB_VirtualMachine; h : ST_HMI; inj : ST_Injection; cfg : ST_Config;
 emptyC : FB_AssemblySequence; emptyM : FB_VirtualMachine; emptyH : ST_HMI; emptyI : ST_Injection;
 tick : INT; j : INT; kind : INT; boundary : INT; triggered : BOOL; hit : BOOL;
END_VAR
// @implementation
IF Done THEN RETURN; END_IF;
FOR j := 1 TO 100 DO
 IF tick = 0 THEN
  c := emptyC; m := emptyM; h := emptyH; inj := emptyI; triggered := FALSE;
  kind := ((Index-1) / 2) MOD 3; boundary := (Index-1) MOD 2;
  IF Index > 6 THEN inj.ForceN := 2600; END_IF;
 END_IF;
 h.Start := tick = 3;
 hit := NOT triggered AND (((boundary=0) AND (c.State=E_State.Unload) AND (m.exitT.ET >= T#1490ms)) OR ((boundary=1) AND (c.State=E_State.ConfirmExit)));
 IF hit THEN triggered := TRUE;
  CASE kind OF
  0: h.Stop := TRUE;
  1: inj.Contradiction := TRUE;
  2: h.ManualSelected := TRUE;
  END_CASE;
 END_IF;
 m(Cmd := c.Cmd, Inject := inj, Cfg := cfg, ScanTime := T#10ms);
 c(Feedback := m.Sensors,H := h,Cfg := cfg,ScanTime := T#10ms);
 IF (hit OR m.Sensors.ExitDetected OR ((c.State=E_State.Unload) AND (c.Age>=T#1450ms) AND NOT triggered)) AND (TraceCount < 180) THEN
  TraceCount := TraceCount+1;
  Trace[TraceCount] := CONCAT(CONCAT('case=',INT_TO_STRING(Index)),CONCAT(';scan=',INT_TO_STRING(tick)));
  Trace[TraceCount] := CONCAT(Trace[TraceCount],CONCAT(';exit=',BOOL_TO_STRING(m.Sensors.ExitDetected)));
  Trace[TraceCount] := CONCAT(Trace[TraceCount],CONCAT(';state=',TO_STRING(c.State)));
  Trace[TraceCount] := CONCAT(Trace[TraceCount],CONCAT(';mode=',TO_STRING(c.Mode)));
  Trace[TraceCount] := CONCAT(Trace[TraceCount],CONCAT(';bins=',UDINT_TO_STRING(m.OKBinCount+m.NOKBinCount)));
  Trace[TraceCount] := CONCAT(Trace[TraceCount],CONCAT(';production=',UDINT_TO_STRING(c.Stats.Total)));
 END_IF;
 IF tick >= 1000 THEN
  Result[Index] := triggered AND (c.Stats.Total=1) AND (m.OKBinCount+m.NOKBinCount=1);
  Actual[Index] := CONCAT(CONCAT('triggered=',BOOL_TO_STRING(triggered)),CONCAT(';bins=',UDINT_TO_STRING(m.OKBinCount+m.NOKBinCount)));
  Actual[Index] := CONCAT(Actual[Index],CONCAT(';production=',UDINT_TO_STRING(c.Stats.Total)));
  Actual[Index] := CONCAT(Actual[Index],CONCAT(';mode=',TO_STRING(c.Mode)));
  IF Result[Index] THEN Passed:=Passed+1; ELSE Failed:=Failed+1; END_IF;
  Index:=Index+1; tick:=0;
  IF Index>12 THEN Done:=TRUE; RETURN; END_IF;
 ELSE tick:=tick+1; END_IF;
END_FOR;
