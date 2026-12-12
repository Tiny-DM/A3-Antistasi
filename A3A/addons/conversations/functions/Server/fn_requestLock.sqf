#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Server-side arbiter for the single global conversation lock (A3A_conv_busy, a public
    variable holding the player who is currently in a conversation). The lock is granted when
    it is free, or stolen when its holder has disconnected or died - so no timeout is needed.
    On grant the lock is published and openConversation is called back on the requester; on
    refusal the requester gets a busy hint.

    Arguments:
    <OBJECT> The NPC
    <OBJECT> The requesting player
    <STRING> Conversation class name

    Return Value:
    <BOOL> True if the lock was granted

    Scope: Server
    Environment: Unscheduled, server
    Public: No
*/

params [["_npc", objNull, [objNull]], ["_player", objNull, [objNull]], ["_conv", "", [""]]];

if (isNull _player) exitWith { false };
if (isNull _npc || {_conv isEqualTo ""}) exitWith { Error("requestLock: bad arguments"); false };

private _holder = missionNamespace getVariable ["A3A_conv_busy", objNull];
if (!isNull _holder && {_holder in allPlayers} && {alive _holder}) exitWith {
    Debug_2("requestLock: %1 refused, lock held by %2", _player, _holder);
    if (_holder isNotEqualTo _player) then {
        [localize "STR_A3A_conv_title", format [localize "STR_A3A_conv_busy", name _npc]] remoteExec ["A3A_fnc_customHint", _player];
    };
    false
};

missionNamespace setVariable ["A3A_conv_busy", _player, true];
Debug_2("requestLock: granted to %1 for %2", _player, _npc);
[_npc, _player, _conv] remoteExec ["A3A_conversations_fnc_openConversation", _player];
true
