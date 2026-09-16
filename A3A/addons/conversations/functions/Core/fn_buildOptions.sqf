#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Builds the option list for the session's current node: static children plus generator
    output, dropping anything whose condition is false, each decorated with whether its
    requirement passes (enabled), whether it has been visited, and a resolved label. Sorted
    by priority ascending, ties keeping declaration order. When the navigation stack is
    non-empty a synthetic "__back" entry is appended as the last option.

    Arguments:
    <HASHMAP> The active session

    Return Value:
    <ARRAY> of option hashmaps, each with keys:
        "node"     - the underlying node hashmap ("__back" carries an empty one)
        "name"     - node name
        "label"    - resolved player-line text
        "tag" / "tagColor"
        "enabled"  - bool, requirement result
        "visited"  - bool

    Scope: Any
    Environment: Any
    Public: No
*/

params ["_session"];

private _tree    = _session get "tree";
private _nodes   = _tree get "nodes";
private _npc     = _session get "npc";
private _player  = _session get "player";
private _state   = _session get "state";
private _visited = _session get "visited";

private _currentNode = _nodes get (_session get "current");
if (isNil "_currentNode") exitWith {
    Error_1("buildOptions: current node '%1' does not exist", _session get "current");
    []
};

// candidate node hashmaps: declared children, then generator output
private _candidates = [];
{
    private _child = _nodes get _x;
    if (isNil "_child") then { continue };   // dangling link, already logged at parse time
    _candidates pushBack _child;
} forEach (_currentNode get "options");

private _genCode = _currentNode getOrDefault ["generator", {}];
if (_genCode isNotEqualTo {}) then {
    private _generated = [_npc, _player, _state] call _genCode;
    if (_generated isEqualType []) then {
        { if (_x isEqualType createHashMap) then { _candidates pushBack _x } } forEach _generated;
    } else {
        Error_1("buildOptions: generator for '%1' did not return an array", _session get "current");
    };
};

// filter by condition, decorate, keep a sort key
private _decorated = [];
{
    private _entry = _x;
    private _condCode = _entry getOrDefault ["condition", {true}];
    if !([_npc, _player, _state] call _condCode) then { continue };

    private _name = _entry getOrDefault ["name", ""];
    private _opt = createHashMapFromArray [
        ["node", _entry],
        ["name", _name],
        ["label", [_entry, "text", _npc, _player, _state] call A3A_conversations_fnc_resolveText],
        ["tag", _entry getOrDefault ["tag", ""]],
        ["tagColor", _entry getOrDefault ["tagColor", [1,1,1,1]]],
        ["enabled", [_npc, _player, _state] call (_entry getOrDefault ["requirement", {true}])],
        ["visited", _name in _visited]
    ];
    _decorated pushBack [(_entry getOrDefault ["priority", 0]) * 100000 + _forEachIndex, _opt];
} forEach _candidates;

private _keys = [];
{ _keys pushBack [_x select 0, _forEachIndex] } forEach _decorated;
_keys sort true;
private _options = _keys apply { (_decorated select (_x select 1)) select 1 };

if (count (_session get "stack") > 0) then {
    _options pushBack (createHashMapFromArray [
        ["node", createHashMap],
        ["name", "__back"],
        ["label", localize "STR_A3A_conv_back"],
        ["tag", ""],
        ["tagColor", [0.7, 0.7, 0.7, 1]],
        ["enabled", true],
        ["visited", false]
    ]);
};

if (_options isEqualTo []) then {
    Error_1("buildOptions: node '%1' produced no options and no way back", _session get "current");
};

_options
