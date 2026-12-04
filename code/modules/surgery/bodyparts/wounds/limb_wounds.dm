/// Adds damage to this limb as a new wound, or by worsening or merging with an existing one
/obj/item/bodypart/proc/create_wound(wound_type, damage)
	damage = round(damage, DAMAGE_PRECISION)
	if(damage <= 0)
		return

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

/// Blood lost per second from this limb's wounds and open vessels
/obj/item/bodypart/proc/get_bleed_rate()
	if(!(biological_state & BIO_BLOODED))
		return 0
	. = 0
	for(var/datum/wound/wound as anything in wounds)
		if(wound.bleeding())
			. += WOUND_BLEED_RATE(wound)
	if(surgery_state & SURGERY_VESSELS_UNCLAMPED)
		. += BLEED_CUT

/obj/item/bodypart/proc/is_bandaged()
	for(var/datum/wound/wound as anything in wounds)
		if(wound.bandaged)
			return TRUE
	return FALSE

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
		else if(wound.bandaged)
			wound_desc = "bandaged [wound_desc]"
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

/obj/item/bodypart/proc/close_wound(datum/wound/wound)
	wound.heal_damage(wound.damage)
	update_wound_damage()
	owner.updatehealth()
	if(update_bodypart_damage_state())
		owner.update_damage_overlays()

/// Returns how much bleed rate was bandaged
/obj/item/bodypart/proc/bandage_wounds(amount = INFINITY)
	. = 0
	if(!IS_ORGANIC_LIMB(src))
		return
	for(var/datum/wound/wound as anything in get_bleeding_wounds(amount))
		wound.bandaged = TRUE
		. += WOUND_BLEED_RATE(wound)

/// Returns how much bleed rate was clamped
/obj/item/bodypart/proc/clamp_wounds(amount = INFINITY)
	. = 0
	for(var/datum/wound/wound as anything in get_bleeding_wounds(amount))
		wound.clamped = TRUE
		. += WOUND_BLEED_RATE(wound)
