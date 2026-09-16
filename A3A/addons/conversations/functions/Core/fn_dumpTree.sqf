#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Debug helper: pretty-prints a parsed conversation tree to the clipboard and returns it
    as a string. For eyeballing fn_getTree output from the debug console.

        ["TestConversation"] call A3A_conversations_fnc_dumpTree;

    Arguments:
    <STRING> Conversation class name

    Return Value:
    <STRING> The formatted dump ("" if the conversation was not found)

    Scope: Any
    Environment: Any
    Public: No
*/

params [["_convName", "", [""]]];

private _tree = [_convName] call A3A_conversations_fnc_getTree;
if (count _tree == 0) exitWith {
    systemChat format ["dumpTree: no such conversation '%1'", _convName];
    ""
};

private _fnc_dash = { if (_this isEqualTo "" || {_this isEqualTo []}) then { "-" } else { _this } };

private _lines = [
    format ["=== %1 ===", _tree get "name"],
    format ["ambient=%1  root=%2  maxDistance=%3  cooldown=%4",
        _tree get "ambient", _tree get "root", _tree get "maxDistance", _tree get "cooldown"]
];

{
    private _n = _y;
    _lines pushBack format ["  [%1]", _x];
    if (count (_n get "text") > 0) then { _lines pushBack format ["      text : %1", _n get "text"] };
    _lines pushBack format ["      resp : %1", (_n get "response") call _fnc_dash];
    if (count (_n get "textAlt") > 0) then { _lines pushBack format ["      textAlt : %1", _n get "textAlt"] };
    if (count (_n get "responseAlt") > 0) then { _lines pushBack format ["      respAlt : %1", _n get "responseAlt"] };
    _lines pushBack format ["      opts : %1   goto : %2   exit : %3   repeatable : %4",
        _n get "options", (_n get "goto") call _fnc_dash, _n get "exit", _n get "repeatable"];
    if ((_n get "tag") isNotEqualTo "") then {
        _lines pushBack format ["      tag : %1 %2", _n get "tag", _n get "tagColor"];
    };
    if ((_n get "speaker") != 0 || {(_n get "duration") != 0}) then {
        _lines pushBack format ["      speaker : %1   duration : %2", _n get "speaker", _n get "duration"];
    };
    private _codeInfo = [];
    {
        _x params ["_field", "_defStr"];
        private _v = str (_n get _field);
        if (_v != _defStr) then { _codeInfo pushBack format ["%1=%2", _field, _v] };
    } forEach [["condition", "{true}"], ["requirement", "{true}"], ["onSelect", "{}"], ["generator", "{}"], ["responseArgs", "{}"]];
    if (count _codeInfo > 0) then { _lines pushBack format ["      code : %1", _codeInfo joinString "   |   "] };
} forEach (_tree get "nodes");

private _out = _lines joinString endl;
copyToClipboard _out;
systemChat format ["dumpTree: '%1' -> clipboard (%2 nodes)", _convName, count (_tree get "nodes")];
_out
