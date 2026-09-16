#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Parses a conversation config class into a ready-to-run hashmap graph and caches it in
    A3A_conversations_treeCache. Code fields (condition, requirement, onSelect, generator,
    responseArgs, onOpen, onClose) are compiled once, here, with
    "params ['_npc','_player','_state'];" prepended, so callers can always just `call` them.

    text / response are normalised to an array pool here (a bare key becomes a one-element
    pool); fn_resolveText picks one entry and localises it at render time.

    Referential problems (missing root, options[]/goto pointing at nothing) are logged, not
    thrown - a broken node should not take the whole tree down.

    Arguments:
    <STRING> Conversation class name under A3A >> Conversations

    Return Value:
    <HASHMAP> The parsed tree; an empty hashmap if the class was not found

    Scope: Any
    Environment: Any
    Public: No
*/

params [["_convName", "", [""]]];

if (_convName isEqualTo "") exitWith {
    Error("getTree: no conversation name given");
    createHashMap
};

if (isNil "A3A_conversations_treeCache") then { A3A_conversations_treeCache = createHashMap };

private _cached = A3A_conversations_treeCache getOrDefault [_convName, false];
if !(_cached isEqualTo false) exitWith { _cached };

private _cfg = missionConfigFile >> "A3A" >> "Conversations" >> _convName;
if !(isClass _cfg) then { _cfg = configFile >> "A3A" >> "Conversations" >> _convName };
if !(isClass _cfg) exitWith {
    Error_1("getTree: conversation '%1' not found in config", _convName);
    createHashMap
};

private _fnc_code = {
    params ["_src", ["_default", {}]];
    if (_src isEqualTo "") exitWith { _default };
    compile ("params ['_npc', '_player', '_state']; " + _src)
};

// text / response accept a bare stringtable key, a flat list of keys, or a two-deep list
// {{key, voPath, ...}, ...} for later voiceover. Normalise to a list; fn_resolveText picks
// one and, for a nested entry, takes element 0.
private _fnc_textPool = {
    params ["_entry"];
    if (isArray _entry) exitWith { getArray _entry };
    private _s = getText _entry;
    if (_s isEqualTo "") then { [] } else { [_s] }
};

private _rootName = getText (_cfg >> "root");
if (_rootName isEqualTo "") then { _rootName = "root" };

private _maxDistance = getNumber (_cfg >> "maxDistance");
if (_maxDistance isEqualTo 0) then { _maxDistance = 5};

private _tree = createHashMapFromArray [
    ["name", _convName],
    ["npcTitle", getText (_cfg >> "npcTitle")],
    ["ambient", getNumber (_cfg >> "ambient") > 0],
    ["cooldown", getNumber (_cfg >> "cooldown")],
    ["ambientContext", getText (_cfg >> "ambientContext")],
    ["root", _rootName],
    ["maxDistance", _maxDistance],
    ["condition", [getText (_cfg >> "condition"), {true}] call _fnc_code],
    ["onOpen", [getText (_cfg >> "onOpen")] call _fnc_code],
    ["onClose", [getText (_cfg >> "onClose")] call _fnc_code],
    ["nodes", createHashMap]
];

private _nodes = _tree get "nodes";
private _nodeConfigs = "true" configClasses (_cfg >> "Nodes");
if (_nodeConfigs isEqualTo []) then {
    Error_1("getTree: conversation '%1' has no Nodes", _convName);
};

{
    private _nodeCfg = _x;
    private _nodeName = configName _nodeCfg;

    _nodes set [_nodeName, createHashMapFromArray [
        ["name", _nodeName],
        ["text", [_nodeCfg >> "text"] call _fnc_textPool],
        ["textAlt", getArray (_nodeCfg >> "textAlt")],
        ["response", [_nodeCfg >> "response"] call _fnc_textPool],
        ["responseAlt", getArray (_nodeCfg >> "responseAlt")],
        ["responseArgs", [getText (_nodeCfg >> "responseArgs")] call _fnc_code],
        ["options", getArray (_nodeCfg >> "options")],
        ["goto", getText (_nodeCfg >> "goto")],
        ["condition", [getText (_nodeCfg >> "condition"), {true}] call _fnc_code],
        ["requirement", [getText (_nodeCfg >> "requirement"), {true}] call _fnc_code],
        ["tag", getText (_nodeCfg >> "tag")],
        ["tagColor", getArray (_nodeCfg >> "tagColor")],
        ["exit", getNumber (_nodeCfg >> "exit") > 0],
        ["repeatable", getNumber (_nodeCfg >> "repeatable") > 0],
        ["priority", getNumber (_nodeCfg >> "priority")],
        ["speaker", getNumber (_nodeCfg >> "speaker")],
        ["duration", getNumber (_nodeCfg >> "duration")],
        ["onSelect", [getText (_nodeCfg >> "onSelect")] call _fnc_code],
        ["generator", [getText (_nodeCfg >> "generator")] call _fnc_code]
    ]];
} forEach _nodeConfigs;

if !(_rootName in _nodes) then {
    Error_2("getTree: '%1' root node '%2' is missing", _convName, _rootName);
};
{
    private _fromName = _x;
    private _links = +(_y get "options");
    if ((_y get "goto") isNotEqualTo "") then { _links pushBack (_y get "goto") };
    {
        if !(_x in _nodes) then {
            Error_3("getTree: node '%2' in '%1' links to missing node '%3'", _convName, _fromName, _x);
        };
    } forEach _links;
} forEach _nodes;

A3A_conversations_treeCache set [_convName, _tree];
Debug_2("getTree: parsed '%1' (%2 nodes)", _convName, count _nodes);
_tree
