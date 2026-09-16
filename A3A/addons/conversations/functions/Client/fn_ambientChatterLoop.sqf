#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Per-client loop: when the player lingers near an AI group that a spawn hook has tagged with
    A3A_conv_ambientContext, start that context's ambient conversation via fn_playAmbient on the
    server. Commitment gate - the same group must stay the nearest candidate for
    CHATTER_DWELL_TICKS consecutive polls before anything fires.

    The server owns real de-spam (per-group A3A_conv_ambientCD + a nearby-in-space-and-time
    check via A3A_conv_recentAmbient); the per-player gate here only stops back-to-back barks
    as you move between groups.

    Parameters: none

    Return Value: nil

    Scope: Client
    Environment: Scheduled (runs its own loop)
    Public: No
*/

#define CHATTER_INTERVAL 5
#define CHATTER_RADIUS 30
#define CHATTER_DWELL_TICKS 2
#define CHATTER_PLAYER_COOLDOWN 60

if (!hasInterface) exitWith {};

private _dwellGroup = grpNull;
private _dwellCount = 0;

while {true} do {
    sleep CHATTER_INTERVAL;

    if (!alive player || {vehicle player != player}) then { _dwellGroup = grpNull; _dwellCount = 0; continue };
    if (missionNamespace getVariable ["A3A_conv_busy", objNull] isEqualTo player) then { continue };

    private _near = (player nearEntities [["CAManBase"], CHATTER_RADIUS]) select {
        alive _x
        && {group _x != group player}
        && {!(_x getVariable ["incapacitated", false])}
        && {!(_x getVariable ["surrendered", false])}
    };

    // distinct groups represented in _near (HashMap keys can't be Groups, so no bucketing map)
    private _groups = [];
    { _groups pushBackUnique (group _x) } forEach _near;

    // pick the nearest group that can actually banter
    private _best = grpNull;
    private _bestDist = 1e9;
    {
        private _grp = _x;
        private _members = _near select { group _x isEqualTo _grp };
        if (count _members < 2) then { continue };
        if ((_grp getVariable ["A3A_conv_ambientContext", ""]) isEqualTo "") then { continue };
        if ((_grp getVariable ["PATCOM_Group_State", ""]) isEqualTo "COMBAT") then { continue };
        if (_members findIf { behaviour _x isEqualTo "COMBAT" } > -1) then { continue };

        private _d = player distance (_members select 0);
        if (_d < _bestDist) then { _bestDist = _d; _best = _grp };
    } forEach _groups;

    if (isNull _best) then { _dwellGroup = grpNull; _dwellCount = 0; continue };

    if (_best isEqualTo _dwellGroup) then { _dwellCount = _dwellCount + 1 } else {
        _dwellGroup = _best;
        _dwellCount = 1;
    };
    if (_dwellCount < CHATTER_DWELL_TICKS) then { continue };
    if (time - (missionNamespace getVariable ["A3A_conv_lastChatterHeard", -1e6]) < CHATTER_PLAYER_COOLDOWN) then { continue };

    private _ctx = _dwellGroup getVariable ["A3A_conv_ambientContext", ""];
    private _names = [_ctx] call A3A_conversations_fnc_ambientCatalog;
    if (_names isEqualTo []) then {
        Debug_1("ambientChatterLoop: no conversation registered for context '%1'", _ctx);
        _dwellCount = 0;
        continue;
    };

    // two nearest present members speak; roster[0]'s group carries the cooldown
    private _members = _near select { group _x isEqualTo _dwellGroup };
    private _present = [_members, [], { player distance _x }, "ASCEND"] call BIS_fnc_sortBy;
    private _pair = _present select [0, 2];

    [selectRandom _names, _pair, CHATTER_RADIUS] remoteExec ["A3A_conversations_fnc_playAmbient", 2];
    Debug_2("ambientChatterLoop: started '%1' near %2", _ctx, _dwellGroup);

    missionNamespace setVariable ["A3A_conv_lastChatterHeard", time];
    _dwellCount = 0;
};
