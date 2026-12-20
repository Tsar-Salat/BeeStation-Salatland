/// Accepts anything we could eat or drink.
/datum/targeting_strategy/pickup_item/food_or_drink

/datum/targeting_strategy/pickup_item/food_or_drink/is_valid_target(mob/living/living_mob, atom/target, vision_range, datum/ai_controller/controller = null)
	. = ..()
	if(!. || !isitem(target))
		return FALSE
	if(IS_EDIBLE(target))
		return TRUE
	if(istype(target, /obj/item/reagent_containers/cup/glass) || istype(target, /obj/item/reagent_containers/cup/bowl))
		return target.is_open_container() && target.reagents.total_volume > 0
	return FALSE
