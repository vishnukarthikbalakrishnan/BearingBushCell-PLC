FUNCTION_BLOCK FB_ConveyorController
VAR_INPUT Request : BOOL; PressHome : BOOL; ClampOpen : BOOL; END_VAR
VAR_OUTPUT Run : BOOL; END_VAR
// @implementation
Run := Request AND PressHome AND ClampOpen;
