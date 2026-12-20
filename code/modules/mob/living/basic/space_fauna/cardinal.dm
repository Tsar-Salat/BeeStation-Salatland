/mob/living/basic/cardinal
	name = "cardinal"
	desc = "A cardinal!"
	icon_state = "cardinal"
	icon_living = "cardinal"
	icon_dead = "cardinal_dead"
	held_state = "cardinal"
	speak_emote = list("chirps")
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "bops"
	response_disarm_simple = "bop"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	friendly_verb_continuous = "nudges"
	friendly_verb_simple = "nudge"
	mob_biotypes = MOB_ORGANIC | MOB_BEAST
	gold_core_spawnable = FRIENDLY_SPAWN
	mob_size = MOB_SIZE_SMALL
	can_be_held = TRUE
	worn_slot_flags = ITEM_SLOT_HEAD
	pass_flags = PASSTABLE | PASSMOB
	density = FALSE
	butcher_results = list(/obj/item/food/meat/slab = 1)
	ai_controller = /datum/ai_controller/basic_controller/cardinal

/mob/living/basic/cardinal/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_VENTCRAWLER_ALWAYS, INNATE_TRAIT)
	AddElement(/datum/element/ai_retaliate)

/datum/ai_controller/basic_controller/cardinal
	behavior_tree_json = "code/modules/mob/living/basic/space_fauna/cardinal.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_BASIC_MOB_SPEAK_LINES = list(
			BB_EMOTE_SAY = list("Chirp.", "Chirp?", "Squawk.", "Squawk!"),
			BB_EMOTE_HEAR = list("squeaks.", "hisses.", "squeals."),
			BB_EMOTE_SEE = list("pecks at the ground.", "flaps its wings."),
			BB_EMOTE_SOUND = list('sound/mobs/non-humanoids/bird/squawk.ogg'),
			BB_SPEAK_CHANCE = 2,
		),
	)

	ai_traits = PASSIVE_AI_FLAGS
	ai_movement = /datum/ai_movement/basic_avoidance
