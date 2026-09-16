#include "\x\A3A\addons\gui\dialogues\ids.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Client-side render target for A3A_conversations_fnc_say: puts one spoken line in the
    A3A_ConversationSubtitle RscTitles overlay and fades it out after _duration. The overlay
    is created lazily on first use. Newest line wins - a call arriving before the previous
    line has faded replaces it and cancels the pending fade.

    The look mirrors the base-game subtitle (BIS_fnc_showSubtitle): RobotoCondensedBold,
    centred, shadow 2, base-game subtitle colours, bottom edge at 7/8 screen height with the
    text growing upward. Only the fixed 10s hold is dropped - the hold is _duration here.

    Arguments:
    <STRING> Speaker name to show (uppercased; "" renders the line alone)
    <STRING> The line
    <NUMBER> Seconds to hold before fading (default 4)
    <STRING> Hex colour for the name line, e.g. "#B13339" (default grey). The line stays white

    Return Value: nil

    Scope: Client
    Environment: Any
    Public: No
*/

#define CONV_SUB_W (0.4 * safeZoneW)
#define CONV_SUB_X (0.5 - CONV_SUB_W / 2)
#define CONV_SUB_Y (safeZoneY + (7/8) * safeZoneH)

params [["_name", "", [""]], ["_text", "", [""]], ["_duration", 4, [0]], ["_nameColor", "#5A595A", [""]]];

if (!hasInterface) exitWith {};
if (_text isEqualTo "") exitWith {};

private _disp = uiNamespace getVariable ["A3A_ConversationSubtitle", displayNull];
if (isNull _disp) then {
    ("A3A_ConversationSubtitle" call BIS_fnc_rscLayer) cutRsc ["A3A_ConversationSubtitle", "PLAIN", -1, false];
    _disp = uiNamespace getVariable ["A3A_ConversationSubtitle", displayNull];
};
if (isNull _disp) exitWith { Error("showSubtitle: overlay failed to load") };

private _ctrl = _disp displayCtrl A3A_IDC_CONV_SUBTITLE_TEXT;

_ctrl ctrlSetBackgroundColor (["Subtitles", "Background"] call BIS_fnc_displayColorGet);
_ctrl ctrlSetTextColor (["Subtitles", "Text"] call BIS_fnc_displayColorGet);
_ctrl ctrlSetPosition [CONV_SUB_X, CONV_SUB_Y, CONV_SUB_W, safeZoneH];
_ctrl ctrlCommit 0;

private _size = (safeZoneH * 0.65) max 1;
private _markup = if (_name isEqualTo "") then {
    format ["<t align='center' shadow='2' size='%1' font='RobotoCondensedBold' color='#FFFFFF'>%2</t>", _size, _text]
} else {
    format [
        "<t align='center' shadow='2' size='%1' font='RobotoCondensedBold' color='%2'>%3:</t><br /><t align='center' shadow='2' size='%1' font='RobotoCondensedBold' color='#FFFFFF'>%4</t>",
        _size, _nameColor, toUpper _name, _text
    ]
};
_ctrl ctrlSetStructuredText parseText _markup;

private _textHeight = ctrlTextHeight _ctrl;
_ctrl ctrlSetPosition [CONV_SUB_X, CONV_SUB_Y - _textHeight, CONV_SUB_W, _textHeight];
_ctrl ctrlSetFade 0;
_ctrl ctrlCommit 0;

private _token = (missionNamespace getVariable ["A3A_conv_subtitleToken", 0]) + 1;
missionNamespace setVariable ["A3A_conv_subtitleToken", _token];

[_token, _duration, _ctrl] spawn {
    disableSerialization;
    params ["_token", "_duration", "_ctrl"];
    sleep _duration;
    if ((missionNamespace getVariable ["A3A_conv_subtitleToken", 0]) != _token) exitWith {};
    _ctrl ctrlSetFade 1;
    _ctrl ctrlCommit 0.5;
};
