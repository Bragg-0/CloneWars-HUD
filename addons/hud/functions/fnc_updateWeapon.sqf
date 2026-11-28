#include "..\script_component.hpp"
/* ----------------------------------------------------------------------------
Function: cwh_hud_fnc_updateWeapon
Description:
    Updates the weapon element (icon, name, ammo, magazines, fire mode).
    Colors are applied by fnc_updateColor.

Parameters:
    <NONE>

Returns:
    <NONE>

Author:
    Bragg
---------------------------------------------------------------------------- */

// Crew: weapon of the player's turret (pilot guns for the pilot, turret for a gunner)
private _vehicle = objectParent player;
private _turret = [];
private _state = if (GVAR(isCrew)) then {
    _turret = _vehicle unitTurret player;
    weaponState [_vehicle, _turret]
} else {
    weaponState player
};
_state params [["_weapon", ""], ["_muzzle", ""], ["_mode", ""], ["_magazine", ""], ["_ammo", 0]];

// Crew without the vehicle block: the vanilla vehicle info already shows the vehicle weapon
// Crew: vehicle weapons without magazine (horn) are not shown
if (!GVAR(showWeapon) || {GVAR(isCrew) && {!GVAR(vehicleBlock) || {_magazine == ""}}} || {_weapon == ""}) exitWith {
    {
        _x ctrlShow false;
    } forEach CWH_CTRL_WEAPON;
    GVAR(fireModeLevel) = 0;
    GVAR(ammoEmpty) = false;
    GVAR(ammoLow) = false;
};

{
    _x ctrlShow true;
} forEach CWH_CTRL_WEAPON;

([_weapon, _muzzle, _mode, _magazine] call FUNC(getWeaponInfo)) params ["_icon", "_name", "_capacity", "_magazineIcon", "_fireModeLevel"];

CWH_CTRL_WEAPON_ICON ctrlSetText _icon;
CWH_CTRL_WEAPON_INFO ctrlSetText _name;

// Empty: full red bar. Low (threshold in the settings, 0 = disabled): orange warning
private _wasEmpty = GVAR(ammoEmpty);
private _wasLow = GVAR(ammoLow);
GVAR(ammoEmpty) = _ammo == 0;
GVAR(ammoLow) = !GVAR(ammoEmpty) && {_capacity > 1} && {_ammo / _capacity <= GVAR(lowAmmoThreshold)};

if (GVAR(ammoEmpty) && {!_wasEmpty}) then {
    ["alert"] call FUNC(playSound);
};
if (GVAR(ammoLow) && {!_wasLow}) then {
    ["warning"] call FUNC(playSound);
};
CWH_CTRL_WEAPON_BULLET_COUNT progressSetPosition ([_ammo / _capacity, 1] select GVAR(ammoEmpty));
CWH_CTRL_WEAPON_AMMO ctrlSetText str _ammo;

CWH_CTRL_WEAPON_MAGAZINE_ICON ctrlSetText _magazineIcon;
// Spare magazines (the turret list includes the loaded one)
private _spare = if (GVAR(isCrew)) then {
    (({_x == _magazine} count (_vehicle magazinesTurret _turret)) - 1) max 0
} else {
    {_x == _magazine} count magazines player
};
CWH_CTRL_WEAPON_MAGAZINE_COUNT ctrlSetText str _spare;

GVAR(fireModeLevel) = _fireModeLevel;
