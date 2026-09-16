#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Debug console helper: open a conversation with whatever person you are looking at. Goes
    through the server lock, same as the real talk action.

        [] call A3A_conversations_fnc_debugStart;                         // TestConversation, cursorTarget
        ["TestConversation", cursorTarget] call A3A_conversations_fnc_debugStart;

    Arguments:
    <STRING> Conversation class name (default "TestConversation")
    <OBJECT> NPC (default: cursorObject, falling back to cursorTarget)

    Return Value: nil

    Scope: Client
    Environment: Scheduled
    Public: No
*/

params [["_conv", "TestConversation", [""]], ["_npc", objNull, [objNull]]];

if (isNull _npc) then { _npc = cursorObject };
if (isNull _npc) then { _npc = cursorTarget };
if (isNull _npc) exitWith { systemChat "debugStart: no object under the cursor" };
if !(_npc isKindOf "CAManBase") exitWith { systemChat "debugStart: that is not a person" };

systemChat format ["debugStart: '%1' with %2", _conv, name _npc];
[_npc, player, _conv] remoteExec ["A3A_conversations_fnc_requestLock", 2]
