#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Removes a talk action added by fn_addTalkAction. With no conversation name, removes every
    talk action this machine put on the NPC. Safe to call on an NPC that has none.

    Counterpart to fn_addTalkAction; remoteExec it the same way (global, string JIP key) and
    follow with remoteExec ["", "A3A_conv_" + netId _npc] to clear the queued add.

    Arguments:
    <OBJECT> The NPC
    <STRING> Conversation class name, or "" for all (default "")

    Return Value: nil

    Scope: Clients
    Environment: Any
    Public: Yes
*/

params [["_npc", objNull, [objNull]], ["_conv", "", [""]]];

if (!hasInterface) exitWith {};
if (isNull _npc) exitWith {};

private _ids = _npc getVariable ["A3A_conv_talkActionIds", createHashMap];

if (_conv isEqualTo "") exitWith {
    { _npc removeAction _y } forEach _ids;
    _npc setVariable ["A3A_conv_talkActionIds", createHashMap];
};

private _id = _ids getOrDefault [_conv, -1];
if (_id < 0) exitWith {};
_npc removeAction _id;
_ids deleteAt _conv;
_npc setVariable ["A3A_conv_talkActionIds", _ids];
