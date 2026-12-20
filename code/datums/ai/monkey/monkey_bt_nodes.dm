
/datum/bt_node/ai_behavior/battle_screech/monkey
	screeches = list("roar", "screech")

/// Base equip behavior; handles blacklist updates and key cleanup on finish
/datum/bt_node/ai_behavior/monkey_equip
	var/target_key

/datum/bt_node/ai_behavior/monkey_equip/finish_action(datum/ai_controller/controller, success)
	. = ..()
	if(!success) // Don't try to pick this item up again
		controller.set_blackboard_key_assoc(BB_MONKEY_BLACKLISTITEMS, controller.blackboard[target_key], TRUE)
	controller.clear_blackboard_key(BB_MONKEY_PICKUPTARGET)
	controller.clear_blackboard_key(BB_MONKEY_PICKUP_IS_PICKPOCKET)

/// Equip a weapon off the ground
/datum/bt_node/ai_behavior/monkey_equip/ground

/datum/bt_node/ai_behavior/monkey_equip/ground/setup(datum/ai_controller/controller)
	var/obj/item/target = controller.blackboard[target_key]
	return !QDELETED(target)

/datum/bt_node/ai_behavior/monkey_equip/ground/perform(seconds_per_tick, datum/ai_controller/controller)
	var/async_flags = handle_async()
	if(async_flags)
		return async_flags

	// Someone may have picked it up while we walked over, don't yank it out of their inventory.
	var/obj/item/target = controller.blackboard[target_key]
	if(QDELETED(target) || !isturf(target.loc))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	return start_async()

/datum/bt_node/ai_behavior/monkey_equip/ground/perform_async(datum/ai_controller/controller)
	var/result = equip_item(controller)
	if(!async_still_valid())
		return
	finish_async(result ? AI_BEHAVIOR_SUCCEEDED : AI_BEHAVIOR_FAILED)

/// Pickpocket a weapon from a mob
/datum/bt_node/ai_behavior/monkey_equip/pickpocket

/datum/bt_node/ai_behavior/monkey_equip/pickpocket/setup(datum/ai_controller/controller)
	var/obj/item/target = controller.blackboard[target_key]
	return !QDELETED(target)

/datum/bt_node/ai_behavior/monkey_equip/pickpocket/perform(seconds_per_tick, datum/ai_controller/controller)
	if(controller.blackboard[BB_MONKEY_PICKPOCKETING]) // mid-snatch; wait
		return AI_BEHAVIOR_DELAY
	INVOKE_ASYNC(src, PROC_REF(attempt_pickpocket), controller)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/datum/bt_node/ai_behavior/monkey_equip/pickpocket/proc/attempt_pickpocket(datum/ai_controller/controller)
	var/obj/item/target = controller.blackboard[BB_MONKEY_PICKUPTARGET]
	var/mob/living/victim = target?.loc
	var/mob/living/living_pawn = controller.pawn

	if(!istype(victim))
		finish_action(controller, FALSE)
		return

	victim.visible_message(span_warning("[living_pawn] starts trying to take [target] from [victim]!"), span_danger("[living_pawn] tries to take [target]!"))
	controller.set_blackboard_key(BB_MONKEY_PICKPOCKETING, TRUE)

	var/success = FALSE

	if(do_after(living_pawn, MONKEY_ITEM_SNATCH_DELAY, victim) && !QDELETED(target) && victim.IsReachableBy(living_pawn) && victim.is_holding(target))
		if(!victim.temporarilyRemoveItemFromInventory(target))
			victim.visible_message(span_danger("[living_pawn] tried to snatch [target] from [victim], but failed!"), span_userdanger("[living_pawn] tried to grab your [target.name]!"))
		else
			victim.visible_message(span_danger("[living_pawn] snatches [target] from [victim]."), span_userdanger("[living_pawn] snatched [target]!"))
			success = TRUE
			if(!equip_item(controller))
				target.forceMove(living_pawn.drop_location())

	finish_action(controller, success)

/datum/bt_node/ai_behavior/monkey_equip/pickpocket/finish_action(datum/ai_controller/controller, success)
	. = ..()
	controller.set_blackboard_key(BB_MONKEY_PICKPOCKETING, FALSE)

/// Shared item equip proc
/datum/bt_node/ai_behavior/monkey_equip/proc/equip_item(datum/ai_controller/controller)
	var/mob/living/living_pawn = controller.pawn
	var/obj/item/target = controller.blackboard[BB_MONKEY_PICKUPTARGET]
	var/best_force = controller.blackboard[BB_MONKEY_BEST_FORCE_FOUND]

	if(!isturf(living_pawn.loc))
		return FALSE
	if(!target)
		return FALSE
	if(target.anchored)
		return FALSE

	if(target.force > best_force) // better weapon
		living_pawn.drop_all_held_items()
		living_pawn.put_in_hands(target)
		controller.set_blackboard_key(BB_MONKEY_BEST_FORCE_FOUND, target.force)
		return TRUE

	if(target.slot_flags) // wearable
		living_pawn.dropItemToGround(target, TRUE)
		living_pawn.update_icons()
		if(!living_pawn.equip_to_appropriate_slot(target))
			return FALSE
		return TRUE

	if(length(living_pawn.get_empty_held_indexes())) // any free hand
		living_pawn.put_in_hands(target)
		return TRUE

	return FALSE

/// Gathers weapon upgrade candidates: nearby ground items, then held items of nearby humans.
/datum/target_source/monkey_weapon_upgrade
	/// How far we look for items that nobody is holding
	var/ground_range = 2

/datum/target_source/monkey_weapon_upgrade/collect_candidates(mob/living/pawn, datum/ai_controller/controller, range)
	var/list/candidates = list()
	for(var/obj/item/ground_item in oview(ground_range, pawn))
		candidates += ground_item
	for(var/mob/living/carbon/human/nearby_human in oview(range, pawn))
		candidates += nearby_human.get_held_items()
	return candidates

/// Weapon upgrade candidate: not two-handed, not blacklisted, and hits harder than our bite.
/datum/targeting_strategy/monkey_weapon_upgrade

/datum/targeting_strategy/monkey_weapon_upgrade/is_valid_target(mob/living/living_mob, atom/target, vision_range, datum/ai_controller/controller = null)
	. = ..()
	if(!.)
		return FALSE
	var/obj/item/candidate = target
	if(HAS_TRAIT(candidate, TRAIT_NEEDS_TWO_HANDS) || controller.blackboard[BB_MONKEY_BLACKLISTITEMS][candidate])
		return FALSE
	return candidate.force >= 2 // our bite already does ~2 damage

/// Scans nearby items and mobs for a better weapon and sets BB_MONKEY_PICKUPTARGET
/datum/bt_node/ai_behavior/acquire_target/update_interaction_target/monkey_find_weapon

/datum/bt_node/ai_behavior/acquire_target/update_interaction_target/monkey_find_weapon/can_search(datum/ai_controller/controller)
	var/mob/living/living_pawn = controller.pawn
	if(!living_pawn.get_num_held_items())
		controller.set_blackboard_key(BB_MONKEY_BEST_FORCE_FOUND, 0)
	if(controller.blackboard[BB_MONKEY_GUN_NEURONS_ACTIVATED] && living_pawn.is_holding_item_of_type(/obj/item/gun))
		return FALSE // already have a gun
	return ..()

/datum/bt_node/ai_behavior/acquire_target/update_interaction_target/monkey_find_weapon/pick_final_target(datum/ai_controller/controller, list/filtered_targets, datum/target_priority_strategy/priority_strategy, atom/current_target)
	var/mob/living/living_pawn = controller.pawn
	var/obj/item/best_weapon = GetBestWeapon(controller, filtered_targets, living_pawn.held_items)
	return living_pawn.is_holding(best_weapon) ? null : best_weapon

/datum/bt_node/ai_behavior/acquire_target/update_interaction_target/monkey_find_weapon/on_target_found(datum/ai_controller/controller, atom/target, datum/targeting_strategy/strategy)
	controller.set_blackboard_key(BB_MONKEY_PICKUP_IS_PICKPOCKET, ismob(target.loc) ? TRUE : null)

/// Selects a target from BB_MONKEY_ENEMIES or picks any visible mob if aggressive.
/datum/bt_node/ai_behavior/monkey_set_combat_target
	var/attack_target_key
	var/enemies_key

/datum/bt_node/ai_behavior/monkey_set_combat_target/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/living_pawn = controller.pawn
	var/list/enemies = controller.blackboard[enemies_key]

	if(HAS_TRAIT(living_pawn, TRAIT_PACIFISM) || (!length(enemies) && !controller.blackboard[BB_MONKEY_AGGRESSIVE]))
		living_pawn.set_combat_mode(FALSE)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

	var/list/valids = list()
	for(var/mob/living/possible_enemy in view(MONKEY_ENEMY_VISION, living_pawn))
		if(possible_enemy == living_pawn)
			continue
		if(!enemies[possible_enemy])
			if(!controller.blackboard[BB_MONKEY_AGGRESSIVE])
				continue
			if(HAS_AI_CONTROLLER_TYPE(possible_enemy, /datum/ai_controller/monkey) && !controller.blackboard[BB_MONKEY_TARGET_MONKEYS])
				continue
			if(possible_enemy.incapacitated)
				continue
		valids[possible_enemy] = ceil(100 / (get_dist(living_pawn, possible_enemy) || 1))

	if(!length(valids))
		living_pawn.set_combat_mode(FALSE)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

	living_pawn.set_combat_mode(TRUE)
	controller.set_blackboard_key(attack_target_key, pick_weight(valids))
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Attacks the target mob; SUCCEEDED when target is gone, FAILED when target goes down (Which lets us flush the fucker instead)
/datum/bt_node/ai_behavior/monkey_attack_mob
	var/target_key
	/// seconds_per_tick from the perform() that kicked off the current async attack.
	VAR_PRIVATE/attack_seconds_per_tick = 0
	/// Weapon snapshot from the perform() that kicked off the current async attack.
	VAR_PRIVATE/obj/item/attack_holding_weapon

/datum/bt_node/ai_behavior/monkey_attack_mob/perform(seconds_per_tick, datum/ai_controller/controller)
	var/async_flags = handle_async()
	if(async_flags)
		return async_flags

	var/mob/living/target = controller.blackboard[target_key]
	var/mob/living/living_pawn = controller.pawn
	var/datum/targeting_strategy/strategy = GET_TARGETING_STRATEGY(controller.blackboard[BB_TARGETING_STRATEGY])

	if(QDELETED(target) || !strategy.is_valid_target(living_pawn, target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/obj/item/holding_weapon
	for(var/obj/item/potential_weapon in target.held_items)
		if(!(potential_weapon.item_flags & ABSTRACT))
			holding_weapon = potential_weapon
			break

	attack_seconds_per_tick = seconds_per_tick
	attack_holding_weapon = holding_weapon
	return start_async()

/datum/bt_node/ai_behavior/monkey_attack_mob/perform_async(datum/ai_controller/controller)
	var/mob/living/target = controller.blackboard[target_key]
	var/seconds_per_tick = attack_seconds_per_tick
	var/obj/item/holding_weapon = attack_holding_weapon
	var/attack_results = monkey_attack(controller, target, seconds_per_tick, holding_weapon && DT_PROB(MONKEY_ATTACK_DISARM_PROB, seconds_per_tick), holding_weapon)
	if(!async_still_valid())
		return
	var/succeeded = FALSE
	if(attack_results && !controller.blackboard[BB_MONKEY_AGGRESSIVE])
		succeeded = TRUE
		var/hatred_value = controller.blackboard[BB_MONKEY_ENEMIES][target]
		// A forced target may not have a grudge yet; give it one that can be satisfied.
		if(isnull(hatred_value))
			hatred_value = 1
			controller.set_blackboard_key_assoc(BB_MONKEY_ENEMIES, target, hatred_value)
		if(prob(MONKEY_HATRED_REDUCTION_PROB))
			hatred_value--
			if(hatred_value <= 0)
				controller.remove_thing_from_blackboard_key(BB_MONKEY_ENEMIES, target)
				// The combat tree loops until its target is cleared, even after a successful attack.
				if(controller.blackboard[target_key] == target)
					controller.clear_blackboard_key(target_key)
			else
				controller.set_blackboard_key_assoc(BB_MONKEY_ENEMIES, target, hatred_value)
	finish_async(succeeded ? AI_BEHAVIOR_SUCCEEDED : AI_BEHAVIOR_FAILED)

/datum/bt_node/ai_behavior/monkey_attack_mob/finish_action(datum/ai_controller/controller, succeeded)
	. = ..()
	attack_seconds_per_tick = 0
	attack_holding_weapon = null

/// Attack with held weapon or bite; try to disarm if target is holding something
/datum/bt_node/ai_behavior/monkey_attack_mob/proc/monkey_attack(datum/ai_controller/controller, mob/living/target, seconds_per_tick, disarm, holding_weapon)
	var/mob/living/living_pawn = controller.pawn

	if(living_pawn.next_move > world.time)
		return FALSE

	var/obj/item/gun/gun_to_shoot = locate() in living_pawn.held_items
	if(gun_to_shoot?.can_shoot())
		if(gun_to_shoot != living_pawn.get_active_held_item())
			living_pawn.swap_hand(living_pawn.get_inactive_hand_index())
		controller.ai_interact(target = target, combat_mode = TRUE)
		return TRUE

	var/obj/item/potential_weapon = locate() in living_pawn.held_items
	if(!target.IsReachableBy(living_pawn, potential_weapon?.reach))
		return FALSE

	if(isnull(potential_weapon))
		controller.ai_interact(target = target, modifiers = disarm ? list(RIGHT_CLICK = TRUE) : null, combat_mode = TRUE)
		if(disarm && !isnull(holding_weapon) && controller.blackboard[BB_MONKEY_BLACKLISTITEMS][holding_weapon])
			controller.remove_thing_from_blackboard_key(BB_MONKEY_BLACKLISTITEMS, holding_weapon) //lets try to pickpocket it again
		return TRUE

	if(potential_weapon != living_pawn.get_active_held_item())
		living_pawn.swap_hand(living_pawn.get_inactive_hand_index())
	controller.ai_interact(target = target, combat_mode = TRUE)
	return TRUE

/// Rallies nearby monkeys against the current attack target
/datum/bt_node/ai_behavior/recruit_monkeys
	var/target_key

/datum/bt_node/ai_behavior/recruit_monkeys/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/living_pawn = controller.pawn
	var/mob/living/attack_target = controller.blackboard[target_key]

	for(var/mob/living/nearby_monkey in view(living_pawn, MONKEY_ENEMY_VISION))
		if(QDELETED(nearby_monkey) || !HAS_AI_CONTROLLER_TYPE(nearby_monkey, /datum/ai_controller/monkey))
			continue
		if(!prob(MONKEY_RECRUIT_PROB))
			continue
		nearby_monkey.ai_controller.add_blackboard_key_assoc(BB_MONKEY_ENEMIES, attack_target, MONKEY_RECRUIT_HATED_AMOUNT)

	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/// Idle wander/emote behavior.
/datum/bt_node/ai_behavior/monkey_idle

/datum/bt_node/ai_behavior/monkey_idle/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/living_pawn = controller.pawn
	if(DT_PROB(25, seconds_per_tick) && (living_pawn.mobility_flags & MOBILITY_MOVE) && isturf(living_pawn.loc) && !living_pawn.pulledby)
		var/move_dir = pick(GLOB.alldirs)
		living_pawn.Move(get_step(living_pawn, move_dir), move_dir)
	else if(DT_PROB(1, seconds_per_tick))
		INVOKE_ASYNC(living_pawn, TYPE_PROC_REF(/mob, emote), pick("scratch", "jump", "roll", "tail"))
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

///monkey trees

/datum/bt_node/subtree/monkey_combat
	behavior_tree_json = "code/datums/ai/monkey/monkey_combat.bt.json"

/datum/bt_node/subtree/monkey_find_weapon
	behavior_tree_json = "code/datums/ai/monkey/monkey_find_weapon.bt.json"

/datum/bt_node/subtree/monkey_shenanigans
	behavior_tree_json = "code/datums/ai/monkey/monkey_shenanigans.bt.json"
