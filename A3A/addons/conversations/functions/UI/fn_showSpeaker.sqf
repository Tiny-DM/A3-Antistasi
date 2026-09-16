#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Client-side render target for A3A_conversations_fnc_say: draws a "listening" icon above the
    speaker's head for _duration seconds so the player can tell who is talking while there are
    no voiceovers. The icon is drawn through walls and grows a screen-edge arrow when the
    speaker is off-screen - useful for pinning down an ambient conversation by ear.

    Every speaker is tracked in A3A_conv_speakers ([unit, endTime] pairs); one shared Draw3D
    handler renders all of them and drops entries that have expired or whose unit died. A fresh
    call for a unit already on the list just extends its endTime.

    Arguments:
    <OBJECT> The speaker
    <NUMBER> Seconds to keep the icon up (default 4)

    Return Value: nil

    Scope: Client
    Environment: Any
    Public: No
*/

#define CONV_SPEAKER_ICON "\A3\ui_f\data\igui\cfg\simpleTasks\types\listen_ca.paa"

params [["_speaker", objNull, [objNull]], ["_duration", 4, [0]]];

if (!hasInterface) exitWith {};
if (isNull _speaker) exitWith {};

private _speakers = missionNamespace getVariable ["A3A_conv_speakers", []];
_speakers = _speakers select { (_x select 0) isNotEqualTo _speaker };
_speakers pushBack [_speaker, time + _duration];
missionNamespace setVariable ["A3A_conv_speakers", _speakers];

if (isNil "A3A_conv_speakerDrawEH") then {
    A3A_conv_speakerDrawEH = addMissionEventHandler ["Draw3D", {
        private _speakers = missionNamespace getVariable ["A3A_conv_speakers", []];
        if (_speakers isEqualTo []) exitWith {};

        _speakers = _speakers select { time < (_x select 1) && {alive (_x select 0)} };
        missionNamespace setVariable ["A3A_conv_speakers", _speakers];

        {
            drawIcon3D [
                CONV_SPEAKER_ICON,
                [1,1,1,0.9],
                getPosATLVisual (_x select 0) vectorAdd [0,0,2.1],
                1, 1, 0,
                "",
                1, 0.03, "PuristaMedium", "center",
                true
            ];
        } forEach _speakers;
    }];
};
