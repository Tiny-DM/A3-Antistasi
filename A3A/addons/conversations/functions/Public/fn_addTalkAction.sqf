#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Adds the "talk" scroll action for a conversation onto an NPC, once. Idempotent: a repeat
    call for a conversation already on the NPC is a no-op (matched by the action's display
    name). The action asks the server for the conversation lock; the server calls
    openConversation back on grant.

    Modelled on A3A_Logistics_fnc_addAction - meant to be remoteExec'd globally with a string
    JIP key so late joiners get the action too:

        [_npc, _conv] remoteExec ["A3A_conversations_fnc_addTalkAction", 0, "A3A_conv_" + netId _npc];

    Pair with fn_removeTalkAction (global) plus remoteExec ["", "A3A_conv_" + netId _npc] to
    drop the queued JIP message.

    Arguments:
    <OBJECT> The NPC
    <STRING> Conversation class name

    Return Value: nil

    Scope: Clients
    Environment: Any
    Public: Yes
*/

params [["_npc", objNull, [objNull]], ["_conv", "", [""]]];

if (!hasInterface) exitWith {};
if (isNull _npc || {_conv isEqualTo ""}) exitWith { Error("addTalkAction: bad arguments") };

private _cfg = missionConfigFile >> "A3A" >> "Conversations" >> _conv;
if !(isClass _cfg) then { _cfg = configFile >> "A3A" >> "Conversations" >> _conv };
if !(isClass _cfg) exitWith { Error_1("addTalkAction: no such conversation '%1'", _conv) };

private _label = getText (_cfg >> "displayName");
if (_label isEqualTo "") then { _label = "Talk" };

private _actionNames = (actionIDs _npc) apply { (_npc actionParams _x) param [0, ""] };
if (_label in _actionNames) exitWith {};

private _id = _npc addAction [
    _label,
    {
        params ["_target", "_caller", "_actionId", "_conv"];
        [_target, _caller, _conv] remoteExec ["A3A_conversations_fnc_requestLock", 2];
    },
    _conv,
    1.5,
    true,
    true,
    "",
    "private _h = missionNamespace getVariable ['A3A_conv_busy', objNull]; (isNull _h || {!(_h in allPlayers)} || {!alive _h}) && {alive _target}",
    3
];

private _ids = _npc getVariable ["A3A_conv_talkActionIds", createHashMap];
_ids set [_conv, _id];
_npc setVariable ["A3A_conv_talkActionIds", _ids];
