#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Ambient conversations grouped by their ambientContext tag, for the natural trigger
    (fn_ambientChatterLoop) to look up. Built once from config - mission config classes
    override addon ones of the same name - and cached in missionNamespace
    "A3A_conv_ambientCatalog".

    Arguments:
    <STRING> Context tag to look up, or "" for the whole map (default "")
    <BOOL>   Rebuild the cache before answering (default false)

    Return Value:
    <ARRAY>   Conversation class names for that context ([] if none), or
    <HASHMAP> the full context -> names map when the context argument is ""

    Scope: Any
    Environment: Any
    Public: No
*/

params [["_context", "", [""]], ["_forceRebuild", false, [false]]];

if (_forceRebuild || {isNil {missionNamespace getVariable "A3A_conv_ambientCatalog"}}) then {
    private _byName = createHashMap;
    {
        private _cfgRoot = _x;
        {
            if (getNumber (_x >> "ambient") <= 0) then { continue };
            _byName set [configName _x, getText (_x >> "ambientContext")];
        } forEach ("true" configClasses (_cfgRoot >> "A3A" >> "Conversations"));
    } forEach [configFile, missionConfigFile];

    private _catalog = createHashMap;
    {
        // HashMap forEach: _x = key (conversation class name), _y = value (context)
        (_catalog getOrDefault [_y, [], true]) pushBackUnique _x;
    } forEach _byName;

    missionNamespace setVariable ["A3A_conv_ambientCatalog", _catalog];
    Debug_1("ambientCatalog: built %1", _catalog);
};

private _catalog = missionNamespace getVariable ["A3A_conv_ambientCatalog", createHashMap];
if (_context isEqualTo "") exitWith { _catalog };
_catalog getOrDefault [_context, []]
