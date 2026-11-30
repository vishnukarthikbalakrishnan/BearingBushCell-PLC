TYPE ST_Injection : STRUCT
 MissingPart : BOOL; ConveyorJam : BOOL; StationSensorFailed : BOOL;
 ClampCloseBlocked : BOOL; ClampFeedbackFailed : BOOL; PressExtendBlocked : BOOL;
 PressRetractBlocked : BOOL; ClampOpenBlocked : BOOL; UnloadBlocked : BOOL;
 InvalidMeasurement : BOOL; Contradiction : BOOL;
 ForceN : REAL := 2000.0; DepthMm : REAL := 10.0;
END_STRUCT END_TYPE
