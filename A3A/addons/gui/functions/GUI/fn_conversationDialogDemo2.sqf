/*
    PLACEHOLDER / THROWAWAY — screenshot mockup.

    Non-interactive. Populates the NPC dialogue box, waits a few seconds, then swaps to the
    player choice box. Nothing is clickable; no key handling; no response logic. Screenshots
    only. Delete this file, the A3A_ConversationDialogDemo2 class, and its CfgFunctions entry
    once A3A_conversations_fnc_conversationDialog exists.

    Open with:  createDialog "A3A_ConversationDialogDemo2";

    Scope: Client
    Environment: Scheduled
    Public: No
*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

#define ROW_LEFT_PAD 3
#define ROW_RIGHT_PAD 4
#define ROW_GAP 1
#define NPC_READ_TIME 6

private _display = findDisplay A3A_IDD_CONVERSATION_DEMO2;
if (isNull _display) exitWith { Error("conversationDialogDemo2: no display"); };

// dummy option rows: [label, tag, tagColorHex, state]   state: "normal" | "visited" | "disabled"
private _dummyOptions = [
    ["Where is your unit posted right now?", "", "", "normal"],
    ["Talk, or I leave you zip-tied in that ditch for your friends to find.", "Intimidate", "#CC5555", "normal"],
    ["Join us. You've seen which way this is going.", "Recruit", "#55AA55", "normal"],
    ["Get out of here. Go home to your family.", "", "", "normal"]
];

// ---------------------------------------------------------------- phase 1: NPC speaking
(_display displayCtrl A3A_IDC_CONV_NPCNAME) ctrlSetText "CPL. ANDREAS KOSTAS";
(_display displayCtrl A3A_IDC_CONV_NPCFACTION) ctrlSetText "AAF - Surrendered";
(_display displayCtrl A3A_IDC_CONV_NPCLINE) ctrlSetStructuredText parseText
    "<t size='1' align='center'>""You've got me. Just don't shoot, alright? I have a family back in Pyrgos.""</t>";
(_display displayCtrl A3A_IDC_CONV_ADVANCEHINT) ctrlSetStructuredText parseText
    "<t size='0.9' color='#AAAAAA' align='right'>Press [Enter] to continue</t>";
(_display displayCtrl A3A_IDC_CONV_FOOTER) ctrlSetStructuredText parseText
    "<t size='0.9' color='#AAAAAA'>1-9 select  -  scroll for more  -  [Esc] walk away</t>";

(_display displayCtrl A3A_IDC_CONV_NPCGROUP) ctrlShow true;
(_display displayCtrl A3A_IDC_CONV_CHOICEGROUP) ctrlShow false;

sleep NPC_READ_TIME;
if (isNull _display) exitWith {};

// ---------------------------------------------------------- build the player option rows
private _listCtrl = _display displayCtrl A3A_IDC_CONV_OPTIONLIST;
private _listW = (ctrlPosition _listCtrl) select 2;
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

    _yCursor = _yCursor + _rowH + ROW_GAP * GRID_H;
} forEach _dummyOptions;

// ---------------------------------------------------------- phase 2: player choosing
(_display displayCtrl A3A_IDC_CONV_NPCGROUP) ctrlShow false;
(_display displayCtrl A3A_IDC_CONV_CHOICEGROUP) ctrlShow true;
