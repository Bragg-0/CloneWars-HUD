#include "..\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: cwh_hud_fnc_updateVehicle
Description:
    Updates the vehicle block, shown to the crew (pilot, driver, gunner,
    commander) in place of the vanilla vehicle info:
    - vehicle name and speed
    - fuel, then altitude and vertical speed (aircraft) or engine and lights
    - one box per component (hull, engine, fuel tank, wheels, tracks, turret,
      gun, avionics, rotors) colored by its damage, see fnc_updateColor

Parameters:
    <NONE>

Returns:
    <NONE>

Author:
    Bragg
---------------------------------------------------------------------------- */

if (!GVAR(vehicleBlock)) exitWith {
    {
        _x ctrlShow false;
    } forEach CWH_CTRL_VEHICLE;
};

private _vehicle = objectParent player;

{
    _x ctrlShow true;
} forEach CWH_CTRL_VEHICLE;

CWH_CTRL_VEHICLE_NAME ctrlSetText getText (configOf _vehicle >> "displayName");
CWH_CTRL_VEHICLE_SPEED ctrlSetText str (round abs speed _vehicle);

CWH_CTRL_VEHICLE_LINE_1 ctrlSetText format ["%1 %2%3", LLSTRING(vehicle_fuel), round (fuel _vehicle * 100), "%"];
if (_vehicle isKindOf "Air") then {
    private _verticalSpeed = (velocity _vehicle) select 2;
    CWH_CTRL_VEHICLE_LINE_2 ctrlSetText format ["ALT %1 m", round ((getPos _vehicle) select 2)];
    CWH_CTRL_VEHICLE_LINE_3 ctrlSetText format ["%1%2 m/s", ["", "+"] select (_verticalSpeed > 0), (round (_verticalSpeed * 10)) / 10];
} else {
    CWH_CTRL_VEHICLE_LINE_2 ctrlSetText ([LLSTRING(vehicle_engineOff), LLSTRING(vehicle_engineOn)] select isEngineOn _vehicle);
    CWH_CTRL_VEHICLE_LINE_3 ctrlSetText (["", LLSTRING(vehicle_lightsOn)] select isLightOn _vehicle);
};

// Components: the worst damage of the hit points of each category present on the vehicle
getAllHitPointsDamage _vehicle params [["_hitPoints", []], "", ["_damages", []]];
private _components = [];
{
    _x params ["_label", "_keywords"];
    private _damage = -1;
    {
        private _name = toLowerANSI _x;
        if (_keywords findIf {_x in _name} != -1) then {
            _damage = _damage max (_damages select _forEachIndex);
        };
    } forEach _hitPoints;
    if (_damage >= 0) then {
        _components pushBack [_label, _damage];
    };
} forEach [
    ["HULL", ["hithull", "hitbody"]],
    ["ENG", ["hitengine"]],
    ["FUEL", ["hitfuel"]],
    ["WHL", ["wheel"]],
    ["TRK", ["track"]],
    ["TUR", ["hitturret"]],
    ["GUN", ["hitgun"]],
    ["AVN", ["hitavionics"]],
    ["RTR", ["rotor"]]
];
_components resize ((count _components) min CWH_VEHICLE_COMPONENT_MAX);
GVAR(vehicleComponents) = _components;

{
    private _component = _components param [_forEachIndex, []];
    if (_component isEqualTo []) then {
        _x ctrlShow false;
    } else {
        _x ctrlSetText (_component select 0);
    };
} forEach CWH_CTRL_VEHICLE_COMPONENTS;
