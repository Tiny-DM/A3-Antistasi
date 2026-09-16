#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Picks one line from a node's main + alt pool and, for responses, applies responseArgs
    through format. The canonical line and the untranslated variants are pooled together and
    one is chosen at random each call.

    Main pool entries (from getTree's text / response) are a stringtable key, or a nested
    array whose first element is the key (the rest reserved for voiceover paths). An entry
    that starts with "STR_" is localised; anything else (a $STR_ value already resolved on
    config read, or a plain literal) is used verbatim. Alt entries are always verbatim.

    Arguments:
    <HASHMAP> Parsed node
    <STRING>  Which line to resolve: "text" or "response"
    <OBJECT>  The NPC
    <OBJECT>  The player
    <HASHMAP> Session scratch state

    Return Value:
    <STRING> The resolved line ("" if the node has no such line)

    Scope: Any
    Environment: Any
    Public: No
*/

params ["_node", "_key", "_npc", "_player", "_state"];

private _pool = [];
{
    private _entry = _x;
    if (_entry isEqualType []) then { _entry = _entry param [0, ""] };
    if (_entry isEqualTo "") then { continue };
    if (toUpper (_entry select [0, 4]) isEqualTo "STR_") then { _entry = localize _entry };
    _pool pushBack _entry;
} forEach (_node getOrDefault [_key, []]);
{ if (_x isNotEqualTo "") then { _pool pushBack _x } } forEach (_node getOrDefault [_key + "Alt", []]);
if (_pool isEqualTo []) exitWith { "" };

private _line = selectRandom _pool;

if (_key isEqualTo "response") then {
    private _argsCode = _node getOrDefault ["responseArgs", {}];
    if (_argsCode isNotEqualTo {}) then {
        private _args = [_npc, _player, _state] call _argsCode;
        if (_args isEqualType []) then {
            _line = format ([_line] + _args);
        } else {
            Error_1("resolveText: responseArgs for node '%1' did not return an array", _node getOrDefault ["name", "?"]);
        };
    };
};

_line
