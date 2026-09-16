/*
    PLACEHOLDER / THROWAWAY.

    Fills A3A_ConversationDialog with dummy data so the two-phase layout can be reviewed in
    game. None of this is real: no config, no conversation graph, no gameplay effects. Delete
    this file (and its CfgFunctions entry) once A3A_conversations_fnc_conversationDialog exists.

    Open with:  createDialog "A3A_ConversationDialog";

    Parameters:
        <STRING> mode - "onLoad" | "onUnload" | "buildRows" | "showNpc" | "showChoices" | "select"
        <ARRAY>  params - mode-specific; "buildRows" takes [_options], "select" takes [_rowIndex]

    Scope: Client
    Environment: Scheduled for onLoad, unscheduled otherwise
    Public: No
*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

#define ROW_LEFT_PAD 3
#define ROW_RIGHT_PAD 4
#define ROW_GAP 1

params [["_mode", "onLoad"], ["_params", []]];

private _display = findDisplay A3A_IDD_CONVERSATION;
if (isNull _display) exitWith { Error("conversationDialogDemo: no display"); };

// dummy option rows: [label, tag, tagColorHex, state]   state: "normal" | "visited" | "disabled"
private _dummyOptions = [
    ["Where is your unit posted right now?", "", "", "normal"],
    ["I need everything on the town garrison - numbers, the machine gun nests, the lot.", "", "", "visited"],
    ["Talk, or I leave you zip-tied in that ditch for your friends to find.", "Intimidate", "#CC5555", "normal"],
    ["Join us. You've seen which way this is going.", "Recruit", "#55AA55", "normal"],
    ["Hand over the payroll cash and nobody has to know.", "500", "#CFA93B", "disabled"],
    ["Get out of here. Go home to your family.", "", "", "normal"]
];

private _dummyResponses = [
    """Second platoon. We rotate through the checkpoint on the coast road. That's all I know, I swear it.""",
    """Maybe thirty men. HMG on the town hall roof, another by the fuel station. That's everything, please.""",
    """Okay - okay! Ease up. What do you want to know?""",
    """...Yeah. Alright. Beats getting shot at for a paycheck that never turns up.""",
    """I'm not touching that. You're on your own.""",
    """Thank you. I won't forget this."""
];

switch (_mode) do
{
    case "onLoad":
    {
        (_display displayCtrl A3A_IDC_CONV_NPCNAME) ctrlSetText "CPL. ANDREAS KOSTAS";
        (_display displayCtrl A3A_IDC_CONV_NPCFACTION) ctrlSetText "AAF - Surrendered";
        (_display displayCtrl A3A_IDC_CONV_NPCLINE) ctrlSetStructuredText parseText
            "<t size='1'>""You've got me. Just don't shoot, alright? I have a family back in Pyrgos.""</t>";
        (_display displayCtrl A3A_IDC_CONV_FOOTER) ctrlSetStructuredText parseText
            "<t size='0.9' color='#AAAAAA'>1-9 select  -  scroll for more  -  [Esc] walk away</t>";

        _display setVariable ["responses", _dummyResponses];

        ["buildRows", [_dummyOptions]] call A3A_GUI_fnc_conversationDialogDemo;
        ["showNpc"] call A3A_GUI_fnc_conversationDialogDemo;

        // keyboard: number keys pick a row while choosing; space/enter advances while the NPC talks
        _display displayAddEventHandler ["KeyDown", {
            params ["_disp", "_key"];
            private _npcVisible = ctrlShown (_disp displayCtrl A3A_IDC_CONV_NPCGROUP);
            if (_key >= 2 && _key <= 10 && !_npcVisible) exitWith {
                ["select", [_key - 2]] call A3A_GUI_fnc_conversationDialogDemo;
                true
            };
            if (_key in [28, 57] && _npcVisible) exitWith {   // enter, space
                ["showChoices"] call A3A_GUI_fnc_conversationDialogDemo;
                true
            };
            false
        }];
    };

    case "onUnload": {};

    case "buildRows":
    {
        _params params [["_options", []]];
        private _listCtrl = _display displayCtrl A3A_IDC_CONV_OPTIONLIST;
        private _listW = (ctrlPosition _listCtrl) select 2;

        { ctrlDelete _x } forEach (_display getVariable ["rows", []]);
        private _rows = [];
        private _yCursor = 0;

        {
            _x params ["_label", "_tag", "_tagHex", "_state"];
            private _num = _forEachIndex + 1;

            private _textColor = switch (_state) do {
                case "disabled": { "#5F5F5F" };
                case "visited":  { "#8A8A8A" };
                default          { "#E2E2E2" };
            };
            private _tagStr = "";
            if (_tag != "") then { _tagStr = format ["<t color='%1'>[%2]</t>  ", _tagHex, _tag] };

            private _row = _display ctrlCreate ["A3A_ControlsGroupNoScrollbars", -1, _listCtrl];

            private _bg = _display ctrlCreate ["A3A_Background", -1, _row];
            _bg ctrlSetBackgroundColor [1,1,1,0];

            private _txt = _display ctrlCreate ["A3A_StructuredText", -1, _row];
            _txt ctrlSetPosition [ROW_LEFT_PAD * GRID_W, 0.4 * GRID_H, _listW - (ROW_LEFT_PAD + ROW_RIGHT_PAD) * GRID_W, 20 * GRID_H];
            _txt ctrlCommit 0;
            _txt ctrlSetStructuredText parseText (format [
                "<t size='0.95' color='%1'>%2.  %3%4</t>",
                _textColor, _num, _tagStr, _label
            ]);
            private _txtH = ctrlTextHeight _txt;
            _txt ctrlSetPositionH _txtH;
            _txt ctrlCommit 0;

            private _rowH = _txtH + 1.2 * GRID_H;
            _row ctrlSetPosition [0, _yCursor, _listW, _rowH];
            _row ctrlCommit 0;
            _bg ctrlSetPosition [0, 0, _listW, _rowH];
            _bg ctrlCommit 0;

            if (_state != "disabled") then {
                private _hit = _display ctrlCreate ["A3A_ActiveText", -1, _row];
                _hit ctrlSetText "";
                _hit ctrlSetPosition [0, 0, _listW, _rowH];
                _hit ctrlCommit 0;
                _hit setVariable ["rowBg", _bg];
                _hit setVariable ["rowIndex", _forEachIndex];
                _hit ctrlAddEventHandler ["MouseEnter", { ((_this#0) getVariable "rowBg") ctrlSetBackgroundColor [1,1,1,0.12] }];
                _hit ctrlAddEventHandler ["MouseExit",  { ((_this#0) getVariable "rowBg") ctrlSetBackgroundColor [1,1,1,0] }];
                _hit ctrlAddEventHandler ["MouseButtonClick", {
                    ["select", [((_this#0) getVariable "rowIndex")]] call A3A_GUI_fnc_conversationDialogDemo;
                }];
            };

            _rows pushBack _row;
            _yCursor = _yCursor + _rowH + ROW_GAP * GRID_H;
        } forEach _options;

        _display setVariable ["rows", _rows];
    };

    case "showNpc":
    {
        (_display displayCtrl A3A_IDC_CONV_NPCGROUP) ctrlShow true;
        (_display displayCtrl A3A_IDC_CONV_CHOICEGROUP) ctrlShow false;
        (_display displayCtrl A3A_IDC_CONV_ADVANCEHINT) ctrlSetStructuredText parseText
            "<t size='0.9' color='#AAAAAA' align='right'>continue  &gt;&gt;</t>";
    };

    case "showChoices":
    {
        (_display displayCtrl A3A_IDC_CONV_NPCGROUP) ctrlShow false;
        (_display displayCtrl A3A_IDC_CONV_CHOICEGROUP) ctrlShow true;
    };

    case "select":
    {
        _params params [["_idx", 0]];
        private _reply = (_display getVariable ["responses", []]) param [_idx, """..."""];
        (_display displayCtrl A3A_IDC_CONV_NPCLINE) ctrlSetStructuredText parseText
            (format ["<t size='1'>%1</t>", _reply]);
        ["showNpc"] call A3A_GUI_fnc_conversationDialogDemo;
    };
};
