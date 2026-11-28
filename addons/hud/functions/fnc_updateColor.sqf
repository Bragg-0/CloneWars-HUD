#include "..\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: cwh_hud_fnc_updateColor
Description:
    Applies the HUD color (or the RGB cycle) to the colored elements.

Parameters:
    <NONE>

Returns:
    <NONE>

Author:
    Bragg
---------------------------------------------------------------------------- */

private _color = GVAR(color);

if (GVAR(enableRGB)) then {
    private _hue = diag_tickTime % 6; // Full cycle in 6 seconds
    _color = [
        ((abs (_hue - 3) - 1) max 0) min 1,
        ((2 - abs (_hue - 2)) max 0) min 1,
        ((2 - abs (_hue - 4)) max 0) min 1,
        _color select 3
    ];
};

// Color currently displayed, also used by the squad markers
GVAR(currentColor) = _color;

{
    _x ctrlSetTextColor _color;
} forEach CWH_CTRL_COLORED;

// Ammo: red when empty, blinking orange when low
private _barColor = _color;
private _counterColor = [CWH_COLOR_WHITE];
if (GVAR(ammoEmpty)) then {
    _barColor = [CWH_COLOR_EMPTY];
    _counterColor = [CWH_COLOR_EMPTY];
} else {
    if (GVAR(ammoLow)) then {
        _barColor = [CWH_COLOR_WARNING];
        _counterColor = [[CWH_COLOR_WARNING_DIM], [CWH_COLOR_WARNING]] select CWH_BLINK_ON;
    };
};
CWH_CTRL_WEAPON_BULLET_COUNT ctrlSetTextColor _barColor;
CWH_CTRL_WEAPON_AMMO ctrlSetTextColor _counterColor;

// Health: red when critical, orange on warning (pain, exhaustion)
CWH_CTRL_HEALTH_BAR_1 ctrlSetTextColor ([_color, [CWH_COLOR_EMPTY]] select GVAR(healthRow1Low));
CWH_CTRL_HEALTH_VALUE_1 ctrlSetTextColor ([[CWH_COLOR_WHITE], [CWH_COLOR_EMPTY]] select GVAR(healthRow1Low));
CWH_CTRL_HEALTH_BAR_2 ctrlSetTextColor ([_color, [CWH_COLOR_WARNING]] select GVAR(healthRow2Warning));
CWH_CTRL_HEALTH_VALUE_2 ctrlSetTextColor ([[CWH_COLOR_WHITE], [CWH_COLOR_WARNING]] select GVAR(healthRow2Warning));

// Vehicle components: HUD color when fine, orange when damaged, red when (nearly) destroyed
{
    private _damage = (GVAR(vehicleComponents) param [_forEachIndex, ["", 0]]) select 1;
    _x ctrlSetBackgroundColor (switch (true) do {
        case (_damage >= 0.9): {[CWH_COLOR_EMPTY]};
        case (_damage >= 0.3): {[CWH_COLOR_WARNING]};
        default {(_color select [0, 3]) + [0.45]};
    });
} forEach CWH_CTRL_VEHICLE_COMPONENTS;

// Radio rows: green while transmitting, amber while receiving (frame and indicator)
{
    _x params ["_frame", "", "", "_indicator"];
    switch (GVAR(radioStates) param [_forEachIndex, 0]) do {
        case CWH_RADIO_TRANSMITTING: {
            _frame ctrlSetTextColor [CWH_COLOR_SUCCESS];
            _indicator ctrlSetBackgroundColor [CWH_COLOR_SUCCESS];
        };
        case CWH_RADIO_RECEIVING: {
            _frame ctrlSetTextColor [CWH_COLOR_WAYPOINT];
            _indicator ctrlSetBackgroundColor [CWH_COLOR_WAYPOINT];
        };
        default {
            _indicator ctrlSetBackgroundColor [CWH_COLOR_DISABLED];
        };
    };
} forEach CWH_CTRL_RADIO_ROWS;

{
    _x ctrlSetBackgroundColor ([[CWH_COLOR_DISABLED], _color] select (_forEachIndex < GVAR(fireModeLevel)));
} forEach CWH_CTRL_FIREMODES;
