FUNCTION_BLOCK FB_TickTimer
VAR_INPUT Enable : BOOL; PT : TIME; ScanTime : TIME := T#10ms; END_VAR
VAR_OUTPUT Q : BOOL; ET : TIME; END_VAR
// @implementation
// Deterministic software-model timer. Call once per logical scan.
IF NOT Enable THEN ET := T#0ms; Q := FALSE;
ELSE
 IF ET < PT THEN ET := MIN(ET + ScanTime, PT); END_IF;
 Q := ET >= PT;
END_IF;
