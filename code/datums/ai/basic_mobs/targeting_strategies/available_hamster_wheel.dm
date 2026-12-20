/// Accepts visible, anchored hamster wheels that nothing is running in.
/datum/targeting_strategy/available_hamster_wheel

/datum/targeting_strategy/available_hamster_wheel/is_valid_target(mob/living/living_mob, atom/target, vision_range, datum/ai_controller/controller = null)
	. = ..()
	if(!.)
		return FALSE
	var/obj/machinery/power/port_gen/hamster_wheel/wheel = target
	if(!istype(wheel) || !wheel.anchored || wheel.active || wheel.occupant)
		return FALSE
	return can_see(living_mob, wheel, vision_range)
