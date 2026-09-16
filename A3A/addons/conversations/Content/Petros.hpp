/*
    Petros - the rebel quartermaster, the one always-present named NPC. Interactive; the talk
    action is attached in fn_initPetros via fn_addTalkAction. Deliberately spread across
    framework features: a greeting variant pool, repeatable info nodes whose responseArgs pull
    live economy figures, and options that only exist in certain game states (condition).
*/

class Petros {
    displayName = $STR_A3A_conv_petros_action;
    npcTitle = $STR_A3A_conv_petros_title;
    root = "root";
    maxDistance = 5;

    class Nodes {
        class root : ConvNodeBase {
            response = $STR_A3A_conv_petros_greet;
            responseAlt[] = {
                "Back already? What do you need?",
                "Make it quick, I'm counting crates."
            };
            options[] = {"funds", "war", "outlookFlush", "outlookTight", "hqmove", "bye"};
        };

        class funds : ConvNodeBase {
            text = $STR_A3A_conv_petros_funds;
            response = $STR_A3A_conv_petros_funds_r;
            responseArgs = "[floor (server getVariable ['resourcesFIA', 0]), floor (server getVariable ['hr', 0])]";
            repeatable = 1;
            goto = "root";
        };

        // branch: descends a level, children return to this list, framework adds "Back"
        class war : ConvNodeBase {
            text = $STR_A3A_conv_petros_war;
            response = $STR_A3A_conv_petros_war_r;
            responseArgs = "[round tierWar]";
            options[] = {"warTowns", "warMood", "warNext"};
        };
        class warTowns : ConvNodeBase {
            text = $STR_A3A_conv_petros_warTowns;
            response = $STR_A3A_conv_petros_warTowns_r;
        };
        class warMood : ConvNodeBase {
            text = $STR_A3A_conv_petros_warMood;
            response = $STR_A3A_conv_petros_warMood_r;
        };
        class warNext : ConvNodeBase {
            text = $STR_A3A_conv_petros_warNext;
            response = $STR_A3A_conv_petros_warNext_r;
        };

        // only one of these two is ever visible - condition gates on the treasury
        class outlookFlush : ConvNodeBase {
            text = $STR_A3A_conv_petros_outlookFlush;
            response = $STR_A3A_conv_petros_outlookFlush_r;
            condition = "(server getVariable ['resourcesFIA', 0]) > 15000";
            goto = "root";
        };
        class outlookTight : ConvNodeBase {
            text = $STR_A3A_conv_petros_outlookTight;
            response = $STR_A3A_conv_petros_outlookTight_r;
            condition = "(server getVariable ['resourcesFIA', 0]) <= 15000";
            goto = "root";
        };

        // shown only while the HQ is relocating
        class hqmove : ConvNodeBase {
            text = $STR_A3A_conv_petros_hqmove;
            response = $STR_A3A_conv_petros_hqmove_r;
            condition = "missionNamespace getVariable ['A3A_petrosMoving', false]";
            goto = "root";
        };

        class bye : ConvNodeBase {
            text = $STR_A3A_conv_petros_bye;
            response = $STR_A3A_conv_petros_bye_r;
            exit = 1;
        };
    };
};
