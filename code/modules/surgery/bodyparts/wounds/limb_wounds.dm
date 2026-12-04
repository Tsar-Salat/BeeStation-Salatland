/// Adds damage to this limb as a new wound, or by worsening or merging with an existing one
/obj/item/bodypart/proc/create_wound(wound_type, damage)
	damage = round(damage, DAMAGE_PRECISION)
	if(damage <= 0)
		return

	if(dressing_type && (wound_type == WOUND_CUT || wound_type == WOUND_PIERCE))
		soak_dressing(initial(dressing_type.absorption_capacity) * 0.8)

	if(LAZYLEN(wounds) && (wound_type == WOUND_CUT || wound_type == WOUND_BRUISE) && damage >= 5)
		var/wound_count = 0
		for(var/datum/wound/wound as anything in wounds)
			wound_count += wound.amount
		if(prob(min(50 + (wound_count - 1) * 10, 90)))
			var/list/compatible_wounds = list()
			for(var/datum/wound/wound as anything in wounds)
				if(wound.can_worsen(wound_type, damage))
					compatible_wounds += wound
			if(length(compatible_wounds))
				var/datum/wound/worsened = pick(compatible_wounds)
				worsened.open_wound(damage)
				if(owner && prob(25))
					if(IS_ORGANIC_LIMB(src))
						owner.visible_message(
							span_danger("The wound on [owner]'s [plaintext_zone] widens with a nasty ripping noise."),
							span_danger("The wound on your [plaintext_zone] widens with a nasty ripping noise."),
							span_hear("You hear a nasty ripping noise, as if flesh is being torn apart."),
						)
					else
						owner.visible_message(
							span_danger("The damage to [owner]'s [plaintext_zone] worsens."),
							span_danger("The damage to your [plaintext_zone] worsens."),
							span_hear("You hear the screech of abused metal."),
						)
				return worsened

	var/new_wound_type = get_wound_type(wound_type, damage)
	var/datum/wound/new_wound = new new_wound_type(damage, src)
	for(var/datum/wound/other as anything in wounds)
		if(other.can_merge(new_wound))
			other.merge_wound(new_wound)
			return other
	LAZYADD(wounds, new_wound)
	return new_wound

/// Sets brute_dam to the total of the wounds, removing healed ones
/obj/item/bodypart/proc/update_wound_damage()
	var/new_brute = 0
	for(var/datum/wound/wound as anything in wounds)
		if(wound.damage <= 0)
			qdel(wound)
			continue
		new_brute += wound.damage
	set_brute_dam(round(new_brute, DAMAGE_PRECISION))
	if(!LAZYLEN(wounds))
		dressing_type = null
		dressing_soaked = 0
	update_wound_surgery_states()

/// For wound changes made outside of receive_damage and heal_damage
/obj/item/bodypart/proc/update_wounds()
	update_wound_damage()
	if(!owner)
		return
	owner.updatehealth()
	if(update_bodypart_damage_state())
		owner.update_damage_overlays()
	owner.update_bleeding_alert()

/// The biggest uncovered, still bleeding cut big enough for surgery to work through
/obj/item/bodypart/proc/get_incision()
	if(!IS_ORGANIC_LIMB(src) || !LIMB_HAS_SKIN(src) || dressing_type)
		return
	var/datum/wound/incision
	for(var/datum/wound/cut/wound in wounds)
		if(wound.clotted || wound.current_stage > wound.max_bleeding_stage || wound.damage < WOUND_INCISION_CUT_DAMAGE)
			continue
		if(!incision || wound.damage > incision.damage)
			incision = wound
	return incision

/obj/item/bodypart/proc/close_incision()
	var/datum/wound/incision = get_incision()
	if(!incision)
		return
	incision.close()
	update_wounds()

/// Big cuts count as incisions, so surgery can skip the steps they already did
/obj/item/bodypart/proc/update_wound_surgery_states()
	var/new_states = NONE
	var/datum/wound/incision = get_incision()
	if(incision)
		new_states = incision.damage >= WOUND_INCISION_OPEN_DAMAGE ? SURGERY_SKIN_OPEN : SURGERY_SKIN_CUT
		if(LIMB_HAS_VESSELS(src))
			new_states |= SURGERY_VESSELS_UNCLAMPED

	var/removing = wound_surgery_states & ~new_states
	var/kept = wound_surgery_states & ~removing
	if(removing)
		remove_surgical_state(removing)
	var/adding = new_states & ~surgery_state
	if(surgery_state & SURGERY_SKIN_OPEN)
		adding &= ~SURGERY_SKIN_CUT
	if(surgery_state & SURGERY_VESSELS_CLAMPED)
		adding &= ~SURGERY_VESSELS_UNCLAMPED
	if(adding)
		add_surgical_state(adding)
	// set last, changing states hands them all to surgery
	wound_surgery_states = kept | adding

/// Blood lost per second from this limb's wounds and open vessels
/obj/item/bodypart/proc/get_bleed_rate()
	if(!(biological_state & BIO_BLOODED))
		return 0
	. = 0
	for(var/datum/wound/wound as anything in wounds)
		if(wound.bleeding())
			. += WOUND_BLEED_RATE(wound)
	// an incision wound's bleeding is its open vessels
	if((surgery_state & SURGERY_VESSELS_UNCLAMPED) && !get_incision())
		. += BLEED_CUT
	if(dressing_type)
		. *= initial(dressing_type.dressing_bleed_factor)

/obj/item/bodypart/proc/is_bandaged()
	return !isnull(dressing_type)

/// Pass null to take the dressing off
/obj/item/bodypart/proc/set_dressing(obj/item/stack/medical/new_dressing)
	dressing_type = new_dressing
	dressing_soaked = 0
	update_wound_surgery_states()
	if(!owner)
		return
	if(update_bodypart_damage_state())
		owner.update_damage_overlays()
	owner.update_bleeding_alert()

/obj/item/bodypart/proc/soak_dressing(amount)
	dressing_soaked += amount
	if(dressing_soaked < initial(dressing_type.absorption_capacity))
		return
	if(owner)
		owner.visible_message(
			span_warning("The dressing on [owner]'s [plaintext_zone] falls away in rags."),
			span_warning("The dressing on your [plaintext_zone] falls away in rags!"),
			vision_distance = COMBAT_MESSAGE_RANGE,
		)
	set_dressing(null)

/obj/item/bodypart/proc/get_dressing_name()
	var/dressing_name = initial(dressing_type.name)
	var/capacity = initial(dressing_type.absorption_capacity)
	if(dressing_soaked >= capacity * 0.8)
		return "blood-soaked [dressing_name]"
	if(dressing_soaked >= capacity * 0.2)
		return "bloody [dressing_name]"
	return dressing_name

/obj/item/bodypart/proc/help_remove_dressing(mob/living/helper)
	if(!dressing_type || !helper.can_perform_action(owner, NEED_HANDS|FORBID_TELEKINESIS_REACH))
		return
	helper.balloon_alert(helper, "removing dressing...")
	if(!do_after(helper, 3 SECONDS, owner) || !dressing_type)
		return
	var/their_limb = "[owner]'s [plaintext_zone]"
	var/your_limb = their_limb
	if(helper == owner)
		their_limb = "[owner.p_their()] [plaintext_zone]"
		your_limb = "your [plaintext_zone]"
	helper.visible_message(
		span_notice("[helper] removes the [get_dressing_name()] from [their_limb]."),
		span_notice("You remove the [get_dressing_name()] from [your_limb]."),
	)
	set_dressing(null)

/// Lists the wounds as "a deep cut and a pair of bleeding small bruises"
/obj/item/bodypart/proc/get_wounds_desc()
	if(!IS_ORGANIC_LIMB(src))
		return ""
	var/list/wound_counts = list()
	for(var/datum/wound/wound as anything in wounds)
		var/wound_desc = wound.desc
		if(wound.bleeding() && wound.wound_damage() > wound.bleed_threshold)
			wound_desc = "<b>bleeding</b> [wound_desc]"
		else if(wound.bleeding())
			wound_desc = "bleeding [wound_desc]"
		wound_counts[wound_desc] += wound.amount

	var/list/flavor_text = list()
	for(var/wound_desc in wound_counts)
		switch(wound_counts[wound_desc])
			if(1)
				flavor_text += "a [wound_desc]"
			if(2)
				flavor_text += "a pair of [wound_desc]s"
			if(3 to 5)
				flavor_text += "several [wound_desc]s"
			else
				flavor_text += "a ton of [wound_desc]s"
	return english_list(flavor_text, nothing_text = "")

/// Bleeding wounds, biggest first, whose bleed rates fit within amount
/obj/item/bodypart/proc/get_bleeding_wounds(amount = INFINITY)
	var/list/bleeding_wounds = list()
	for(var/datum/wound/wound as anything in wounds)
		if(wound.bleeding())
			bleeding_wounds[wound] = WOUND_BLEED_RATE(wound)
	sortTim(bleeding_wounds, GLOBAL_PROC_REF(cmp_numeric_dsc), associative = TRUE)
	. = list()
	for(var/datum/wound/wound as anything in bleeding_wounds)
		if(bleeding_wounds[wound] <= amount)
			. += wound
			amount -= bleeding_wounds[wound]

/obj/item/bodypart/proc/get_stitchable_wounds(max_damage)
	. = list()
	for(var/datum/wound/wound as anything in wounds)
		if((wound.wound_type == WOUND_CUT || wound.wound_type == WOUND_PIERCE) && wound.damage <= max_damage)
			. += wound

/// A puncture still in a bleeding stage, for surgery to repair
/obj/item/bodypart/proc/get_open_puncture(realigned)
	for(var/datum/wound/puncture/puncture in wounds)
		if(puncture.realigned == realigned && puncture.current_stage <= puncture.max_bleeding_stage)
			return puncture

/obj/item/bodypart/proc/heal_wound(datum/wound/wound)
	wound.heal_damage(wound.damage)
	update_wounds()

/// Returns how much bleed rate was clotted
/obj/item/bodypart/proc/clot_wounds(amount = INFINITY)
	. = 0
	if(!IS_ORGANIC_LIMB(src))
		return
	for(var/datum/wound/wound as anything in get_bleeding_wounds(amount))
		wound.clotted = TRUE
		. += WOUND_BLEED_RATE(wound)
	update_wound_surgery_states()

/// Returns how much bleed rate was clamped
/obj/item/bodypart/proc/clamp_wounds(amount = INFINITY)
	. = 0
	for(var/datum/wound/wound as anything in get_bleeding_wounds(amount))
		wound.clamped = TRUE
		. += WOUND_BLEED_RATE(wound)
