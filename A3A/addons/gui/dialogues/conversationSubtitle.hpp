/*
    A3A_ConversationSubtitle — non-blocking RscTitles overlay for spoken lines.

    One structured-text control, styled to match the base-game subtitle
    (BIS_fnc_showSubtitle): RobotoCondensedBold, centred, shadow 2, bottom edge at
    7/8 screen height, "NAME:<br />line". Used by both the interactive nearby
    transcript and ambient playback, via A3A_conversations_fnc_say.

    Position, colours and final size are applied in A3A_conversations_fnc_showSubtitle
    (fade/clear on a timer, newest line replaces the current one). The values below are
    only the resting state before the first line.
*/

#include "ids.inc"

class A3A_ConversationSubtitle {
    idd = -1;
    movingEnable = 0;
    enableSimulation = 1;
    enableDisplay = 1;
    duration = 10e10;
    fadein = 0;
    fadeout = 0;
    name = "A3A_ConversationSubtitle";
    onLoad = "with uiNameSpace do { A3A_ConversationSubtitle = _this select 0 }";

    class controls {
        class Subtitle {
            access = 0;
            type = 13;
            idc = A3A_IDC_CONV_SUBTITLE_TEXT;
            style = 0x00;
            lineSpacing = 1;
            x = 0.5 - 0.2 * safeZoneW;
            y = safeZoneY + 0.875 * safeZoneH;
            w = 0.4 * safeZoneW;
            h = safeZoneH;
            colorBackground[] = {0,0,0,0};
            colorText[] = {1,1,1,1};
            text = "";
            font = "RobotoCondensedBold";
            size = 0.04;
            class Attributes {
                font = "RobotoCondensedBold";
                align = "center";
                shadow = 2;
                size = "1";
            };
        };
    };
};
