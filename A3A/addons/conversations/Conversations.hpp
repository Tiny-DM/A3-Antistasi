/*
    Conversation registry. Parsed at runtime by A3A_conversations_fnc_getTree.

    class A3A >> Conversations >> <ConversationName>
        displayName   - string, label of the scroll action (interactive only)
        npcTitle      - string, nameplate text after the faction ("Surrendered",
                        "Arms Dealer", "HVT"); $STR_ or literal, blank to omit
        condition     - code string, whether the conversation is offered at all
        root          - string, entry node name (default "root")
        maxDistance   - number, auto-close range in metres (default 5, interactive only)
        onOpen/onClose- code string, fired at session start / end
        ambient       - 0/1, self-plays as subtitles with no dialog (default 0)
        cooldown      - number, min seconds between ambient plays on one trigger unit
        ambientContext- string, ambient only: tag a spawn hook writes onto the group
                        (_group setVariable ["A3A_conv_ambientContext", <ctx>, true]);
                        fn_ambientChatterLoop matches it to choose this conversation
        class Nodes { class <NodeName> : ConvNodeBase { ... }; ... }

    Every code string is compiled with "params ['_npc','_player','_state'];" prepended.
    A $STR_ value is localised on read; a quoted literal is used verbatim (untranslated
    flavour). text / response also take an array of stringtable keys (one picked at
    random), or a two-deep array {{key, voPath}, ...} for later voiceover - the key is
    element 0. Keep ConvNodeBase's field list in sync with fn_getTree.

    Third-party addons extend this by reopening class A3A { class Conversations { ... } }
    and forward-declaring: class ConvNodeBase;
*/

class Conversations {
    // Defaults every node inherits.
    class ConvNodeBase {
        text = "";              // the player's line; this IS the option label. Absent on root.
                                // key, {key, ...} list, or {{key, voPath}, ...}
        textAlt[] = {};         // extra player-line variants, untranslated literals
        response = "";          // the NPC's reply; same forms as text
        responseAlt[] = {};     // extra reply variants, untranslated literals
        responseArgs = "";      // code -> array, applied to the reply with format
        options[] = {};         // child node names; empty -> return to parent's list
        goto = "";              // jump to another node's list instead of returning
        condition = "";         // code -> bool; false hides the option entirely
        requirement = "";       // code -> bool; false shows it disabled and tinted
        tag = "";               // "[Recruit]" / "[Intimidate]" chip text
        tagColor[] = {1,1,1,1};
        exit = 0;               // close the conversation after this response
        repeatable = 0;         // re-fire onSelect on revisits (default: first visit only)
        priority = 0;           // sort order in the option list
        speaker = 0;            // ambient: index into the participants array
        duration = 0;           // subtitle seconds; 0 = computed from text length
        onSelect = "";          // code, runs when chosen, before the response renders
        generator = "";         // code -> array of ad-hoc option hashmaps, appended to options[]
    };

    #include "Content\Test.hpp"
    #include "Content\Watchpost.hpp"
    #include "Content\Petros.hpp"
};
