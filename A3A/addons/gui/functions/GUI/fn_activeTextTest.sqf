/*
    THROWAWAY DIAGNOSTIC — does CT_ACTIVETEXT (A3A_ActiveText) register clicks with no visible
    text, and what are the working alternatives?

    Builds a column of test bars in A3A_ActiveTextTest. Each bar is one control type wired to
    report clicks (and, where relevant, hover) back here. Click every bar in turn and read the
    status line / the .rpt: whichever bars never fire are the ones that do not work as an
    invisible hit area.

    Open with:  createDialog "A3A_ActiveTextTest";

    Delete this file, its CfgFunctions entry, dialogues/activeTextTest.hpp, its include line in
    dialogues/dialogs.hpp and the ids.inc block once the conversation dialog hit areas are set.

    Parameters:
        <STRING> mode  - "onLoad" | "hit" | "hover"
        <ARRAY>  data  - "hit": [caseLabel]   "hover": [caseLabel, plateCtrl, isEnter]

    Scope: Client
    Environment: Scheduled for onLoad, unscheduled otherwise
    Public: No
*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

#define BAR_W (64 * GRID_W)
#define BAR_H (7 * GRID_H)

params [["_mode", "onLoad"], ["_data", []]];

private _display = findDisplay A3A_IDD_ACTIVETEXTTEST;
if (isNull _display) exitWith { Error("activeTextTest: no display"); };

switch (_mode) do
{
    case "hit":
    {
        _data params [["_label", "?"]];
        private _counts = uiNamespace getVariable ["A3A_att_counts", createHashMap];
        _counts set [_label, (_counts getOrDefault [_label, 0]) + 1];
        uiNamespace setVariable ["A3A_att_counts", _counts];

        diag_log format ["[activeTextTest] CLICK  %1  (total %2)", _label, _counts get _label];

        (_display displayCtrl A3A_IDC_ATT_STATUS) ctrlSetStructuredText parseText (format [
            "<t size='1'>last click: <t color='#7CFC7C'>%1</t><br/>%2</t>",
            _label,
            _counts
        ]);
    };

    case "hover":
    {
        _data params [["_label", "?"], ["_ctrl", controlNull], ["_enter", true]];
        _ctrl ctrlSetBackgroundColor ([[1,1,1,0.05], [0.3,0.6,1,0.35]] select _enter);
        diag_log format ["[activeTextTest] HOVER  %1  enter=%2", _label, _enter];
    };

    case "onLoad":
    {
        (_display displayCtrl A3A_IDC_ATT_STATUS) ctrlSetStructuredText parseText
            "<t size='1'>click each bar once, then read the .rpt (lines tagged [activeTextTest])</t>";

        // [ caseLabel, builder {params ["_row","_plate","_label"]} ]
        private _cases = [
            ["1 ActiveText, has visible text", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_ActiveText", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetText "  >> click me (ActiveText w/ text)";
                _c ctrlCommit 0;
                _c ctrlSetEventHandler ["MouseButtonClick", format ["[""hit"", [""%1""]] call A3A_GUI_fnc_activeTextTest", _label]];
            }],

            ["2 ActiveText, text cleared, addEH click", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_ActiveText", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetText "";
                _c ctrlCommit 0;
                _c setVariable ["lbl", _label];
                _c setVariable ["plate", _plate];
                _c ctrlAddEventHandler ["MouseButtonClick", { ["hit", [(_this#0) getVariable "lbl"]] call A3A_GUI_fnc_activeTextTest }];
                _c ctrlAddEventHandler ["MouseEnter", { ["hover", [(_this#0) getVariable "lbl", (_this#0) getVariable "plate", true]] call A3A_GUI_fnc_activeTextTest }];
                _c ctrlAddEventHandler ["MouseExit",  { ["hover", [(_this#0) getVariable "lbl", (_this#0) getVariable "plate", false]] call A3A_GUI_fnc_activeTextTest }];
            }],

            ["3 ActiveText, text = spaces only", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_ActiveText", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetText "                                        ";
                _c ctrlCommit 0;
                _c setVariable ["lbl", _label];
                _c ctrlAddEventHandler ["MouseButtonClick", { ["hit", [(_this#0) getVariable "lbl"]] call A3A_GUI_fnc_activeTextTest }];
            }],

            ["4 ActiveText, config-style onMouseButtonClick string", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_ActiveText", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetText "";
                _c ctrlCommit 0;
                _c ctrlSetEventHandler ["MouseButtonClick", format ["[""hit"", [""%1""]] call A3A_GUI_fnc_activeTextTest", _label]];
            }],

            ["5 StructuredText, transparent, addEH MouseButtonDown", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_StructuredText", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetStructuredText parseText "<t size='1'> structuredtext hit area</t>";
                _c ctrlCommit 0;
                _c setVariable ["lbl", _label];
                _c setVariable ["plate", _plate];
                _c ctrlAddEventHandler ["MouseButtonDown", { ["hit", [(_this#0) getVariable "lbl"]] call A3A_GUI_fnc_activeTextTest }];
                _c ctrlAddEventHandler ["MouseEnter", { ["hover", [(_this#0) getVariable "lbl", (_this#0) getVariable "plate", true]] call A3A_GUI_fnc_activeTextTest }];
                _c ctrlAddEventHandler ["MouseExit",  { ["hover", [(_this#0) getVariable "lbl", (_this#0) getVariable "plate", false]] call A3A_GUI_fnc_activeTextTest }];
            }],

            ["6 StructuredText, addEH MouseButtonClick", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_StructuredText", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetStructuredText parseText "<t size='1'> structuredtext MouseButtonClick</t>";
                _c ctrlCommit 0;
                _c setVariable ["lbl", _label];
                _c ctrlAddEventHandler ["MouseButtonClick", { ["hit", [(_this#0) getVariable "lbl"]] call A3A_GUI_fnc_activeTextTest }];
            }],

            ["7 ControlsGroup, addEH MouseButtonDown", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["A3A_ControlsGroupNoScrollbars", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlCommit 0;
                private _inner = _display ctrlCreate ["A3A_StructuredText", -1, _c];
                _inner ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _inner ctrlSetStructuredText parseText "<t size='1'> controlsgroup hit area</t>";
                _inner ctrlCommit 0;
                _c setVariable ["lbl", _label];
                _c setVariable ["plate", _plate];
                _c ctrlAddEventHandler ["MouseButtonDown", { ["hit", [(_this#0) getVariable "lbl"]] call A3A_GUI_fnc_activeTextTest }];
                _c ctrlAddEventHandler ["MouseEnter", { ["hover", [(_this#0) getVariable "lbl", (_this#0) getVariable "plate", true]] call A3A_GUI_fnc_activeTextTest }];
                _c ctrlAddEventHandler ["MouseExit",  { ["hover", [(_this#0) getVariable "lbl", (_this#0) getVariable "plate", false]] call A3A_GUI_fnc_activeTextTest }];
            }],

            ["8 RscButton, near-transparent, addEH ButtonClick", {
                params ["_row", "_plate", "_label"];
                private _c = _display ctrlCreate ["RscButton", -1, _row];
                _c ctrlSetPosition [0, 0, BAR_W, BAR_H];
                _c ctrlSetText "RscButton overlay";
                _c ctrlSetBackgroundColor [1,1,1,0.05];
                _c ctrlCommit 0;
                _c setVariable ["lbl", _label];
                _c ctrlAddEventHandler ["ButtonClick", { ["hit", [(_this#0) getVariable "lbl"]] call A3A_GUI_fnc_activeTextTest }];
            }]
        ];

        private _rowY = 24;
        {
            _x params ["_label", "_build"];

            private _cap = _display ctrlCreate ["A3A_StructuredText", -1];
            _cap ctrlSetPosition [CENTER_X(116) + 2 * GRID_W, (_rowY + 1) * GRID_H, 46 * GRID_W, 6 * GRID_H];
            _cap ctrlSetStructuredText parseText (format ["<t size='0.85'>%1</t>", _label]);
            _cap ctrlCommit 0;

            private _row = _display ctrlCreate ["A3A_ControlsGroupNoScrollbars", -1];
            _row ctrlSetPosition [CENTER_X(116) + 50 * GRID_W, _rowY * GRID_H, BAR_W, BAR_H];
            _row ctrlCommit 0;

            private _plate = _display ctrlCreate ["A3A_Background", -1, _row];
            _plate ctrlSetPosition [0, 0, BAR_W, BAR_H];
            _plate ctrlSetBackgroundColor [1,1,1,0.05];
            _plate ctrlCommit 0;

            [_row, _plate, _label] call _build;

            _rowY = _rowY + 8;
        } forEach _cases;
    };
};
