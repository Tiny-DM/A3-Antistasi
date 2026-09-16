#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
/*
    Shared line-delivery primitive: shows one spoken line to every player within radius of the
    speaker, minus the player currently in the interactive dialog (they already have the line
    in the box). Used by the interactive nearby-transcript and, later, by ambient playback.

    The line goes to the A3A_ConversationSubtitle overlay (held for _duration, then faded) and
    also to systemChat as a persistent scrollback record. The name line is tinted by the
    speaker's side; the spoken text stays white.

    Arguments:
    <OBJECT> The speaker
    <STRING> The line, already resolved and localised
    <NUMBER> Hearing radius in metres (default 20)
    <NUMBER> Seconds to hold the line before it fades (default 0 = computed from length)
    <STRING> Name to show instead of the speaker's own (default "")

    Return Value: nil

    Scope: Server
    Environment: Unscheduled, server
    Public: No
*/

params [["_speaker", objNull, [objNull]], ["_text", "", [""]], ["_radius", 20, [0]], ["_duration", 0, [0]], ["_nameOverride", "", [""]]];

if (isNull _speaker || {_text isEqualTo ""}) exitWith {};

private _near = (call A3A_fnc_playableUnits) inAreaArray [_speaker, _radius, _radius];
private _holder = missionNamespace getVariable ["A3A_conv_busy", objNull];
if (!isNull _holder) then { _near = _near - [_holder] };
if (_near isEqualTo []) exitWith {};

private _speakerName = [name _speaker, _nameOverride] select (_nameOverride isNotEqualTo "");
if (_duration <= 0) then { _duration = (2 + 0.055 * count _text) max 2.5 min 12 };

// desaturated side colours - readable where CfgMarkerColors is not
private _sideColors = createHashMapFromArray [
    [west, "#678B9B"],
    [independent, "#95B846"],
    [east, "#B13339"],
    [civilian, "#CF6DC7"]
];
private _nameColor = _sideColors getOrDefault [side _speaker, "#5A595A"];

[_speakerName, _text, _duration, _nameColor] remoteExec ["A3A_conversations_fnc_showSubtitle", _near];
[_speaker, _duration] remoteExec ["A3A_conversations_fnc_showSpeaker", _near];
[format ["%1: %2", _speakerName, _text]] remoteExec ["systemChat", _near];
