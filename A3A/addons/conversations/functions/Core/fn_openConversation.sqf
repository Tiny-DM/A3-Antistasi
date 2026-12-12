#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Starts a conversation session on the local client and opens the dialog. Normally reached
    through fn_requestLock, which has already taken the global lock (A3A_conv_busy) - so every
    failure path here releases it again. fn_debugStart also routes through the lock.

    Progress (the "visited" set and the "state" scratch map) is seeded from the NPC's
    A3A_conv_progress variable, so exploring a tree, closing, and reopening picks up where it
    left off.

    Arguments:
    <OBJECT> The NPC
    <OBJECT> The player (default: player)
    <STRING> Conversation class name

    Return Value:
    <BOOL> True if a session was opened

    Scope: Client
    Environment: Scheduled (opens a dialog)
    Public: No
*/

params [["_npc", objNull, [objNull]], ["_player", player, [objNull]], ["_conv", "", [""]]];

private _fnc_bail = { [_npc, _player] remoteExec ["A3A_conversations_fnc_releaseLock", 2]; false };

if (!hasInterface) exitWith { false };
if (isNull _npc || {_conv isEqualTo ""}) exitWith { Error("openConversation: bad arguments"); call _fnc_bail };
if !(isNil {missionNamespace getVariable "A3A_conv_activeSession"}) exitWith {
    Warning("openConversation: a session is already active");
    false
};

private _tree = [_conv] call A3A_conversations_fnc_getTree;
if (count _tree == 0) exitWith { Error_1("openConversation: '%1' failed to parse", _conv); call _fnc_bail };

private _progress = _npc getVariable ["A3A_conv_progress", [[], []]];
_progress params [["_visited", []], ["_stateArr", []]];
private _state = createHashMapFromArray _stateArr;

if !([_npc, _player, _state] call (_tree get "condition")) exitWith {
    Debug_1("openConversation: '%1' condition is false", _conv);
    call _fnc_bail
};

// seed the greeting's line queue up front, so a multi-line root response works the same as one
// reached through fn_selectOption
private _rootNode = (_tree get "nodes") getOrDefault [_tree get "root", createHashMap];
private _greetingLines = [_rootNode, _npc, _player, _state] call A3A_conversations_fnc_resolveLines;

private _session = createHashMapFromArray [
    ["npc", _npc],
    ["player", _player],
    ["conv", _conv],
    ["tree", _tree],
    ["current", _tree get "root"],
    ["stack", []],
    ["visited", +_visited],
    ["state", _state],
    ["pendingLines", _greetingLines],
    ["pendingEcho", +_greetingLines],
    ["pendingSpeaker", _npc],
    ["renderedLine", ""],
    ["lastOutcome", ""],
    ["renderedEntries", []],
    ["closeAfterAdvance", false]
];
missionNamespace setVariable ["A3A_conv_activeSession", _session];

private _onOpen = _tree get "onOpen";
if (_onOpen isNotEqualTo {}) then { [_npc, _player, _state] call _onOpen };

if (!createDialog "A3A_ConversationDialog") exitWith {
    missionNamespace setVariable ["A3A_conv_activeSession", nil];
    Error("openConversation: createDialog failed");
    call _fnc_bail
};

true
