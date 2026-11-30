FUNCTION_BLOCK FB_ModeManager
VAR_INPUT H : ST_HMI; END_VAR
VAR_OUTPUT StartPulse : BOOL; ResetPulse : BOOL; StopActive : BOOL; SelectionChanged : BOOL; END_VAR
VAR startEdge : R_TRIG; resetEdge : R_TRIG; oldManual : BOOL; END_VAR
// @implementation
// Sample edges even when Stop suppresses them: held Start cannot restart.
startEdge(CLK := H.Start); resetEdge(CLK := H.Reset);
StopActive := H.Stop;
SelectionChanged := H.ManualSelected <> oldManual;
oldManual := H.ManualSelected;
ResetPulse := resetEdge.Q AND NOT H.Stop AND NOT SelectionChanged;
StartPulse := startEdge.Q AND NOT H.Stop AND NOT resetEdge.Q AND NOT SelectionChanged;
