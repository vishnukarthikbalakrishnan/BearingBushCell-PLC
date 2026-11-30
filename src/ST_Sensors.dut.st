TYPE ST_Sensors : STRUCT
 Available : BOOL; AtStation : BOOL; PartPresent : BOOL; ExitDetected : BOOL;
 ClampClosed : BOOL; ClampOpen : BOOL := TRUE; PressHome : BOOL := TRUE; PressExtended : BOOL;
 MeasurementValid : BOOL; ForceN : REAL; DepthMm : REAL; Location : INT;
END_STRUCT END_TYPE
