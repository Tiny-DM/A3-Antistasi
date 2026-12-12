#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Self-playing conversation. Walks an ambient tree's node chain from its root, delivering
    each node's reply tree - one node may resolve to several lines, via a sequence entry - as
    timed A3A_ConversationSubtitle lines (through fn_say) to every player near that line's
    speaker. No dialog, no input - nothing blocks the player.

    _participants is the speaker roster: a node's "speaker" index selects an entry here. Each
    entry is a unit, or [unit, "name to show"] to override the spoken name.

    Refused when the group of roster entry 0 is still within its conversation's cooldown
    (A3A_conv_ambientCD, stamped on the group), when the tree's condition is false, or when
    another ambient line started within CONV_AMBIENT_NEARBY_RADIUS metres of this trigger inside
    the last CONV_AMBIENT_NEARBY_GAP seconds (A3A_conv_recentAmbient, a pruned list of recent
    [position, time] pairs - keeps pacing local to one area instead of throttling the whole
    map). The walk aborts mid-chain if the next speaker is dead / null or if no players remain
    in range at the start of a line.

    Arguments:
    <STRING> Conversation class name (must have ambient = 1)
    <ARRAY>  Participants: [unit] or [[unit,"name"], unit, ...]
    <NUMBER> Hearing radius in metres (default 25)

    Return Value:
    <BOOL> True if playback started

    Scope: Server
    Environment: Unscheduled, server
    Public: No
*/

#define CONV_AMBIENT_NEARBY_GAP 10
#define CONV_AMBIENT_NEARBY_RADIUS 150

params [["_convName", "", [""]], ["_participants", [], [[]]], ["_radius", 25, [0]]];

if (!isServer) exitWith { Error("playAmbient: must run on the server"); false };
if (_convName isEqualTo "" || {_participants isEqualTo []}) exitWith { Error("playAmbient: bad arguments"); false };

private _roster = _participants apply {
    if (_x isEqualType objNull) then { [_x, ""] } else { [_x param [0, objNull], _x param [1, ""]] }
};
private _trigger = (_roster select 0) select 0;
if (isNull _trigger) exitWith { Error("playAmbient: roster entry 0 is null"); false };
private _triggerGroup = group _trigger;

private _tree = [_convName] call A3A_conversations_fnc_getTree;
if (count _tree == 0) exitWith { false };
if !(_tree get "ambient") exitWith { Error_1("playAmbient: '%1' is not an ambient conversation", _convName); false };

if !([_trigger, objNull, createHashMap] call (_tree get "condition")) exitWith {
    Debug_1("playAmbient: '%1' condition is false", _convName);
    false
};

if (time < (_triggerGroup getVariable ["A3A_conv_ambientCD", 0])) exitWith {
    Debug_1("playAmbient: '%1' still on group cooldown", _convName);
    false
};

private _triggerPos = getPosATL _trigger;
private _recentAmbient = (missionNamespace getVariable ["A3A_conv_recentAmbient", []]) select {
    time - (_x select 1) < CONV_AMBIENT_NEARBY_GAP
};
if (_recentAmbient findIf { _triggerPos distance2D (_x select 0) < CONV_AMBIENT_NEARBY_RADIUS } > -1) exitWith {
    missionNamespace setVariable ["A3A_conv_recentAmbient", _recentAmbient];
    Debug_1("playAmbient: '%1' refused, another ambient line played nearby too recently", _convName);
    false
};
missionNamespace setVariable ["A3A_conv_recentAmbient", _recentAmbient + [[_triggerPos, time]]];

[_convName, _tree, _roster, _radius, _triggerGroup] spawn {
    params ["_convName", "_tree", "_roster", "_radius", "_triggerGroup"];
    private _nodes = _tree get "nodes";
    private _state = createHashMap;
    private _cur = _tree get "root";

    while {_cur isNotEqualTo ""} do {
        private _node = _nodes getOrDefault [_cur, nil];
        if (isNil "_node") exitWith { Error_2("playAmbient: '%1' node '%2' is missing", _convName, _cur) };

        private _spkIdx = _node get "speaker";
        if (_spkIdx < 0 || {_spkIdx >= count _roster}) then { _spkIdx = 0 };
        (_roster select _spkIdx) params ["_spk", "_nameOverride"];

        if (!alive _spk) exitWith { Debug_2("playAmbient: '%1' speaker for node '%2' is gone, stopping", _convName, _cur) };
        if (((call A3A_fnc_playableUnits) inAreaArray [_spk, _radius, _radius]) isEqualTo []) exitWith {
            Debug_1("playAmbient: '%1' has no players in range, stopping", _convName);
        };

        private _lines = [_node, _spk, objNull, _state] call A3A_conversations_fnc_resolveLines;
        if (_lines isEqualTo []) then { _lines = [["...", 0]] };

        private _onSelect = _node get "onSelect";
        if (_onSelect isNotEqualTo {}) then { [_spk, objNull, _state] call _onSelect };

        {
            _x params ["_line", "_duration"];
            if (_duration <= 0) then { _duration = (2 + 0.055 * count _line) max 2.5 min 12 };
            [_spk, _line, _radius, _duration, _nameOverride] remoteExec ["A3A_conversations_fnc_say", 2];
            sleep _duration;
        } forEach _lines;

        private _next = _node get "options";
        _cur = if (_next isEqualTo []) then { "" } else { selectRandom _next };
    };

    _triggerGroup setVariable ["A3A_conv_ambientCD", time + (_tree get "cooldown")];
    Debug_1("playAmbient: '%1' finished", _convName);
};

true
