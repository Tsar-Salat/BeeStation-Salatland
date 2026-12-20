/datum/ai_controller/basic_controller/turtle
	behavior_tree_json = "code/modules/mob/living/basic/space_fauna/turtle/turtle.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_BASIC_MOB_SPEAK_LINES = list(
			BB_EMOTE_HEAR = list("snores.", "yawns."),
			BB_EMOTE_SEE = list("stretches out their neck.", "looks around slowly."),
			BB_SPEAK_CHANCE = 1,
		),
	)

	ai_movement = /datum/ai_movement/basic_avoidance
