#include "\x\A3A\addons\gui\dialogues\ids.inc"
#include "\x\A3A\addons\gui\dialogues\defines.hpp"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Repaints A3A_ConversationDialog from the active session: name plate, the current NPC line
    (the head of pendingLines, or the current node's response at open), and the option rows for
    the current node. Which phase group is visible is the controller's job, not this function's.

    Option rows are built with ctrlCreate and positioned explicitly (measured with
    ctrlTextHeight), the same shape as A3A_GUI_fnc_createGunShopTab. Each row's index into the
    session's "renderedEntries" is stashed on its hit control for the click / number-key path.

    Arguments:
    <DISPLAY> The conversation dialog
    <BOOL>    Lines-only (default false): repaint just the NPC line, mid-reply - skips the option
              rows entirely, so a multi-line response doesn't re-run every option's condition and
              the node's generator between lines

    Return Value: nil

    Scope: Client
    Environment: Any
    Public: No
*/

#define ROW_LEFT_PAD 3
#define ROW_RIGHT_PAD 4
#define ROW_GAP 1

params ["_display", ["_linesOnly", false]];

private _session = missionNamespace getVariable "A3A_conv_activeSession";
if (isNil "_session") exitWith {};

private _npc    = _session get "npc";
private _player = _session get "player";
private _state  = _session get "state";
private _tree   = _session get "tree";
private _nodes  = _tree get "nodes";

private _nameCtrl  = _display displayCtrl A3A_IDC_CONV_NPCNAME;
private _titleCtrl = _display displayCtrl A3A_IDC_CONV_NPCFACTION;
private _lineCtrl  = _display displayCtrl A3A_IDC_CONV_NPCLINE;
private _listCtrl  = _display displayCtrl A3A_IDC_CONV_OPTIONLIST;

// --- name plate: NPC name, then "<faction> - <npcTitle>" (either half may be absent) ---
_nameCtrl ctrlSetText toUpper (name _npc);
private _npcSide = side group _npc;
private _factionName = Faction(_npcSide) getOrDefault ["name", ""];
private _title = _tree getOrDefault ["npcTitle", ""];   // $STR_ already resolved on config read
private _plate = switch (true) do {
    case (_title isEqualTo ""):       { _factionName };
    case (_factionName isEqualTo ""): { _title };
    default { format ["%1 - %2", _factionName, _title] };
};
_titleCtrl ctrlSetText _plate;

// --- NPC line: head of the pending queue, or (queue empty, e.g. a revisit) the current node's
// own response - resolved fresh as a display fallback only, never stored back into the session ---
private _pendingLines = _session get "pendingLines";
private _line = if (_pendingLines isNotEqualTo []) then {
    (_pendingLines select 0) select 0
} else {
    private _cur = _nodes get (_session get "current");
    if (isNil "_cur") then { "" } else {
        (([_cur, _npc, _player, _state] call A3A_conversations_fnc_resolveLines) param [0, ["", 0]]) select 0
    }
};
_lineCtrl ctrlSetStructuredText parseText (format ["<t align='center' size='1'>%1</t>", _line]);
_session set ["renderedLine", _line];   // fn_conversationDialog echoes this to the nearby transcript

if (_linesOnly) exitWith {};

// --- option rows ---
private _entries = [_session] call A3A_conversations_fnc_buildOptions;
_session set ["renderedEntries", _entries];

private _listW = (ctrlPosition _listCtrl) select 2;

{ ctrlDelete _x } forEach (_display getVariable ["convRows", []]);
private _rows = [];
private _yCursor = 0;

{
    private _entry = _x;
    private _idx = _forEachIndex;
    private _enabled = _entry get "enabled";

    private _textColor = switch (true) do {
        case (!_enabled):            { "#5F5F5F" };
        case (_entry get "visited"): { "#8A8A8A" };
        default                      { "#E2E2E2" };
    };

    private _tagStr = "";
    if ((_entry get "tag") isNotEqualTo "") then {
        _tagStr = format ["<t color='%1'>[%2]</t>  ",
            (_entry get "tagColor") call BIS_fnc_colorRGBtoHTML, _entry get "tag"];
    };

    private _row = _display ctrlCreate ["A3A_ControlsGroupNoScrollbars", -1, _listCtrl];
    private _bg = _display ctrlCreate ["A3A_Background", -1, _row];
    _bg ctrlSetBackgroundColor [1,1,1,0];

    // full-row transparent hit layer, created BEFORE the visible text so the engine routes
    // mouse events here rather than to the content control that overlaps it. A3A_StructuredText,
    // not A3A_ActiveText: the latter has no clickable area without visible text, and its
    // MouseButtonClick event lags ~0.5s on the double-click timer. MouseButtonDown fires now.
    private _hit = controlNull;
    if (_enabled) then {
        _hit = _display ctrlCreate ["A3A_StructuredText", -1, _row];
    };

    private _txt = _display ctrlCreate ["A3A_StructuredText", -1, _row];
    _txt ctrlSetPosition [ROW_LEFT_PAD * GRID_W, 0.4 * GRID_H, _listW - (ROW_LEFT_PAD + ROW_RIGHT_PAD) * GRID_W, 20 * GRID_H];
    _txt ctrlCommit 0;
    _txt ctrlSetStructuredText parseText
        (format ["<t size='0.95' color='%1'>%2.  %3%4</t>", _textColor, _idx + 1, _tagStr, _entry get "label"]);
    private _txtH = ctrlTextHeight _txt;
    _txt ctrlSetPositionH _txtH;
    _txt ctrlCommit 0;

    private _rowH = _txtH + 1.2 * GRID_H;
    _row ctrlSetPosition [0, _yCursor, _listW, _rowH];
    _row ctrlCommit 0;
    _bg ctrlSetPosition [0, 0, _listW, _rowH];
    _bg ctrlCommit 0;

    if (_enabled) then {
        // MouseButtonDown falls through the overlapping text control to _hit; MouseEnter/MouseExit
        // do not - they only reach whichever control is topmost at the cursor. So the hover
        // handlers go on both _hit (row margins) and _txt (over the text). Crossing the internal
        // boundary fires Exit on one and Enter on the other in the same input tick, so the row
        // stays highlighted with no visible flicker.
        private _hoverOn  = { ((_this#0) getVariable "rowBg") ctrlSetBackgroundColor [1,1,1,0.12] };
        private _hoverOff = { ((_this#0) getVariable "rowBg") ctrlSetBackgroundColor [1,1,1,0] };

        _hit ctrlSetPosition [0, 0, _listW, _rowH];
        _hit ctrlCommit 0;
        _hit setVariable ["rowBg", _bg];
        _hit setVariable ["rowIndex", _idx];
        _hit ctrlAddEventHandler ["MouseEnter", _hoverOn];
        _hit ctrlAddEventHandler ["MouseExit",  _hoverOff];
        _hit ctrlAddEventHandler ["MouseButtonDown", {
            ["select", [(_this#0) getVariable "rowIndex"]] call A3A_conversations_fnc_conversationDialog;
        }];

        _txt setVariable ["rowBg", _bg];
        _txt ctrlAddEventHandler ["MouseEnter", _hoverOn];
        _txt ctrlAddEventHandler ["MouseExit",  _hoverOff];
    };

    _rows pushBack _row;
    _yCursor = _yCursor + _rowH + ROW_GAP * GRID_H;
} forEach _entries;

_display setVariable ["convRows", _rows];
