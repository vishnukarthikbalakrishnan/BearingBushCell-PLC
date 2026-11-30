TYPE ST_Config : STRUCT
 Transport : TIME := T#2s; ClampClose : TIME := T#500ms; PressExtend : TIME := T#1s;
 PressRetract : TIME := T#800ms; ClampOpen : TIME := T#500ms; Unload : TIME := T#1500ms;
 PartTimeout : TIME := T#3s; TransportTimeout : TIME := T#4s; ClampTimeout : TIME := T#2s;
 PressTimeout : TIME := T#3s; UnloadTimeout : TIME := T#3s;
 ForceMin : REAL := 1500; ForceMax : REAL := 2500;
 DepthMin : REAL := 9.8; DepthMax : REAL := 10.2;
END_STRUCT END_TYPE
