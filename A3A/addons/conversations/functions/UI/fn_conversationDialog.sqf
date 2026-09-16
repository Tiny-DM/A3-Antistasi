#include "\x\A3A\addons\gui\dialogues\ids.inc"
#include "\x\A3A\addons\gui\dialogues\defines.hpp"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Controller for A3A_ConversationDialog. Message-dispatch, mirroring the house GUI style
    (see A3A_GUI_fnc_gunShop / vehServiceDialog).

    Modes:
        "onLoad"   - spawned by the dialog; first paint, installs the watchdog and keys
        "onUnload" - called by the dialog; removes the watchdog, ends the session
        "advance"  - NPC-speaking phase -> player-choosing phase (or close, after an exit line)
        "select" [_rowIndex] - apply the chosen option (handles the synthetic "__back")
        "refresh"  - repaint the option rows (re-evaluate requirements)
        "close"    - shut the dialog

    Arguments:
    <STRING> mode
    <ARRAY>  mode params

    Scope: Client
    Environment: Scheduled for onLoad, unscheduled otherwise
    Public: No
*/

#define CONV_TRANSCRIPT_RADIUS 20

params [["_mode", "onLoad"], ["_params", []]];

private _display = findDisplay A3A_IDD_CONVERSATION;

private _npcGroup    = _display displayCtrl A3A_IDC_CONV_NPCGROUP;
private _choiceGroup = _display displayCtrl A3A_IDC_CONV_CHOICEGROUP;
private _advanceHint = _display displayCtrl A3A_IDC_CONV_ADVANCEHINT;
private _footer      = _display displayCtrl A3A_IDC_CONV_FOOTER;

switch (_mode) do {

    case "onLoad": {
        if (isNull _display) exitWith { Error("conversationDialog: no display on onLoad") };

        [_display] call A3A_conversations_fnc_renderNode;
        _npcGroup ctrlShow true;
        _choiceGroup ctrlShow false;
        _advanceHint ctrlSetStructuredText parseText
            "<t size='0.9' color='#AAAAAA' align='right'>continue  &gt;&gt;</t>";
        _footer ctrlSetStructuredText parseText
            "<t size='0.9' color='#AAAAAA'>1-9 select  -  scroll for more  -  [Esc] walk away</t>";

        private _s0 = missionNamespace getVariable "A3A_conv_activeSession";
        if (!isNil "_s0") then {
            [_s0 get "npc", _s0 get "renderedLine", CONV_TRANSCRIPT_RADIUS] remoteExec ["A3A_conversations_fnc_say", 2];
        };

        missionNamespace setVariable ["A3A_conv_watchdogEH", addMissionEventHandler ["EachFrame", {
            private _s = missionNamespace getVariable "A3A_conv_activeSession";
            if (isNil "_s") exitWith {};
            private _npc = _s get "npc";
            private _pl  = _s get "player";
            if (!alive _npc
                || {!alive _pl}
                || {_pl getVariable ["incapacitated", false]}
                || {_pl distance _npc > ((_s get "tree") get "maxDistance")}) then {
                ["close"] call A3A_conversations_fnc_conversationDialog;
            };
        }]];

        private _advanceBtn = _display displayCtrl A3A_IDC_CONV_ADVANCEBUTTON;
        _advanceBtn ctrlAddEventHandler ["MouseButtonDown", {
            ["advance"] call A3A_conversations_fnc_conversationDialog;
        }];

        _display displayAddEventHandler ["KeyDown", {
            params ["_disp", "_key"];
            private _npcPhase = ctrlShown (_disp displayCtrl A3A_IDC_CONV_NPCGROUP);
            if (_npcPhase && {_key in [28, 57]}) exitWith {           // enter / space
                ["advance"] call A3A_conversations_fnc_conversationDialog;
                true
            };
            if (!_npcPhase && {_key >= 2 && {_key <= 10}}) exitWith { // 1..9
                ["select", [_key - 2]] call A3A_conversations_fnc_conversationDialog;
                true
            };
            false
        }];
    };

    case "onUnload": {
        removeMissionEventHandler ["EachFrame", missionNamespace getVariable ["A3A_conv_watchdogEH", -1]];
        missionNamespace setVariable ["A3A_conv_watchdogEH", nil];
        call A3A_conversations_fnc_closeConversation;
    };

    case "advance": {
        if (isNull _display) exitWith {};
        private _session = missionNamespace getVariable "A3A_conv_activeSession";
        if (isNil "_session") exitWith {};
        // echo the NPC's reply to the nearby transcript now - one beat after the player's line,
        // never back-to-back with it (the increment-5 overlay shows newest-only)
        private _reply = _session get "pendingResponse";
        if (_reply isNotEqualTo "") then {
            [_session get "npc", _reply, CONV_TRANSCRIPT_RADIUS] remoteExec ["A3A_conversations_fnc_say", 2];
            _session set ["pendingResponse", ""];
        };

        if (_session get "closeAfterAdvance") exitWith {
            ["close"] call A3A_conversations_fnc_conversationDialog;
        };
        _npcGroup ctrlShow false;
        _choiceGroup ctrlShow true;
    };

    case "select": {
        if (isNull _display) exitWith {};
        _params params [["_idx", -1]];
        private _session = missionNamespace getVariable "A3A_conv_activeSession";
        if (isNil "_session") exitWith {};
        private _entries = _session get "renderedEntries";
        if (_idx < 0 || {_idx >= count _entries}) exitWith {};
        private _entry = _entries select _idx;

        // synthetic back: pop the stack, stay in the choice phase
        if ((_entry get "name") isEqualTo "__back") exitWith {
            private _stack = _session get "stack";
            if (count _stack > 0) then { _session set ["current", _stack deleteAt (count _stack - 1)] };
            _session set ["pendingResponse", ""];
            [_display] call A3A_conversations_fnc_renderNode;
        };

        if !([_session, _entry] call A3A_conversations_fnc_selectOption) exitWith {};   // disabled

        if ((_session get "lastOutcome") isEqualTo "exit") then {
            _session set ["closeAfterAdvance", true];
        };

        // player's line goes out now; the NPC's reply follows on "advance", not back-to-back
        [_session get "player", _entry get "label", CONV_TRANSCRIPT_RADIUS] remoteExec ["A3A_conversations_fnc_say", 2];

        [_display] call A3A_conversations_fnc_renderNode;
        _npcGroup ctrlShow true;
        _choiceGroup ctrlShow false;
    };

    case "refresh": {
        if (isNull _display) exitWith {};
        [_display] call A3A_conversations_fnc_renderNode;
    };

    case "close": {
        if (!isNull _display) then { _display closeDisplay 2 };
    };
};
