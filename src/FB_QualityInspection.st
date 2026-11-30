FUNCTION_BLOCK FB_QualityInspection
VAR_INPUT Evaluate : BOOL; Valid : BOOL; AssemblyComplete : BOOL; ForceN : REAL; DepthMm : REAL; Cfg : ST_Config; Clear : BOOL; END_VAR
VAR_OUTPUT Accepted : BOOL; Evaluated : BOOL; Reason : INT;
 StoredForceN : REAL; StoredDepthMm : REAL; StoredValid : BOOL; StoredAssemblyComplete : BOOL; END_VAR
// @implementation
IF Clear THEN Accepted := FALSE; Evaluated := FALSE; Reason := 0; StoredForceN := 0; StoredDepthMm := 0; StoredValid := FALSE; StoredAssemblyComplete := FALSE;
ELSIF Evaluate THEN
 Evaluated := TRUE;
 StoredForceN := ForceN; StoredDepthMm := DepthMm; StoredValid := Valid; StoredAssemblyComplete := AssemblyComplete;
 Accepted := Valid AND AssemblyComplete AND (ForceN >= Cfg.ForceMin) AND (ForceN <= Cfg.ForceMax) AND (DepthMm >= Cfg.DepthMin) AND (DepthMm <= Cfg.DepthMax);
 IF NOT Valid THEN Reason := 1;
 ELSIF NOT AssemblyComplete THEN Reason := 2;
 ELSIF (ForceN < Cfg.ForceMin) OR (ForceN > Cfg.ForceMax) THEN Reason := 3;
 ELSIF (DepthMm < Cfg.DepthMin) OR (DepthMm > Cfg.DepthMax) THEN Reason := 4;
 ELSE Reason := 0; END_IF;
END_IF;
