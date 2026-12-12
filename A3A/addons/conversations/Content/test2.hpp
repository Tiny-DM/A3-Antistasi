class Nodes {
    class n1 : ConvOptionBase {
        class Responses {
            response[] = {"Message 1"};
        };
        speaker = 0;
        options[] = {"n2"};
    };

    class n2 : ConvOptionBase {
        class Responses {
            response[] = {"Message 2"};
        };
        speaker = 1;
        options[] = {"n3"};
    };

    class n3 : ConvOptionBase {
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
