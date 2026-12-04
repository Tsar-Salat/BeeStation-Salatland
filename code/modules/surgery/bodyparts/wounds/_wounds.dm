/datum/wound
	var/obj/item/bodypart/parent
	/// WOUND_CUT, WOUND_PIERCE or WOUND_BRUISE
	var/wound_type = WOUND_CUT
	/// Total of all merged wounds
	var/damage = 0
	/// Number of merged wounds sharing this damage
	var/amount = 1
	/// Name of the current stage
	var/desc = "wound"
	/// Index into stages, 1 is the worst
	var/current_stage = 0
	/// Damage per wound at which the current stage starts
	var/min_damage = 0
	/// Seconds of bleeding left
	var/bleed_timer = 0
	/// Wounds bigger than this ignore bleed_timer and bleed until treated
	var/bleed_threshold = 30
	/// Stages after this one never bleed
	var/max_bleeding_stage = 0
	/// Stopped bleeding until reopened
	var/clotted = FALSE
	var/clamped = FALSE
	/// Stage name to the damage per wound it starts at, worst first
	var/list/stages
	var/list/desc_list = list()
	var/list/damage_list = list()

/datum/wound/New(damage, obj/item/bodypart/limb)
	parent = limb
	for(var/stage in stages)
		desc_list += stage
		damage_list += stages[stage]
	src.damage = damage
	bleed_timer = WOUND_BLEED_SECONDS(damage)
	current_stage = length(stages)
	update_stage()

/datum/wound/Destroy()
	if(parent)
		LAZYREMOVE(parent.wounds, src)
		parent = null
	return ..()

/datum/wound/proc/update_stage()
	while(current_stage > 1 && damage_list[current_stage - 1] <= wound_damage())
		current_stage--
	while(current_stage < length(damage_list) && wound_damage() < damage_list[current_stage])
		current_stage++
	min_damage = damage_list[current_stage]
	desc = desc_list[current_stage]

/datum/wound/proc/wound_damage()
	return damage / amount

/datum/wound/proc/can_merge(datum/wound/other)
	return other.type == type \
		&& other.current_stage == current_stage \
		&& other.parent == parent \
		&& other.clotted == clotted \
		&& other.clamped == clamped

/datum/wound/proc/merge_wound(datum/wound/other)
	damage += other.damage
	amount += other.amount
	bleed_timer += other.bleed_timer
	qdel(other)

/// Returns the healing left over for other wounds
/datum/wound/proc/heal_damage(heal_amount)
	var/healed_damage = min(damage, heal_amount)
	damage = round(damage - healed_damage, DAMAGE_PRECISION)
	update_stage()
	return heal_amount - healed_damage

/// Stops the bleeding for good, healing down to the first stage that doesn't bleed
/datum/wound/proc/close()
	var/closed_damage = damage_list[max_bleeding_stage + 1] * amount
	if(damage > closed_damage)
		heal_damage(damage - closed_damage)

/datum/wound/proc/open_wound(damage)
	src.damage += damage
	bleed_timer += WOUND_BLEED_SECONDS(damage)
	clotted = FALSE
	update_stage()

/// Whether damage of this type widens this wound instead of making a new one
/datum/wound/proc/can_worsen(wound_type, damage)
	if(src.wound_type != wound_type || amount > 1)
		return FALSE
	return src.damage + damage <= 1.5 * damage_list[1]

/// Whether this wound stops bleeding once its bleed timer runs out
/datum/wound/proc/clots()
	if(!IS_ORGANIC_LIMB(parent))
		return FALSE
	return wound_damage() <= bleed_threshold || (parent.dressing_type && wound_damage() < WOUND_INCISION_CUT_DAMAGE)

/datum/wound/proc/bleeding()
	if(clotted || clamped || !(parent.biological_state & BIO_BLOODED))
		return FALSE
	return (bleed_timer > 0 || wound_damage() > bleed_threshold) && current_stage <= max_bleeding_stage

/proc/get_wound_type(wound_type, damage)
	switch(wound_type)
		if(WOUND_CUT)
			switch(damage)
				if(70 to INFINITY)
					return /datum/wound/cut/massive
				if(60 to 70)
					return /datum/wound/cut/gaping_big
				if(50 to 60)
					return /datum/wound/cut/gaping
				if(25 to 50)
					return /datum/wound/cut/flesh
				if(15 to 25)
					return /datum/wound/cut/deep
				else
					return /datum/wound/cut/small
		if(WOUND_PIERCE)
			switch(damage)
				if(60 to INFINITY)
					return /datum/wound/puncture/massive
				if(50 to 60)
					return /datum/wound/puncture/gaping_big
				if(30 to 50)
					return /datum/wound/puncture/gaping
				if(15 to 30)
					return /datum/wound/puncture/flesh
				else
					return /datum/wound/puncture/small
		if(WOUND_BRUISE)
			return /datum/wound/bruise
