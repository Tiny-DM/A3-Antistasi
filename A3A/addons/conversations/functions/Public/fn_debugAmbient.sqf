#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Debug console helper: play an ambient conversation between the two people nearest you.
    Routes through the server, the same entry point a real trigger uses.

        [] call A3A_conversations_fnc_debugAmbient;                        // TestAmbient
        ["TestAmbient", 30] call A3A_conversations_fnc_debugAmbient;

    Arguments:
    <STRING> Conversation class name (default "TestAmbient")
    <NUMBER> Hearing radius in metres (default 30)

    Return Value: nil

    Scope: Client
    Environment: Scheduled
    Public: No
*/

params [["_conv", "TestAmbient", [""]], ["_radius", 30, [0]]];

private _units = (player nearEntities [["CAManBase"], 50]) select { alive _x && {_x != player} };
if (count _units < 2) exitWith { systemChat "debugAmbient: need two people within 50m of you" };
_units = [_units, [], { player distance _x }, "ASCEND"] call BIS_fnc_sortBy;
private _pair = [_units select 0, _units select 1];

systemChat format ["debugAmbient: '%1' between %2 and %3", _conv, name (_pair select 0), name (_pair select 1)];
[_conv, _pair, _radius] remoteExec ["A3A_conversations_fnc_playAmbient", 2];
