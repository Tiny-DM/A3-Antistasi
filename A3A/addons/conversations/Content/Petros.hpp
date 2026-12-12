class Petros : ConvIntBase {
    displayName = "Talk";
    npcTitle = "Petros";
    root = "n1";

    class Nodes {
        class n1 : ConvOptionBase {
            class Responses {
                response[] = {"NPC Request Response"};
            };
            options[] = {"n3", "n4", "n5"};
        };

        class n3 : ConvOptionBase {
            text = "Player Question 1";
            class Responses {
                response[] = {"NPC Response 1"};
            };
            options[] = {"n13", "n14"};
        };

        class n13 : ConvOptionBase {
            text = "Player Question 1 1";
            class Responses {
                response[] = {"NPC Response 1 1"};
            };
        };

        class n14 : ConvOptionBase {
            text = "Player Question 1 2";
            class Responses {
                response[] = {"NPC Response 1 2 (goto)"};
            };
        };

        class n4 : ConvOptionBase {
            text = "Player Question 2";
            class Responses {
                sequence = 1;
                class l1 : ConvNodeBase {
                    response[] = {"NPC Response 2"};
                };
                class l2 : ConvNodeBase {
                    class n11 : ConvNodeBase {
                        condition = "server getVariable ['resourcesFIA', 0] > 5000";
                        response[] = {"NPC Response 2 1 (High Money)"};
                    };
                    class n12 : ConvNodeBase {
                        condition = "server getVariable ['resourcesFIA', 0] < 5000";
                        response[] = {"NPC Response 2 2 (Low Money)"};
                    };
                };
            };
        };

        class n5 : ConvOptionBase {
            text = "Player Exit";
            class Responses {
                response[] = {"NPC Exit Response"};
            };
            exit = 1;
        };
    };
};
