// Generic BB keys

/// Use this if you need a generic variable for a target
#define BB_CURRENT_TARGET "BB_current_target"
/// Use this if you need a generic variable for a hiding location
#define BB_CURRENT_TARGET_HIDING_LOCATION "BB_current_target_hiding_location"
/// Target of our current movement
#define BB_CURRENT_MOVEMENT_TARGET "BB_current_movement_target"
/// The pawn controlled by this controller
#define BB_MY_PAWN "BB_my_pawn"
/// For any battle screech cooldowns
#define BB_BATTLE_SCREECH_COOLDOWN "BB_battle_screech_cooldown"
/// Something the mob will say when calling reinforcements
#define BB_REINFORCEMENTS_SAY "BB_reinforcements_say"
/// Something the mob will remote when calling reinforcements
#define BB_REINFORCEMENTS_EMOTE "BB_reinforcements_emote"
/// Does this mob call reinforcements?
#define BB_CALLS_REINFORCEMENTS "BB_calls_reinforcements"
/// A target that has called this mob for reinforcements
#define BB_BASIC_MOB_REINFORCEMENT_TARGET "BB_basic_mob_reinforcement_target"
/// The next time at which this mob can call for reinforcements
#define BB_BASIC_MOB_REINFORCEMENTS_COOLDOWN "BB_basic_mob_reinforcements_cooldown"
#define BB_CURRENT_MIN_MOVE_DISTANCE "min_move_distance"
/// time until we should next eat, set by the generic hunger subtree
#define BB_NEXT_HUNGRY "BB_NEXT_HUNGRY"
/// what we're going to eat next
#define BB_FOOD_TARGET "bb_food_target"
///How close a mob must be for us to select it as a target, if that is less than how far we can maintain it as a target
#define BB_AGGRO_RANGE "BB_aggro_range"
///are we ready to breed?
#define BB_BREED_READY "BB_breed_ready"
///maximum kids we can have
#define BB_MAX_CHILDREN "BB_max_children"
/// Whether we are allowed to go looking for a partner
#define BB_FUCKS "BB_can_breed"
/// Set TRUE to suppress a mob's idle wandering
#define BB_DISABLE_IDLE "BB_disable_idle"
/// Store a single or list of emotes at this key
#define BB_EMOTE_KEY "BB_emotes"
/// Text we display when we befriend someone
#define BB_FRIENDLY_MESSAGE "friendly_message"
/// Set while a storm we care about is on the way, see /datum/component/ai_listen_to_weather
#define BB_STORM_APPROACHING "BB_storm_approaching"

///The trait checked by target_priority_strategy/prioritize_trait to return a target with a trait over the rest.
#define BB_TARGET_PRIORITY_TRAIT "target_priority_trait"

/// song instrument blackboard, set by instrument subtrees
#define BB_SONG_INSTRUMENT "BB_SONG_INSTRUMENT"
/// song lines blackboard, set by default on controllers
#define BB_SONG_LINES "song_lines"
/// Set when the mob carries its instrument internally rather than finding one
#define BB_INSTRUMENT_UP_ASS "BB_internal_instrument"

/// A list of what the mob can speak randomly, filled with the keys below
#define BB_BASIC_MOB_SPEAK_LINES "BB_speech_lines"
#define BB_EMOTE_SAY "emote_say"
#define BB_EMOTE_HEAR "emote_hear"
#define BB_EMOTE_SEE "emote_see"
#define BB_EMOTE_SOUND "emote_sound"
#define BB_SPEAK_CHANCE "emote_chance"

/// hamster wheel, searched for by mice
#define BB_HAMSTER_WHEEL "BB_HAMSTER_WHEEL"

// Hunting BB keys

///key that holds our current hunting target
#define BB_CURRENT_HUNTING_TARGET "BB_current_hunting_target"
///key that holds our less priority hunting target
#define BB_LOW_PRIORITY_HUNTING_TARGET "BB_low_priority_hunting_target"
///key that holds the cooldown for our hunting subtree
#define BB_HUNTING_COOLDOWN(type) "BB_HUNTING_COOLDOWN_[type]"
/// cooldown key for the cockroach's ant hunt
#define BB_ROACH_HUNT_COOLDOWN "BB_roach_hunt_cooldown"
/// cooldown key for the mouse's cheese hunt
#define BB_MOUSE_CHEESE_HUNT_COOLDOWN "BB_mouse_cheese_hunt_cooldown"
/// cooldown key for the mouse's cable hunt
#define BB_MOUSE_CABLE_HUNT_COOLDOWN "BB_mouse_cable_hunt_cooldown"
/// Whether we're hungry for a cable
#define BB_MOUSE_WANTS_TO_EAT_CABLE "BB_mouse_wants_to_eat_cable"

// Targeting subtrees

/// How long to wait before attacking a target in range
#define BB_BASIC_MOB_MELEE_DELAY "BB_basic_melee_delay"
/// Key used to store the time we can actually attack
#define BB_BASIC_MOB_MELEE_COOLDOWN_TIMER "BB_basic_melee_cooldown_timer"

#define BB_TARGETING_STRATEGY "targeting_strategy"
#define BB_TARGET_PRIORITY_STRATEGY "target_priority_strategy"
#define BB_HUNT_TARGETING_STRATEGY "hunt_targeting_strategy"
/// some behaviors that check current_target also set this on deep crit mobs
#define BB_BASIC_MOB_EXECUTION_TARGET "BB_basic_execution_target"
/// Target atom written by escape-captivity BT decorators (pawn_buckled_to_obj, pawn_contained_in_obj)
#define BB_BASIC_MOB_ESCAPE_TARGET "BB_basic_mob_escape_target"
/// Blackboard key storing how long your targeting strategy has held a particular target
#define BB_BASIC_MOB_HAS_TARGET_TIME "BB_basic_mob_has_target_time"
///Blackboard key for a whitelist typecache of "things we can target while trying to move"
#define BB_OBSTACLE_TARGETING_WHITELIST "BB_targeting_whitelist"
/// Key for the minimum status at which we want to target mobs (does not need to be specified if CONSCIOUS)
#define BB_TARGET_MINIMUM_STAT "BB_target_minimum_stat"
/// Flag for whether to target only wounded mobs
#define BB_TARGET_WOUNDED_ONLY "BB_target_wounded_only"
/// What typepath the holding object targeting strategy should look for
#define BB_TARGET_HELD_ITEM "BB_target_held_item"
/// Only target mobs with these traits
#define BB_TARGET_ONLY_WITH_TRAITS "BB_target_only_with_traits"

/// Minimum range to keep target within
#define BB_RANGED_SKIRMISH_MIN_DISTANCE "BB_ranged_skirmish_min_distance"
/// Maximum range to keep target within
#define BB_RANGED_SKIRMISH_MAX_DISTANCE "BB_ranged_skirmish_max_distance"

/// When shooting enemies, what method do I use to determine if I can shoot them right now?
#define BB_RANGED_CAN_SHOOT_METHOD "BB_ranged_can_shoot_method"
/// Always try to shoot
#define CAN_SHOOT_METHOD_ALWAYSSHOOT 1
/// Use can_see to determine if enemy is currently shootable
#define CAN_SHOOT_METHOD_CANSEE 2
/// Use los_check to determine if enemy is currently shootable
#define CAN_SHOOT_METHOD_LOSCHECK 3
/// Moveflags to use when determining when to shoot via can_shoot_method = CAN_SHOOT_METHOD_LOSCHECK
#define BB_RANGED_PROJECTILE_MOVE_FLAGS "BB_ranged_projectile_move_flags"

///Targeting keys for something to run away from, if you need to store this separately from current target
#define BB_BASIC_MOB_FLEE_TARGET "BB_basic_flee_target"
#define BB_BASIC_MOB_FLEE_TARGET_HIDING_LOCATION "BB_basic_flee_target_hiding_location"
#define BB_FLEE_TARGETING_STRATEGY "flee_targeting_strategy"
#define BB_BASIC_MOB_FLEE_DISTANCE "BB_basic_flee_distance"
#define DEFAULT_BASIC_FLEE_DISTANCE 9
/// Computed flee destination turf set by find_flee_location and consumed by move_to_target
#define BB_FLEE_LOCATION "BB_flee_location"

/// Generic key for a non-specific targeted action
#define BB_TARGETED_ACTION "BB_TARGETED_action"
/// Generic key for a non-specific action
#define BB_GENERIC_ACTION "BB_generic_action"

// Tipped blackboards

/// Bool that means a basic mob will start reacting to being tipped in its planning
#define BB_BASIC_MOB_TIP_REACTING "BB_basic_tip_reacting"
/// the motherfucker who tipped us
#define BB_BASIC_MOB_TIPPER "BB_basic_tip_tipper"

/// Assoc list of mobs who have damaged us -> Moment at which they damaged us
#define BB_BASIC_MOB_RETALIATE_LIST "BB_basic_mob_shitlist"

/// Chance to randomly acquire a new target
#define BB_RANDOM_AGGRO_CHANCE "BB_random_aggro_chance"
/// Chance to randomly drop all of our targets
#define BB_RANDOM_DEAGGRO_CHANCE "BB_random_deaggro_chance"

/// Flag to set on if you want your mob to STOP running away
#define BB_BASIC_MOB_STOP_FLEEING "BB_basic_stop_fleeing"

///list of foods this mob likes
#define BB_BASIC_FOODS "BB_basic_foods"

///key holding any food we've found
#define BB_TARGET_FOOD "BB_TARGET_FOOD"

///key holding the next time we eat
#define BB_NEXT_FOOD_EAT "BB_next_food_eat"

///key holding our eating cooldown
#define BB_EAT_FOOD_COOLDOWN "BB_eat_food_cooldown"

/// Mob the MOD is trying to attach to
#define BB_MOD_TARGET "BB_mod_target"
/// The implant the AI was created from
#define BB_MOD_IMPLANT "BB_mod_implant"
/// Range for a MOD AI controller.
#define MOD_AI_RANGE 200

// Hostile AI controller blackboard keys

#define BB_FOLLOW_TARGET "BB_FOLLOW_TARGET"
#define BB_ATTACK_TARGET "BB_ATTACK_TARGET"
#define BB_VISION_RANGE "BB_VISION_RANGE"

/// should we skip the faction check for the targetting datum?
#define BB_ALWAYS_IGNORE_FACTION "BB_always_ignore_factions"
///are we in some kind of temporary state of ignoring factions when targetting? can result in volatile results if multiple behaviours touch this
#define BB_TEMPORARILY_IGNORE_FACTION "BB_temporarily_ignore_factions"

// Keys used by one and only one behavior
// Used to hold state without making bigass lists
/// For /datum/bt_node/ai_behavior/acquire_target, what if any field are we using currently
#define BB_FIND_TARGETS_FIELD(type) "bb_find_targets_field_[type]"
