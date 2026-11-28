#include "..\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: cwh_hud_fnc_getSeat
Description:
    Returns the kind of seat the local player occupies.

Parameters:
    <NONE>

Returns:
    "foot", "passenger" (cargo or FFV seat), "driver" (pilot or driver), "gunner" (turret, copilot) or "commander" <STRING>

Author:
    Bragg
---------------------------------------------------------------------------- */

private _vehicle = objectParent player;
if (isNull _vehicle) exitWith {"foot"};

private _index = fullCrew [_vehicle, "", false] findIf {(_x select 0) == player};
if (_index == -1) exitWith {"passenger"};

(fullCrew [_vehicle, "", false] select _index) params ["", "_role", "", "", "_personTurret"];

switch (toLowerANSI _role) do {
    case "driver": {"driver"};
    case "commander": {"commander"};
    case "gunner": {"gunner"};
    // Firing from vehicle seats are passengers, the other turrets (copilot, door gunner...) are crew
    case "turret": {["gunner", "passenger"] select _personTurret};
    default {"passenger"};
}
