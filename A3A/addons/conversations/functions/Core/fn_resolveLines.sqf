#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Resolves a node's reply tree (class Responses, and whatever it nests) into an ordered list of
    [text, duration] pairs, ready to be shown one at a time.

    Every class in the tree is walked the same way: a LEAF (no children) resolves its own
    response/responseAlt/responseArgs through the existing fn_resolveText, so random pools and
    STR_ localisation work exactly as they do elsewhere. A BRANCH (has children) walks its
    children in declaration order, skipping any whose own condition is false - by default only the
    first passing child is used (select), or with sequence = 1 every passing child is used, each
    one resolved (and, if it's itself a branch, recursed into) in turn.

    Arguments:
    <HASHMAP> Parsed node
    <OBJECT>  The NPC
    <OBJECT>  The player
    <HASHMAP> Session scratch state

    Return Value:
    <ARRAY> [[text, duration], ...] - empty if no child's condition matched anywhere along the
            path, or the path resolved to a line with no text

    Scope: Any
    Environment: Any
    Public: No
*/

params ["_node", "_npc", "_player", "_state"];

private _fnc_resolve = {
    params ["_entry"];
    private _children = _entry get "children";
    if (_children isEqualTo []) exitWith {
        private _text = [_entry, "response", _npc, _player, _state] call A3A_conversations_fnc_resolveText;
        if (_text isEqualTo "") exitWith { [] };
        [[_text, _entry get "duration"]]
    };
    private _sequence = _entry get "sequence";
    private _result = [];
    {
        if !([_npc, _player, _state] call (_x get "condition")) then { continue };
        _result append ([_x] call _fnc_resolve);
        if !(_sequence) exitWith {};
    } forEach _children;
    _result
};

[_node get "responses"] call _fnc_resolve
