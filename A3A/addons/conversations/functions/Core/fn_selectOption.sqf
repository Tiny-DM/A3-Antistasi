#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Applies a chosen option to the session:
      - runs onSelect (first visit only, unless the node is repeatable)
      - records the visit
      - resolves the response into session "pendingLines" / "pendingEcho" / "pendingSpeaker"
      - sets "lastOutcome": "exit" | "goto" | "descend" | "return", and moves "current" /
        "stack" accordingly

    The synthetic "__back" entry never reaches here - the dialog controller handles it.

    Arguments:
    <HASHMAP> The active session
    <HASHMAP> The chosen option entry from fn_buildOptions

    Return Value:
    <BOOL> True if applied; false if the option was disabled

    Scope: Any
    Environment: Any
    Public: No
*/

params ["_session", "_option"];

if !(_option getOrDefault ["enabled", true]) exitWith { false };

private _node    = _option get "node";
private _name    = _option get "name";
private _npc     = _session get "npc";
private _player  = _session get "player";
private _state   = _session get "state";
private _visited = _session get "visited";

private _firstVisit = !(_name in _visited);
if (_firstVisit || {_node getOrDefault ["repeatable", false]}) then {
    private _onSelect = _node getOrDefault ["onSelect", {}];
    if (_onSelect isNotEqualTo {}) then { [_npc, _player, _state] call _onSelect };
};
if (_firstVisit) then { _visited pushBackUnique _name };

private _lines = [_node, _npc, _player, _state] call A3A_conversations_fnc_resolveLines;
_session set ["pendingLines", _lines];
_session set ["pendingEcho", +_lines];   // separate copy - the two queues drain independently
_session set ["pendingSpeaker", _npc];

private _outcome = "return";
switch (true) do {
    case (_node getOrDefault ["exit", false]): {
        _outcome = "exit";
    };
    case ((_node getOrDefault ["goto", ""]) isNotEqualTo ""): {
        _session set ["current", _node get "goto"];
        _session set ["stack", []];
        _outcome = "goto";
    };
    case (count (_node getOrDefault ["options", []]) > 0
        || {(_node getOrDefault ["generator", {}]) isNotEqualTo {}}): {
        (_session get "stack") pushBack (_session get "current");
        _session set ["current", _name];
        _outcome = "descend";
    };
    // default: leaf - "current" unchanged, player returns to the same list
};

_session set ["lastOutcome", _outcome];
true
