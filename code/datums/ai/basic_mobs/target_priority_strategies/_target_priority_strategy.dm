/// Target priority datum, exists to allow target acquisition behaviors to have custom selection policies. Singleton.
/datum/target_priority_strategy

/// Returns a number representing the priority of a target, higher -> more likely to be selected.
/datum/target_priority_strategy/proc/get_target_priority(datum/ai_controller/controller, atom/target)
	return 1

/// Returns a single atom from the list of passed targets
/datum/target_priority_strategy/proc/select_target(datum/ai_controller/controller, list/atom/targets)
	var/list/target_priorities = list()
	for (var/atom/target as anything in targets)
		target_priorities[target] = get_target_priority(controller, target)
	return pick_weight(target_priorities)

/// Returns TRUE if candidate may replace current_target during a reselection pass.
/// The default is sticky on ties to avoid otherwise-equivalent targets changing every search tick.
/datum/target_priority_strategy/proc/can_replace_target(datum/ai_controller/controller, atom/current_target, atom/candidate)
	return get_target_priority(controller, candidate) > get_target_priority(controller, current_target)

/// Selects the closest candidate.
/datum/target_priority_strategy/nearest

/datum/target_priority_strategy/nearest/get_target_priority(datum/ai_controller/controller, atom/target)
	return -get_dist(controller.pawn, target)

/datum/target_priority_strategy/nearest/select_target(datum/ai_controller/controller, list/atom/targets)
	return get_closest_atom(/atom/, targets, get_turf(controller.pawn))

/// Selects candidates carrying the trait configured in trait_key before candidates without it.
/datum/target_priority_strategy/prioritize_trait
	/// Blackboard key holding the trait which identifies preferred targets.
	var/trait_key = BB_TARGET_PRIORITY_TRAIT

/datum/target_priority_strategy/prioritize_trait/get_target_priority(datum/ai_controller/controller, atom/target)
	return HAS_TRAIT(target, controller.blackboard[trait_key]) ? 2 : 1

/datum/target_priority_strategy/prioritize_trait/select_target(datum/ai_controller/controller, list/atom/targets)
	var/list/priority_targets = list()
	var/priority_trait = controller.blackboard[trait_key]
	for(var/atom/target in targets)
		if(HAS_TRAIT(target, priority_trait))
			priority_targets += target
	return ..(controller, length(priority_targets) ? priority_targets : targets)
