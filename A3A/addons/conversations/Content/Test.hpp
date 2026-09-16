/*
    Throwaway test content for framework increments 2-5. Delete once real content lands.

    TestConversation - interactive, exercises every parser path: variants, responseArgs,
        descend / return-to-parent / goto / exit, tag + tagColor, requirement, condition
        (hidden), repeatable.
    TestAmbient - self-playing three-line exchange between two speakers.
*/

class TestConversation {
    displayName = $STR_A3A_conv_test_action;
    npcTitle = $STR_A3A_conv_test_title;
    root = "root";
    maxDistance = 12;       // generous for debugStart; real surrender convos sit at ~5
    ambient = 0;

    class Nodes {
        class root : ConvNodeBase {
            // flat key list - resolved with localize at render time, one picked at random
            response[] = {"STR_A3A_conv_test_greet", "STR_A3A_conv_test_greet_2"};
            responseAlt[] = {"You again. Make it quick.", "Whatever you want, ask it."};
            options[] = {"askName", "askWar", "threaten", "bribe", "askSecret", "leave"};
        };

        class askName : ConvNodeBase {
            text = $STR_A3A_conv_test_askName;
            response = $STR_A3A_conv_test_askName_r;     // "They call me %1. ..."
            responseArgs = "[name _npc]";
        };

        class askWar : ConvNodeBase {
            text = $STR_A3A_conv_test_askWar;
            response = $STR_A3A_conv_test_askWar_r;
            options[] = {"askWarSide", "askWarEnd"};      // descends a level
        };
        class askWarSide : ConvNodeBase {
            text = $STR_A3A_conv_test_askWarSide;
            response = $STR_A3A_conv_test_askWarSide_r;
        };
        class askWarEnd : ConvNodeBase {
            text = $STR_A3A_conv_test_askWarEnd;
            // two-deep: element 0 of each is the key, the rest is reserved for voiceover paths
            response[] = {{"STR_A3A_conv_test_askWarEnd_r"}, {"STR_A3A_conv_test_askWarEnd_r2"}};
        };

        class threaten : ConvNodeBase {
            text = $STR_A3A_conv_test_threaten;
            response = $STR_A3A_conv_test_threaten_r;
            tag = $STR_A3A_conv_tag_intimidate;
            tagColor[] = {0.8, 0.33, 0.33, 1};
            requirement = "primaryWeapon _player != ''";  // greyed out unarmed
            onSelect = "_state set ['angered', true]; systemChat 'threaten: onSelect fired (first visit only)'";
            goto = "root";
        };

        class bribe : ConvNodeBase {
            text = $STR_A3A_conv_test_bribe;
            response = $STR_A3A_conv_test_bribe_r;
            tag = "50";
            tagColor[] = {0.81, 0.66, 0.23, 1};
            repeatable = 1;
            goto = "root";
        };

        class askSecret : ConvNodeBase {
            text = $STR_A3A_conv_test_askSecret;
            response = $STR_A3A_conv_test_askSecret_r;
            condition = "false";                           // never shown
        };

        class leave : ConvNodeBase {
            text = $STR_A3A_conv_test_leave;
            response = $STR_A3A_conv_test_leave_r;
            exit = 1;
        };
    };
};

// Deliberately broken - for checking fn_getTree logs referential problems instead of throwing.
// Never referenced by other content.
class TestBroken {
    root = "start";                     // no node named "start"
    class Nodes {
        class root : ConvNodeBase {
            response = "placeholder";
            options[] = {"ghost"};       // no node named "ghost"
        };
    };
};

class TestAmbient {
    ambient = 1;
    cooldown = 60;
    root = "root";

    class Nodes {
        class root : ConvNodeBase {
            response = $STR_A3A_conv_testAmbient_1;
            speaker = 0;
            options[] = {"reply"};
        };
        class reply : ConvNodeBase {
            response = $STR_A3A_conv_testAmbient_2;
            speaker = 1;
            options[] = {"thanks"};
        };
        class thanks : ConvNodeBase {
            response = $STR_A3A_conv_testAmbient_3;
            speaker = 0;
            // no options -> exchange ends
        };
    };
};
