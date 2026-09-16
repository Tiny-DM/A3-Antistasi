/*
    THROWAWAY DIAGNOSTIC.

    Bare shell for A3A_GUI_fnc_activeTextTest, which builds a column of clickable test controls
    at runtime to work out which control types actually register clicks / hover when they carry
    no visible text. Delete this file, its include line in dialogs.hpp, the ids.inc block, and
    the fn_activeTextTest.sqf function once the conversation dialog's hit areas are settled.

    Open with:  createDialog "A3A_ActiveTextTest";
*/

#include "ids.inc"

class A3A_ActiveTextTest
{
    idd = A3A_IDD_ACTIVETEXTTEST;
    movingEnable = 0;
    onLoad = "[] spawn A3A_GUI_fnc_activeTextTest";

    class Controls
    {
        class Backdrop : A3A_Background
        {
            idc = -1;
            x = CENTER_X(120);
            y = 12 * GRID_H;
            w = 120 * GRID_W;
            h = 82 * GRID_H;
        };
        class Status : A3A_StructuredText
        {
            idc = A3A_IDC_ATT_STATUS;
            text = "";
            size = GUI_TEXT_SIZE_MEDIUM;
            x = CENTER_X(116);
            y = 14 * GRID_H;
            w = 116 * GRID_W;
            h = 8 * GRID_H;
        };
    };
};
