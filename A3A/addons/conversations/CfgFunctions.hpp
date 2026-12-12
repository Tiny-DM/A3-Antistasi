class CfgFunctions {
    class ADDON {
        class Core {
            file = QPATHTOFOLDER(functions\Core);
            class ambientCatalog {};
            class buildOptions {};
            class closeConversation {};
            class getTree {};
            class openConversation {};
            class resolveLines {};
            class resolveText {};
            class selectOption {};
        };
        class Client {
            file = QPATHTOFOLDER(functions\Client);
            class ambientChatterLoop {};
        };
        class Server {
            file = QPATHTOFOLDER(functions\Server);
            class playAmbient {};
            class releaseLock {};
            class requestLock {};
        };
        class UI {
            file = QPATHTOFOLDER(functions\UI);
            class conversationDialog {};
            class renderNode {};
            class showSpeaker {};
            class showSubtitle {};
        };
        class Public {
            file = QPATHTOFOLDER(functions\Public);
            class addTalkAction {};
            class removeTalkAction {};
            class say {};
        };
    };
};
