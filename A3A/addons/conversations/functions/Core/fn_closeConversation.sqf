#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Ends the active session: fires the conversation's onClose, writes the visited set and the
    state scratch map back onto the NPC (A3A_conv_progress), and clears A3A_conv_activeSession.

    Does not touch the display - it is called from the dialog's onUnload, by which point the
    display is already going away. Releases the global lock (A3A_conv_busy) and broadcasts the
    progress write so a reopen from any machine picks up where this one left off.

    Arguments: none

    Return Value: nil

    Scope: Client
    Environment: Any
    Public: No
*/

private _session = missionNamespace getVariable "A3A_conv_activeSession";
if (isNil "_session") exitWith {};

private _npc    = _session get "npc";
private _player = _session get "player";
private _state  = _session get "state";
private _tree   = _session get "tree";

private _onClose = _tree get "onClose";
if (_onClose isNotEqualTo {}) then { [_npc, _player, _state] call _onClose };

if (!isNull _npc) then {
    private _stateArr = keys _state apply { [_x, _state get _x] };
    _npc setVariable ["A3A_conv_progress", [_session get "visited", _stateArr], true];
};

[_npc, _player] remoteExec ["A3A_conversations_fnc_releaseLock", 2];

missionNamespace setVariable ["A3A_conv_activeSession", nil];
Debug_1("closeConversation: ended session with %1", _npc);
