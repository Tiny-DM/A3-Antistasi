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
        class Nodes { class <NodeName> : ConvOptionBase { ... }; ... }

    Every code string is compiled with "params ['_npc','_player','_state'];" prepended.
    A $STR_ value is localised on read; a quoted literal is used verbatim (untranslated
    flavour). text also takes an array of stringtable keys (one picked at random), or a
    two-deep array {{key, voPath}, ...} for later voiceover - the key is element 0.
    response[] is the same, but always authored as an array - there is no bare-value form.
    Keep ConvOptionBase's and ConvNodeBase's field lists in sync with fn_getTree.

    class Nodes holds one entry per node: the conversation root, and every player option (an
    ambient conversation's turns are nodes too, just without text). Every one of these extends
    ConvOptionBase and carries its own class Responses - the node's reply tree.

    A reply tree is recursive and self-similar: every class in it, starting with Responses itself,
    is either a LEAF (no sub-classes - its own response[]/responseAlt[]/responseArgs is the
    output) or a BRANCH (has sub-classes - they're used instead, its own response[] is ignored). A
    branch walks its children in declaration order, skipping any whose condition is false; by
    default only the first passing child is used and the rest are skipped (select), or with
    sequence = 1 every passing child contributes, in order (sequence). Nothing about the shape
    changes with depth, so a branch's child can itself be a branch - a sequence entry can select
    among sub-variants, a variant can itself be a sequence of lines, and so on as deep as a node
    actually needs. See fn_resolveLines.

        class SomeNode : ConvOptionBase {
            text = $STR_...;                          // omitted on root / ambient turns
            class Responses { response[] = {$STR_...}; };                 // one line: a leaf
        };

        class SomeOtherNode : ConvOptionBase {
            text = $STR_...;
            class Responses {                                   // a sequence of two lines
                sequence = 1;
                class l1 : ConvNodeBase { response[] = {$STR_...}; };
                class l2 : ConvNodeBase {                         // itself a select-branch
                    class tight : ConvNodeBase { condition = "..."; response[] = {$STR_...}; };
                    class flush : ConvNodeBase { response[] = {$STR_...}; };  // catch-all, last
                };
            };
        };

    Put the most specific conditions first in a select-branch and a condition-less child (defaults
    to always-true) last as the catch-all - the same "most restrictive first" rule applies at every
    depth. ConvOptionBase provides no class Responses of its own; every node declares its own in
    full.

    Third-party addons extend this by reopening class A3A { class Conversations { ... } }
    and forward-declaring: class ConvNodeBase; class ConvOptionBase;
*/

class Conversations {
    // Base classes for nodes and conversations
    class ConvIntBase {         // interactive conversation base class
        displayName = "Talk";   // name of the interactive talking action
        npcTitle = "PLACEHOLDER"; // title of the conversation that displays in the top right
        root = "root";          // base node to return to
        maxDistance = 5;        // max distance the node is accessible from
        ambient = 0;
        onOpen = "";
        onClose = "";
    };

    class ConvAmbBase {         // ambient conversation base class
        ambientContext = "";    // grouping of conversation, used for parsing available conversations
        cooldown = 300;         // cooldown before another conversation can play
        root = "root";
        ambient = 1;
        onOpen = "";
        onClose = "";
    };

    class ConvNodeBase {        // any class in a node's reply tree - a leaf or a branch, see the
                                 // header comment above
        response[] = {};        // the NPC's line(s); stringtable key(s), literal(s), or
                                 // {{key, voPath}, ...}. Ignored if this class has children.
        responseAlt[] = {};     // extra reply variants, untranslated literals
        responseArgs = "";      // code -> array, applied to the reply with format
        condition = "";         // code -> bool; false skips this class (and any children) entirely
        sequence = 0;           // branch only: 0 = first passing child wins, rest skipped
                                 // (select); 1 = every passing child contributes, in order
        duration = 0;            // leaf only: subtitle seconds; 0 = computed from text length
    };

    class ConvOptionBase {      // one entry under class Nodes: the root, an ambient turn, or a
                                 // player option
        text = "";               // the player's line; this IS the option label. Absent on root
                                  // and ambient turns. key, {key, ...} list, or {{key, voPath}, ...}
        textAlt[] = {};          // extra player-line variants, untranslated literals
        options[] = {};          // child node names; empty -> return to parent's list
        goto = "";                // jump to another node's list instead of returning
        condition = "";           // code -> bool; false hides the option entirely
        requirement = "";         // code -> bool; false shows it disabled and tinted
        tag = "";                  // "[Recruit]" / "[Intimidate]" chip text
        tagColor[] = {1,1,1,1};
        exit = 0;                   // close the conversation after this response
        repeatable = 0;              // re-fire onSelect on revisits (default: first visit only)
        priority = 0;                 // sort order in the option list
        speaker = 0;                   // ambient: index into the participants array
        onSelect = "";                  // code, runs when chosen, before the response renders
        generator = "";                  // code -> array of ad-hoc option hashmaps, appended to options[]

        // ConvOptionBase provides no class Responses of its own - every node declares its own
        // reply tree in full. See the header comment above for the shape.
    };

    #include "Content\Watchpost.hpp"
    #include "Content\Petros.hpp"
};
