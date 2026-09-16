/*
    Conversation dialog — branching NPC dialogue UI.

    Bottom-anchored bar, world stays visible above it. Two phases, one shown at a time:
      - NpcGroup    : name plate + NPC line          (the NPC is speaking)
      - ChoiceGroup : scrolling option list + footer  (the player is choosing)

    Controller: A3A_conversations_fnc_conversationDialog (conversations addon). Opened via
    A3A_conversations_fnc_openConversation, not createDialog directly.

    A3A_ConversationDialogDemo2 below is the standalone non-interactive screenshot mock and
    keeps its own controller; A3A_GUI_fnc_conversationDialogDemo is now reference-only.
*/

#include "ids.inc"

#define SCREEN_BOTTOM (safeZoneY + safeZoneH)

#define CONV_W 160
#define CONV_MARGIN_B (7 * GRID_H)

#define CONV_NAMEPLATE_H 5
#define CONV_NPC_H 23
#define CONV_LIST_H 27
#define CONV_FOOTER_H 5
#define CONV_CHOICE_H 32

#define CONV_NPC_Y    (SCREEN_BOTTOM - CONV_MARGIN_B - CONV_NPC_H * GRID_H)
#define CONV_CHOICE_Y (SCREEN_BOTTOM - CONV_MARGIN_B - CONV_CHOICE_H * GRID_H)

class A3A_ConversationDialog
{
    idd = A3A_IDD_CONVERSATION;
    movingEnable = 0;
    onLoad = "[""onLoad""] spawn A3A_conversations_fnc_conversationDialog";
    onUnload = "[""onUnload""] call A3A_conversations_fnc_conversationDialog";

    class Controls
    {
        // ---------------------------------------------------------------- NPC speaking
        class NpcGroup : A3A_ControlsGroupNoScrollbars
        {
            idc = A3A_IDC_CONV_NPCGROUP;
            x = CENTER_X(CONV_W);
            y = CONV_NPC_Y;
            w = CONV_W * GRID_W;
            h = CONV_NPC_H * GRID_H;

            class Controls
            {
                class LineBackground : A3A_Background
                {
                    idc = -1;
                    x = 0;
                    y = CONV_NAMEPLATE_H * GRID_H;
                    w = CONV_W * GRID_W;
                    h = (CONV_NPC_H - CONV_NAMEPLATE_H) * GRID_H;
                };
                class NamePlateBackground : A3A_Background
                {
                    idc = -1;
                    colorBackground[] = A3A_COLOR_TITLEBAR_BACKGROUND;
                    x = 0;
                    y = 0;
                    w = CONV_W * GRID_W;
                    h = CONV_NAMEPLATE_H * GRID_H;
                };
                // transparent overlay over the line area: click anywhere to advance. Declared
                // before the text controls so the engine routes mouse events here rather than
                // to NpcLine, which overlaps it and otherwise grabs the pointer over its text.
                // A3A_StructuredText, not A3A_ActiveText - the latter has no hit area without
                // visible text, and its only click event (MouseButtonClick) lags ~0.5s waiting
                // out the double-click timer. The MouseButtonDown handler is wired in
                // fn_conversationDialog's onLoad.
                class AdvanceButton : A3A_StructuredText
                {
                    idc = A3A_IDC_CONV_ADVANCEBUTTON;
                    text = "";
                    x = 0;
                    y = CONV_NAMEPLATE_H * GRID_H;
                    w = CONV_W * GRID_W;
                    h = (CONV_NPC_H - CONV_NAMEPLATE_H) * GRID_H;
                };
                class NpcName : A3A_TitlebarText
                {
                    idc = A3A_IDC_CONV_NPCNAME;
                    text = "";
                    style = ST_CENTER;
                    x = 2 * GRID_W;
                    y = 0;
                    w = 156 * GRID_W;
                    h = CONV_NAMEPLATE_H * GRID_H;
                };
                class NpcFaction : A3A_TextRight
                {
                    idc = A3A_IDC_CONV_NPCFACTION;
                    text = "";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 110 * GRID_W;
                    y = 0;
                    w = (CONV_W - 112) * GRID_W;
                    h = CONV_NAMEPLATE_H * GRID_H;
                };
                class NpcLine : A3A_StructuredText
                {
                    idc = A3A_IDC_CONV_NPCLINE;
                    text = "";
                    size = GUI_TEXT_SIZE_MEDIUM;
                    x = 3 * GRID_W;
                    y = (CONV_NAMEPLATE_H + 2) * GRID_H;
                    w = (CONV_W - 6) * GRID_W;
                    h = (CONV_NPC_H - CONV_NAMEPLATE_H - 5) * GRID_H;
                };
                class AdvanceHint : A3A_StructuredText
                {
                    idc = A3A_IDC_CONV_ADVANCEHINT;
                    text = "";
                    size = GUI_TEXT_SIZE_SMALL;
                    x = (CONV_W - 45) * GRID_W;
                    y = (CONV_NPC_H - 3.2) * GRID_H;
                    w = 42 * GRID_W;
                    h = 3 * GRID_H;
                };
            };
        };

        // ------------------------------------------------------------- player choosing
        class ChoiceGroup : A3A_ControlsGroupNoScrollbars
        {
            idc = A3A_IDC_CONV_CHOICEGROUP;
            show = 0;
            x = CENTER_X(CONV_W);
            y = CONV_CHOICE_Y;
            w = CONV_W * GRID_W;
            h = CONV_CHOICE_H * GRID_H;

            class Controls
            {
                class Background : A3A_Background
                {
                    idc = -1;
                    x = 0;
                    y = 0;
                    w = CONV_W * GRID_W;
                    h = CONV_CHOICE_H * GRID_H;
                };
                class OptionList : A3A_ControlsGroupNoHScrollbars
                {
                    idc = A3A_IDC_CONV_OPTIONLIST;
                    x = 2 * GRID_W;
                    y = 2 * GRID_H;
                    w = (CONV_W - 4) * GRID_W;
                    h = (CONV_LIST_H - 3) * GRID_H;

                    class Controls {};
                };
                class FooterBackground : A3A_Background
                {
                    idc = -1;
                    colorBackground[] = A3A_COLOR_TITLEBAR_BACKGROUND;
                    x = 0;
                    y = CONV_LIST_H * GRID_H;
                    w = CONV_W * GRID_W;
                    h = CONV_FOOTER_H * GRID_H;
                };
                class Footer : A3A_StructuredText
                {
                    idc = A3A_IDC_CONV_FOOTER;
                    text = "";
                    size = GUI_TEXT_SIZE_SMALL;
                    x = 3 * GRID_W;
                    y = (CONV_LIST_H + 0.5) * GRID_H;
                    w = (CONV_W - 6) * GRID_W;
                    h = (CONV_FOOTER_H - 1) * GRID_H;
                };
            };
        };
    };
};

// Non-interactive screenshot mockup — see fn_conversationDialogDemo2.sqf. Throwaway.
class A3A_ConversationDialogDemo2 : A3A_ConversationDialog
{
    idd = A3A_IDD_CONVERSATION_DEMO2;
    onLoad = "[] spawn A3A_GUI_fnc_conversationDialogDemo2";
    onUnload = "";
};
