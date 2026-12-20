///Wisdom cow, gives XP to a random skill and speaks wisdoms
/mob/living/basic/cow/wisdom
	name = "wisdom cow"
	desc = "Known for its wisdom, shares it with all."
	gold_core_spawnable = FALSE
	ai_controller = /datum/ai_controller/basic_controller/cow/wisdom

/mob/living/basic/cow/wisdom/Initialize(mapload)
	. = ..()
	ai_controller.set_blackboard_key(BB_BASIC_MOB_SPEAK_LINES, list(
		BB_EMOTE_SAY = GLOB.wisdoms,
		BB_SPEAK_CHANCE = 15,
	))

/mob/living/basic/cow/wisdom/setup_eating()
	return //cannot tame me! and I don't care about eatin' nothing, neither!

/datum/ai_controller/basic_controller/cow/wisdom
	behavior_tree_json = "code/modules/mob/living/basic/farm_animals/cow/cow_wisdom.bt.json"
	//don't give a targeting datum
	blackboard = list(
		BB_BASIC_MOB_TIP_REACTING = FALSE,
		BB_BASIC_MOB_TIPPER = null,
	)

///Give intense wisdom to the attacker if they're being friendly about it
/mob/living/basic/cow/wisdom/attack_hand(mob/living/carbon/user, list/modifiers)
	if(!stat && !user.combat_mode)
		to_chat(user, span_nicegreen("[src] whispers you some intense wisdoms and then disappears!"))
		do_smoke(1, location = get_turf(src))
		qdel(src)
		return
	return ..()
