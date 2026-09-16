/*
    Ambient banter for rebel watchpost / roadblock teams (garrison type "rebpost"). The group
    is tagged with ambientContext "watchpost" in fn_garrisonLocal_spawn; fn_ambientChatterLoop
    starts one of these when a player lingers nearby. Two variants so the pick has a choice.
*/

class WatchpostBanter {
    ambient = 1;
    ambientContext = "watchpost";
    cooldown = 300;
    root = "root";

    class Nodes {
        class root : ConvNodeBase {
            response = $STR_A3A_conv_wp1_1;
            speaker = 0;
            options[] = {"n2"};
        };
        class n2 : ConvNodeBase {
            response = $STR_A3A_conv_wp1_2;
            responseAlt[] = {"A goat. Two goats. Put it in the report."};
            speaker = 1;
            options[] = {"n3"};
        };
        class n3 : ConvNodeBase {
            response = $STR_A3A_conv_wp1_3;
            speaker = 0;
            options[] = {"n4"};
        };
        class n4 : ConvNodeBase {
            response = $STR_A3A_conv_wp1_4;
            speaker = 1;
        };
    };
};