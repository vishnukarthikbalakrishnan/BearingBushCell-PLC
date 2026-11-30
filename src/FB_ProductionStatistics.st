FUNCTION_BLOCK FB_ProductionStatistics
VAR_INPUT Complete : BOOL; Accepted : BOOL; Cycle : TIME; Aborted : BOOL; ManualExit : BOOL; END_VAR
VAR_OUTPUT Total : UDINT; OK : UDINT; NOK : UDINT; Discarded : UDINT; ManualExited : UDINT; LastCycle : TIME; AverageCycle : TIME; END_VAR
VAR e : R_TRIG; a : R_TRIG; manualEdge : R_TRIG; SumMs : LREAL; END_VAR
// @implementation
e(CLK := Complete); a(CLK := Aborted); manualEdge(CLK := ManualExit);
IF e.Q THEN
 Total := Total + 1;
 IF Accepted THEN OK := OK + 1; ELSE NOK := NOK + 1; END_IF;
 LastCycle := Cycle;
 SumMs := SumMs + TIME_TO_LREAL(Cycle);
 AverageCycle := LREAL_TO_TIME(SumMs / UDINT_TO_LREAL(Total));
END_IF;
IF a.Q THEN Discarded := Discarded + 1; END_IF;
IF manualEdge.Q THEN ManualExited := ManualExited + 1; END_IF;
