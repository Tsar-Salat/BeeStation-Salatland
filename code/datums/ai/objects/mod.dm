/// An AI controller for the MODsuit pathfinder module. It's activated by implant and attaches itself to the user.
/datum/ai_controller/mod
	behavior_tree_json = "code/datums/ai/objects/mod.bt.json"
	max_target_distance = MOD_AI_RANGE //a little spicy but its one specific item that summons it, and it doesnt run otherwise
	ai_movement = /datum/ai_movement/jps/modsuit
	///ID card generated from the suit's required access. Used for pathing.
	var/obj/item/card/id/id_card

/datum/ai_controller/mod/TryPossessPawn(atom/new_pawn)
	if(!istype(new_pawn, /obj/item/mod/control))
		return AI_CONTROLLER_INCOMPATIBLE
	var/obj/item/mod/control/mod = new_pawn
	id_card = new /obj/item/card/id()
	if(length(mod.req_access))
		id_card.access = mod.req_access
	return ..() //Run parent at end

/datum/ai_controller/mod/UnpossessPawn(destroy)
	QDEL_NULL(id_card)
	return ..() //Run parent at end

/datum/ai_controller/mod/get_access()
	return id_card.GetAccess()

/// Flies to the implant holder and attaches to them, ending the recall either way
/datum/bt_node/ai_behavior/move_to_target/mod_attach
	target_key = BB_MOD_TARGET
	finish_on_arrival = FALSE

/datum/bt_node/ai_behavior/move_to_target/mod_attach/perform(seconds_per_tick, datum/ai_controller/controller)
	. = ..()
	if(!(. & AI_BEHAVIOR_FAILED) && controller.pawn.Adjacent(controller.blackboard[target_key]))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/datum/bt_node/ai_behavior/move_to_target/mod_attach/finish_action(datum/ai_controller/controller, succeeded)
	. = ..()
	if(QDELETED(controller)) // end_recall() deletes us, don't end it twice
		return
	var/obj/item/implant/mod/implant = controller.blackboard[BB_MOD_IMPLANT]
	if(succeeded)
		INVOKE_ASYNC(implant.module, TYPE_PROC_REF(/obj/item/mod/module/pathfinder, attach), controller.blackboard[target_key])
	implant.end_recall(succeeded)
