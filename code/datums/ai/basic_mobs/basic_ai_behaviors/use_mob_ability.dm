/// Triggers a mob ability stored in a blackboard key. Fails if the ability is unavailable.
/datum/bt_node/ai_behavior/use_mob_ability
	var/ability_key = BB_GENERIC_ACTION

/datum/bt_node/ai_behavior/use_mob_ability/perform(seconds_per_tick, datum/ai_controller/controller)
	var/datum/action/using_action = controller.blackboard[ability_key]
	if(QDELETED(using_action) || !using_action.is_available())
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	using_action.trigger()
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
