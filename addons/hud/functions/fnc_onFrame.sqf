#include "..\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: cwh_hud_fnc_onFrame
Description:
    Per-frame handler: decides whether the HUD is drawn and refreshes it.
    Cheap elements (compass, colors) are refreshed every frame, the others
    every CWH_SLOW_UPDATE_INTERVAL seconds.

Parameters:
    <NONE>

Returns:
    <NONE>

Author:
    Bragg
---------------------------------------------------------------------------- */

// Mission start, respawn, team switch, selectPlayer...
if (player isNotEqualTo GVAR(unit)) then {
    [player, GVAR(unit)] call FUNC(onPlayerChanged);
};

private _type = [headgear player] call FUNC(getHelmetType);

// Seat in a vehicle: drives the visibility (vehicle setting) and the vehicle block
GVAR(seat) = [] call FUNC(getSeat);
GVAR(isCrew) = !(GVAR(seat) in ["foot", "passenger"]);
GVAR(vehicleBlock) = GVAR(isCrew) && {GVAR(showVehicle)};

// Power state: HUD enabled with a compatible helmet. Unlike the visibility, it does not change
// with the camera or the vehicle seat, so the on / off sounds are not played all the time.
private _powered = GVAR(enabled) && {_type != ""} && {alive player};
if (_powered isNotEqualTo GVAR(powered)) then {
    GVAR(powered) = _powered;
    if (GVAR(featureCamera) == "") then {
        [["shutdown", "boot"] select _powered] call FUNC(playSound);
    };
};

if !([_type] call FUNC(shouldShow)) exitWith {
    if (GVAR(visible)) then {
        [] call FUNC(hide);
    };
};

// (Re)creates the display if needed, e.g. after loading a savegame
if (isNull ([] call FUNC(getDisplay))) exitWith {};

if (!GVAR(visible) || {_type != GVAR(type)}) then {
    [_type] call FUNC(show);
};

// Screen resolution, interface size or display settings changed (or new display): recompute the layout.
// Done before anything is drawn, the compass and the notifications use its results.
private _layoutKey = [safeZoneW, safeZoneH, getResolution select 0, getResolution select 1, GVAR(scale), GVAR(opacity), GVAR(compassScale), GVAR(radioPosition), GVAR(font), GVAR(vehicleBlock)];
if (_layoutKey isNotEqualTo GVAR(layoutKey)) then {
    GVAR(layoutKey) = _layoutKey;
    [] call FUNC(layout);
};

[] call FUNC(updateCompass);

if (diag_tickTime >= GVAR(nextSlowUpdate)) then {
    GVAR(nextSlowUpdate) = diag_tickTime + CWH_SLOW_UPDATE_INTERVAL;

    [] call FUNC(updateVehicle);
    [] call FUNC(updateWeapon);
    [] call FUNC(updateGrenade);
    [] call FUNC(updateHealth);
    [] call FUNC(updateSquad);
    [] call FUNC(updateRadio);

    // Only on change: showing the compass group shows again every control inside it,
    // including the hidden graduations and markers
    {
        if (ctrlShown _x isNotEqualTo GVAR(showHeading)) then {
            _x ctrlShow GVAR(showHeading);
        };
    } forEach CWH_CTRL_DIR;

    CWH_CTRL_SUNFILTER ctrlShow GVAR(sunFilter);
    CWH_CTRL_CRACK ctrlShow (player getVariable [QGVAR(broken), false]);

    // Vanilla weapon / vehicle info: hidden while our weapon or vehicle block replaces it, in its original state otherwise.
    // Checked continuously as it can be changed behind our back (mission init, other scripts).
    private _shownHUD = shownHUD;
    private _replaced = [GVAR(showWeapon), GVAR(vehicleBlock)] select GVAR(isCrew);
    private _showVanillaInfo = !_replaced && {GVAR(savedInfo)};
    if ((_shownHUD select 1) isNotEqualTo _showVanillaInfo) then {
        _shownHUD set [1, _showVanillaInfo];
        showHUD _shownHUD;
    };
};

[] call FUNC(updateColor);
[] call FUNC(updateNotifications);

// Boot sequence, glitch
if (GVAR(animating)) then {
    [] call FUNC(animate);
};
