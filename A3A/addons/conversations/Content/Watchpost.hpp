/*
    Ambient banter for rebel watchpost / roadblock teams (garrison type "rebpost"). The group
    is tagged with ambientContext "watchpost" in fn_garrisonLocal_spawn; fn_ambientChatterLoop
    starts one of these when a player lingers nearby. Two variants so the pick has a choice.
*/

class WatchpostBanter : ConvAmbBase {
    ambientContext = "watchpost";

    class Nodes {
        class n1 : ConvAmbBase {
            class Responses {
                response[] = {"Message 1"};
            };
            speaker = 0;
            options[] = {"n2"};
        };

        class n2 : ConvAmbBase {
            class Responses {
                response[] = {"Message 2"};
            };
            speaker = 1;
            options[] = {"n3"};
        };

        class n3 : ConvAmbBase {
            class Responses {
                sequence = 1;
                class l1 : ConvNodeBase {
                    response[] = {"Message 3"};
                };
                class l2 : ConvNodeBase {
                    response[] = {"Message 4"};
                };
            };
            speaker = 0;
        };
    };

};
