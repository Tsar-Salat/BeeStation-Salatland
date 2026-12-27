/datum/mutation/acidooze
	name = "Acidic Hands"
	desc = "Allows an Oozeling to metabolize some of their blood into acid, concentrated on their hands."
	quality = POSITIVE
	locked = TRUE
	instability = 30
	power_path = /datum/action/cooldown/spell/touch/mutation/acidooze
	power_coeff = 1
	energy_coeff = 1
	synchronizer_coeff = 1
	species_allowed = list(SPECIES_OOZELING)

/datum/action/cooldown/spell/touch/mutation/acidooze
	name = "Acidic Hands"
	desc = "Concentrate to make some of your blood become acidic."
	spell_requirements = null
	cooldown_time = 10 SECONDS
	button_icon_state = "summons"
	invocation_type = INVOCATION_NONE
	antimagic_flags = NONE
	hand_path = /obj/item/melee/touch_attack/mutation/acidooze
	/// How much acid we smear
	var/acid_volume = 15
	/// How much blood each use costs
	var/blood_cost = 20

/datum/action/cooldown/spell/touch/mutation/acidooze/is_valid_target(atom/cast_on)
	return TRUE

/datum/action/cooldown/spell/touch/mutation/acidooze/cast_on_hand_hit(obj/item/melee/touch_attack/hand, atom/victim, mob/living/carbon/caster)
	if(caster.get_blood_volume() < (blood_cost * 2))
		to_chat(caster, span_warning("You don't have enough blood to do that!"))
		return FALSE
	if(!victim.acid_act(50, acid_volume))
		to_chat(caster, span_notice("You cannot dissolve this object."))
		return FALSE
	caster.visible_message(span_warning("[caster] rubs globs of vile stuff all over [victim]."))
	caster.adjust_blood_volume(-blood_cost)
	return TRUE

/obj/item/melee/touch_attack/mutation/acidooze
	name = "\improper acidic hand"
	desc = "Keep away from children, paperwork, and children doing paperwork."
	icon = 'icons/effects/blood.dmi'
	icon_state = "bloodhand_left"
	inhand_icon_state = "fleshtostone"
	var/static/icon_left = "bloodhand_left"
	var/static/icon_right = "bloodhand_right"

/obj/item/melee/touch_attack/mutation/acidooze/equipped(mob/user, slot)
	. = ..()
	//these are intentionally inverted
	icon_state = (user.get_held_index_of_item(src) % 2) ? icon_right : icon_left
	to_chat(user, "<span class ='warning'>You secrete acid into your hand.</span>")
