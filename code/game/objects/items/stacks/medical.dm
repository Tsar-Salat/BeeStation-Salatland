#define CREATURE_HEAL_AMOUNT 20

/obj/item/stack/medical
	name = "medical pack"
	singular_name = "medical pack"
	icon = 'icons/obj/stacks/miscellaneous.dmi'
	amount = 12
	max_amount = 12
	w_class = WEIGHT_CLASS_TINY
	full_w_class = WEIGHT_CLASS_TINY

	throw_speed = 3
	stamina_damage = 0
	stamina_cost = 0
	stamina_critical_chance = 0

	resistance_flags = FLAMMABLE
	max_integrity = 40
	novariants = FALSE
	item_flags = NOBLUDGEON
	cost = 250
	source = /datum/robot_energy_storage/medical
	merge_type = /obj/item/stack/medical
	///Can it heal simple animals?
	var/heal_creatures = FALSE
	///How much brute does it heal on the selected limb?
	var/heal_brute = 0
	///How much burn does it heal on the selected limb?
	var/heal_burn = 0
	///Blood it soaks up as a dressing before falling away, 0 if it isn't one
	var/absorption_capacity = 0
	///Share of the limb's bleeding that gets through it as a dressing
	var/dressing_bleed_factor = 1
	///Closes one cut or puncture of up to this much damage
	var/stitch_damage = 0
	///How long does it take to apply on yourself?
	var/self_delay = 2 SECONDS
	///How long does it take to apply on someone else?
	var/other_delay = 0
	///Played when starting to apply it
	var/heal_begin_sound
	///Sound to volume, played once applied
	var/list/heal_end_sounds

CREATION_TEST_IGNORE_SUBTYPES(/obj/item/stack/medical)

/obj/item/stack/medical/attack(mob/living/M, mob/user)
	if(!M || !user) //If no mob, user and if we can't inject the mob just return
		return

	if(M.stat == DEAD && !absorption_capacity)
		to_chat(user, span_danger("\The [M] is dead, you cannot help [M.p_them()]!"))
		return

	if(!iscarbon(M) && !isanimal(M))
		to_chat(user, span_danger("You don't know how to apply \the [src] to [M]!"))
		return

	if(M in user.do_afters) //One at a time, please.
		return

	if(isanimal(M))
		var/mob/living/simple_animal/critter = M
		if(!(critter.healable))
			to_chat(user, span_notice("You cannot use [src] on [M]!"))
			return
		if(critter.health == critter.maxHealth)
			to_chat(user, span_notice("[M] is at full health."))
			return
		if(!heal_creatures) //simplemobs can only take brute damage, and can only benefit from items intended to heal it
			to_chat(user, span_notice("[src] won't help [M] at all."))
			return
		M.heal_bodypart_damage(CREATURE_HEAL_AMOUNT)
		user.visible_message(span_green("[user] applies [src] on [M]."), span_green("You apply [src] on [M]."))
		use(1)
		return

	var/datum/task/select_bodyzone_task = user.select_bodyzone(M, FALSE, BODYZONE_STYLE_MEDICAL)
	select_bodyzone_task.continue_with(CALLBACK(src, PROC_REF(do_application), M, user))

/obj/item/stack/medical/add_context_interaction(datum/screentip_context/context, mob/user, atom/target)
	if(iscarbon(target))
		if(absorption_capacity)
			context.add_left_click_action("Bandage")
		else if(stitch_damage)
			context.add_left_click_action("Stitch")
		else
			context.add_left_click_action("Treat")
	else if(isanimal(target) && heal_creatures)
		context.add_left_click_action("Heal")

/obj/item/stack/medical/proc/do_application(mob/living/M, mob/user, zone_selected)
	if (!zone_selected)
		return
	if (isliving(M) && !M.try_inject(user, zone_selected, injection_flags = INJECT_TRY_SHOW_ERROR_MESSAGE))
		return
	if (!user.can_interact_with(M, TRUE))
		to_chat(user, span_danger("You cannot reach [M]!"))
		M.balloon_alert(user, "You cannot reach that.")
		return
	if (!user.can_interact_with(src, TRUE))
		to_chat(user, span_danger("You cannot reach [src]!"))
		M.balloon_alert(user, "You cannot reach that.")
		return
	if(M.stat == DEAD && !absorption_capacity)
		to_chat(user, span_danger("\The [M] is dead, you cannot help [M.p_them()]!"))
		M.balloon_alert(user, "[M] is dead.")
		return
	if(!iscarbon(M))
		to_chat(user, span_danger("You don't know how to apply \the [src] to [M]!"))
		M.balloon_alert(user, "You cannot use that.")
		return
	var/obj/item/bodypart/affecting
	var/mob/living/carbon/C = M
	affecting = C.get_bodypart(check_zone(zone_selected))

	if(M in user.do_afters) //One at a time, please.
		return

	if(!affecting) //Missing limb?
		to_chat(user, span_warning("[C] doesn't have \a [parse_zone(zone_selected)]!"))
		C.balloon_alert(user, "[C] has no [parse_zone(zone_selected)]!")
		return

	if(!IS_ORGANIC_LIMB(affecting))
		to_chat(user, span_warning("Medicine won't work on a robotic limb!"))
		C.balloon_alert(user, "Cannot use on robotic limb!")
		return

	var/valid = FALSE
	var/message = null

	// a half-soaked dressing can be swapped for a fresh one
	if(absorption_capacity)
		if(affecting.dressing_type && affecting.dressing_soaked < initial(affecting.dressing_type.absorption_capacity) / 2)
			message = "[C]'s [parse_zone(zone_selected)] is already bandaged!"
		else if(affecting.get_bleed_rate())
			valid = TRUE
		else
			message = "[C]'s [parse_zone(zone_selected)] isn't bleeding!"
	else if(stitch_damage)
		if(length(affecting.get_stitchable_wounds(stitch_damage)))
			valid = TRUE
		else
			message = "You can't find any wounds you can stitch shut."
	else if(!affecting.brute_dam && !affecting.burn_dam)
		message = "[M]'s [parse_zone(zone_selected)] isn't hurt!</span>"
	else if((affecting.brute_dam && !affecting.burn_dam && !heal_brute) || (affecting.burn_dam && !affecting.brute_dam && !heal_burn)) //suffer
		message = "This type of medicine isn't appropriate for this type of wound."
	else
		valid = TRUE

	if (!valid)
		to_chat(user, span_warning("[message]"))
		C.balloon_alert(user, message)
		return

	if(heal_begin_sound && (C == user || other_delay))
		playsound(C, heal_begin_sound, 75, TRUE, MEDIUM_RANGE_SOUND_EXTRARANGE)
	if(C == user)
		user.visible_message(span_notice("[user] starts to apply [src] on [user.p_them()]self..."), span_notice("You begin applying [src] on yourself..."))
		if(!do_after(user, self_delay, M))
			return
	else if(other_delay)
		user.visible_message(span_notice("[user] starts to apply [src] on [M]..."), span_notice("You begin applying [src] on [M]..."))
		if(!do_after(user, other_delay, M))
			return

	if(absorption_capacity)
		affecting.set_dressing(type)
		if (C.is_bleeding())
			C.balloon_alert(user, "You reduce [M == user ? "your" : M.p_their()] bleeding to [C.get_bleed_rate_string()]")
		else
			C.balloon_alert(user, "You stop [M == user ? "your" : M.p_their()] bleeding!")
	else if(stitch_damage)
		var/list/stitchable = affecting.get_stitchable_wounds(stitch_damage)
		if(!length(stitchable))
			to_chat(user, span_warning("You can't find any wounds you can stitch shut."))
			return
		var/datum/wound/wound = pick(stitchable)
		C.balloon_alert(user, "You stitch the [wound.desc] shut.")
		affecting.heal_wound(wound)
	else
		C.balloon_alert(user, "You apply [src] to [M == user ? "yourself" : M].")

	for(var/sound in heal_end_sounds)
		playsound(C, sound, heal_end_sounds[sound], TRUE, MEDIUM_RANGE_SOUND_EXTRARANGE)
	user.visible_message(span_green("[user] applies [src] to [M]."), span_green("You apply [src] to [M]."))
	if((heal_brute || heal_burn) && affecting.heal_damage(heal_brute, heal_burn))
		C.update_damage_overlays()
	use(1)

/obj/item/stack/medical/bruise_pack
	name = "bruise pack"
	singular_name = "bruise pack"
	desc = "A therapeutic gel pack and bandages designed to treat blunt-force trauma."
	icon_state = "brutepack"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	amount = 6
	max_amount = 6
	heal_brute = 15
	heal_creatures = TRUE
	self_delay = 4 SECONDS
	other_delay = 2 SECONDS
	grind_results = list(/datum/reagent/medicine/styptic_powder = 15)
	merge_type = /obj/item/stack/medical/bruise_pack

/obj/item/stack/medical/bruise_pack/one
	amount = 1

/obj/item/stack/medical/bruise_pack/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] is bludgeoning [user.p_them()]self with [src]! It looks like [user.p_theyre()] trying to commit suicide!"))
	return BRUTELOSS

/obj/item/stack/medical/ointment
	name = "ointment"
	desc = "Used to treat those nasty burn wounds."
	icon_state = "ointment"
	lefthand_file = 'icons/mob/inhands/equipment/medical_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/medical_righthand.dmi'
	amount = 8
	max_amount = 8
	heal_burn = 5
	self_delay = 4 SECONDS
	other_delay = 2 SECONDS
	grind_results = list(/datum/reagent/medicine/silver_sulfadiazine = 5)
	merge_type = /obj/item/stack/medical/ointment

/obj/item/stack/medical/ointment/one
	amount = 1

/obj/item/stack/medical/ointment/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] is squeezing \the [src] into [user.p_their()] mouth! Don't [user.p_they()] know that stuff is toxic?"))
	return TOXLOSS

/obj/item/stack/medical/mesh
	name = "regenerative mesh"
	desc = "A bacteriostatic mesh used to dress burns."
	gender = PLURAL
	singular_name = "mesh piece"
	icon_state = "regen_mesh"
	amount = 15
	max_amount = 15
	heal_burn = 10
	self_delay = 3 SECONDS
	other_delay = 1 SECONDS
	grind_results = list(/datum/reagent/medicine/spaceacillin = 2)
	merge_type = /obj/item/stack/medical/mesh
	heal_begin_sound = /datum/sound_effect/regen_mesh_begin
	heal_end_sounds = list(/datum/sound_effect/regen_mesh_end = 75)
	///Is the sterile packaging open?
	var/is_open = TRUE

/obj/item/stack/medical/mesh/Initialize(mapload, new_amount, merge, mob/user)
	. = ..()
	if(amount == max_amount)
		is_open = FALSE
		update_appearance()

/obj/item/stack/medical/mesh/update_icon_state()
	. = ..()
	if(!is_open)
		icon_state = "[initial(icon_state)]_closed"

/obj/item/stack/medical/mesh/attack(mob/living/M, mob/user)
	if(!is_open)
		balloon_alert(user, "open it first!")
		return
	return ..()

/obj/item/stack/medical/mesh/attack_hand(mob/user, list/modifiers)
	if(!is_open && user.get_inactive_held_item() == src)
		balloon_alert(user, "open it first!")
		return
	return ..()

/obj/item/stack/medical/mesh/attack_hand_secondary(mob/user, list/modifiers)
	if(!is_open)
		balloon_alert(user, "open it first!")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	return ..()

/obj/item/stack/medical/mesh/attack_self(mob/user)
	if(!is_open)
		is_open = TRUE
		balloon_alert(user, "opened")
		update_appearance()
		playsound(src, 'sound/items/poster_ripped.ogg', 20, TRUE)
		return
	return ..()

/obj/item/stack/medical/mesh/advanced
	name = "advanced regenerative mesh"
	desc = "An advanced mesh made with aloe extracts and sterilizing chemicals, used to treat burns."
	icon_state = "aloe_mesh"
	heal_burn = 15
	merge_type = /obj/item/stack/medical/mesh/advanced

/obj/item/stack/medical/gauze
	name = "medical gauze"
	desc = "A roll of elastic cloth that is extremely effective at stopping bleeding, heals minor bruising."
	icon_state = "gauze"
	absorption_capacity = 50
	dressing_bleed_factor = 0.25
	heal_begin_sound = /datum/sound_effect/bandage_begin
	heal_end_sounds = list(/datum/sound_effect/bandage_end = 75, /datum/sound_effect/cloth_rip = 50)
	heal_creatures = TRUE //Enables gauze to be used on simplemobs for healing
	max_amount = 12
	merge_type = /obj/item/stack/medical/gauze

/obj/item/stack/medical/gauze/attackby(obj/item/I, mob/user, list/modifiers)
	if(I.tool_behaviour == TOOL_WIRECUTTER || (I.sharpness >= SHARP))
		if(get_amount() < 2)
			to_chat(user, span_warning("You need at least two gauzes to do this!"))
			return
		new /obj/item/stack/sheet/cotton/cloth(user.drop_location())
		if(IsReachableBy(user))
			user.visible_message(
				span_notice("[user] cuts [src] into pieces of cloth with [I]."),
				span_notice("You cut [src] into pieces of cloth with [I]."),
				span_hear("You hear cutting.")
			)
		else //telekinesis
			visible_message(
				span_notice("[I] cuts [src] into pieces of cloth."),
				blind_message = span_hear("You hear cutting.")
			)
		use(2)
	else
		return ..()

/obj/item/stack/medical/gauze/suicide_act(mob/living/user)
	user.visible_message(span_suicide("[user] begins tightening \the [src] around [user.p_their()] neck! It looks like [user.p_they()] forgot how to use medical supplies!"))
	return OXYLOSS

/obj/item/stack/medical/gauze/improvised
	name = "improvised gauze"
	singular_name = "improvised gauze"
	desc = "A roll of cloth roughly cut from something that can stop bleeding, but does not heal wounds."
	absorption_capacity = 25
	dressing_bleed_factor = 0.5
	heal_creatures = FALSE
	merge_type = /obj/item/stack/medical/gauze/improvised

/obj/item/stack/medical/gauze/adv
	name = "sterilized medical gauze"
	desc = "A roll of elastic sterilized cloth that is extremely effective at stopping bleeding, heals minor wounds and cleans them."
	singular_name = "sterilized medical gauze"
	self_delay = 0.5 SECONDS
	merge_type = /obj/item/stack/medical/gauze/adv

/obj/item/stack/medical/gauze/adv/one
	amount = 1

/obj/item/stack/medical/suture
	name = "sutures"
	desc = "Basic sterile sutures used to seal up cuts and stop bleeding."
	gender = PLURAL
	singular_name = "suture"
	icon_state = "suture"
	amount = 10
	max_amount = 10
	stitch_damage = 15
	heal_begin_sound = 'sound/items/suture/suture_begin1.ogg'
	heal_end_sounds = list(/datum/sound_effect/suture_end = 75, 'sound/items/suture/snip.ogg' = 50)
	self_delay = 8 SECONDS
	other_delay = 5 SECONDS
	grind_results = list(/datum/reagent/medicine/spaceacillin = 2)
	merge_type = /obj/item/stack/medical/suture

#undef CREATURE_HEAL_AMOUNT
