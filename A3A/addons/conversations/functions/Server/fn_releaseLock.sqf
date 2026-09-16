#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Server-side: clears the global conversation lock (A3A_conv_busy). Called on the player's
    behalf when their conversation ends (close, player death, NPC death). A release is honoured
    only from the current holder, or from anyone when the recorded holder is already stale
    (disconnected / dead) - a passing _player of objNull forces the clear.

    Arguments:
    <OBJECT> The NPC (unused; kept for call-site symmetry with requestLock)
    <OBJECT> The player releasing the lock (default objNull = force)

    Return Value: nil

    Scope: Server
    Environment: Unscheduled, server
    Public: No
*/

params [["_npc", objNull, [objNull]], ["_player", objNull, [objNull]]];

private _holder = missionNamespace getVariable ["A3A_conv_busy", objNull];
if (isNull _holder) exitWith {};

if (!isNull _player && {_holder isNotEqualTo _player} && {_holder in allPlayers} && {alive _holder}) exitWith {
    Debug_2("releaseLock: %1 may not release a lock held by %2", _player, _holder);
};

missionNamespace setVariable ["A3A_conv_busy", objNull, true];
Debug_1("releaseLock: lock cleared (was %1)", _holder);
