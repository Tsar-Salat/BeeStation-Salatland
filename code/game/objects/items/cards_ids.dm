/// Fallback time if none of the config entries are set for USE_LOW_LIVING_HOUR_INTERN
#define INTERN_THRESHOLD_FALLBACK_HOURS 15

/* Cards
 * Contains:
 * DATA CARD
 * ID CARD
 * FINGERPRINT CARD HOLDER
 * FINGERPRINT CARD
 */

/**
 * x1, y1, x2, y2 - Represents the bounding box for the ID card's non-transparent portion of its various icon_states.
 * Used to crop the ID card's transparency away when chaching the icon for better use in tgui chat.
 */
#define ID_ICON_BORDERS 1, 9, 32, 24


/*
 * DATA CARDS - Used for the IC data card reader
 */
/obj/item/card
	name = "card"
	desc = "Does card things."
	icon = 'icons/obj/card.dmi'
	inhand_icon_state = "card-id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	pickup_sound = 'sound/items/handling/id_card/id_card_pickup.ogg'
	drop_sound = 'sound/items/handling/id_card/id_card_drop.ogg'
	item_flags = ISWEAPON

	/// Cached icon that has been built for this card. Intended to be displayed in chat. Cardboards IDs and actual IDs use it.
	var/icon/cached_flat_icon
	///What is our honorific name/title combo to be displayed?
	var/honorific_title

/obj/item/card/suicide_act(mob/living/carbon/user)
	user.visible_message(span_suicide("[user] begins to swipe [user.p_their()] neck with \the [src]! It looks like [user.p_theyre()] trying to commit suicide!"))
	return BRUTELOSS

/obj/item/card/update_overlays()
	. = ..()
	cached_flat_icon = null

/// Called to get what name this card represents
/obj/item/card/proc/get_displayed_name(honorifics = FALSE)
	return null

/obj/item/card/proc/get_cached_flat_icon()
	if(!cached_flat_icon)
		cached_flat_icon = getFlatIcon(src)
		cached_flat_icon.Crop(ID_ICON_BORDERS)
	return cached_flat_icon

/*
 * ID CARDS
 */
/obj/item/card/emag
	desc = "It is an ID card, the magnetic strip is exposed and attached to some circuitry."
	name = "cryptographic sequencer"
	icon_state = "emag"
	inhand_icon_state = "card-id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	item_flags = NO_MAT_REDEMPTION | NOBLUDGEON | ISWEAPON
	var/prox_check = TRUE //If the emag requires you to be in range
	var/charges = 4
	var/max_charges = 4
	var/list/charge_timers = list()
	var/charge_time = 30 SECONDS
	var/updating = FALSE
	var/sound/recharge_sound
	var/soundvary = TRUE

/obj/item/card/emag/Initialize(mapload)
	. = ..()
	update_appearance(updates = UPDATE_OVERLAYS)
	recharge_sound = sound('sound/machines/twobeep.ogg', FALSE, FALSE, 0, 10)

/obj/item/card/emag/attack()
	return

/obj/item/card/emag/afterattack(atom/target, mob/user, proximity)
	. = ..()
	var/atom/A = target
	if(!proximity && prox_check)
		return
	log_combat(user, A, "attempted to emag with [charges] charges", important = FALSE)
	A.use_emag(user, src)

/obj/item/card/emag/get_displayed_name(honorifics = FALSE)
	return name // That's Grey Tider (as "cryptographic sequencer")

/obj/item/card/emag/proc/use_charge()
	charges--
	charge_timers.Add(addtimer(CALLBACK(src, PROC_REF(recharge)), charge_time, TIMER_STOPPABLE))
	INVOKE_ASYNC(src, PROC_REF(do_animation))

/obj/item/card/emag/proc/recharge()
	charges = min(charges+1, max_charges)
	if(soundvary)
		recharge_sound.frequency = get_rand_frequency()
	if(get_dist(src, usr) == 0)
		SEND_SOUND(usr, recharge_sound)
	charge_timers.Remove(charge_timers[1])
	INVOKE_ASYNC(src, PROC_REF(do_animation))

/obj/item/card/emag/proc/do_animation()
	updating = TRUE
	update_appearance(updates = UPDATE_OVERLAYS)
	sleep(3)
	updating = FALSE
	update_appearance(updates = UPDATE_OVERLAYS)

/obj/item/card/emag/examine(mob/user)
	. = ..()
	switch(charges)
		if(2 to INFINITY)
			. += span_notice("It has [charges] charges remaining.")
		if(1)
			. += span_notice("It has [charges] charge remaining.")
		if(-INFINITY to 0)
			. += span_warning("It's out of charges!")

/obj/item/card/emag/update_overlays()
	. = ..()
	if(updating)
		. += "emag_progress"
	else
		switch(charges)
			if(-INFINITY to 0)
				. += "emag_0"
			if(10 to INFINITY)
				. += "emag_9"
			if(1 to 9)
				. += "emag_[charges]"

/obj/item/card/emag/bluespace
	name = "bluespace cryptographic sequencer"
	desc = "It's a blue card with a magnetic strip attached to some circuitry. It appears to have some sort of transmitter attached to it."
	icon_state = "emag_bs"
	prox_check = FALSE

/obj/item/card/emagfake
	desc = "It is an ID card, the magnetic strip is exposed and attached to some circuitry. Closer inspection shows that this card is a poorly made replica, with a \"DonkCo\" logo stamped on the back."
	name = "cryptographic sequencer"
	icon_state = "emag"
	inhand_icon_state = "card-id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'

/obj/item/card/emagfake/afterattack()
	. = ..()
	playsound(src, 'sound/items/bikehorn.ogg', 50, 1)

/obj/item/card/emagfake/get_displayed_name(honorifics = FALSE)
	return name // That's Grey Tider (as "cryptographic sequencer")

/obj/item/card/id
	name = "identification card"
	desc = "A card used to provide ID and determine access across the station."
	icon_state = "id"
	inhand_icon_state = "card-id"
	worn_icon_state = "card-id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	slot_flags = ITEM_SLOT_ID
	interaction_flags_click = FORBID_TELEKINESIS_REACH
	armor_type = /datum/armor/card_id
	resistance_flags = FIRE_PROOF | ACID_PROOF
	trade_flags = TRADE_NOT_SELLABLE
	flags_1 = UNPAINTABLE_1

	/// The name registered on the card (for example: Dr Bryan See)
	var/registered_name = null
	/// Registered owner's age.
	var/registered_age = 30

	/// Linked bank account.
	var/datum/bank_account/registered_account
	/// Linked holopay.
	var/obj/machinery/paystand/my_store

	/// The job name registered on the card (for example: Assistant). Use get_assignment() to include an acting role
	var/assignment
	/// The name of the job for interns. If unset it will default to "[assignment] (Intern)".
	var/intern_alt_name = null
	/// Title of the card's real job. Never a custom or acting title. Null when unassigned
	var/job_title
	var/datum/access_grant/acting_head/acting_head

	/// Icons to be displayed in the orbit ui. Source: FontAwesome v6 Free Edition.
	var/orbit_icon

	/// Access levels held by this card.
	var/list/access = list()
	/// Mapping aid for access
	var/access_txt
	/// Temporary access grants (/datum/access_grant). Use GetAccess() to include them
	var/list/access_grants
	/// Skeleton crew access removed at a console
	var/list/withheld_skeleton_access
	/// SSjob.job_assignment_count when the card got its job
	var/job_assignment_id = 0

	/// Boolean value. If TRUE, the [Intern] tag gets prepended to this ID card when the label is updated.
	var/is_intern = FALSE

	/// The HUD given to our wearer. Use get_hud_state() to include an acting role
	var/hud_state = JOB_HUD_UNKNOWN

	/// controls various things, disable to make it have no bank account, ineditable in id machines, etc
	var/electric = TRUE  // removes account info from examine

	/// The company that issued this ID - the "branch" identity, shown on the ID/manifest/records.
	/// A /datum/employer typepath (resolved to a singleton at init). Confers NO access or authority;
	/// it is identity + flavor only. When set, it supplies the honorific menu below, filtered by
	/// allowed_ranks. Null => independent / no employer (Service, antags, etc).
	var/datum/employer/employer
	/// Which rungs of the employer's rank ladder this job may use, by rank name. Null => all rungs.
	var/list/allowed_ranks

	/// What honorifics, if any, will we set our wearer's name to when worn?
	var/list/honorifics
	/// What positions can our honorific take? To prevent names like "Peter Dr."
	var/honorific_positions = NONE

	/// Will this ID card use the first or last name as the name displayed with the honorific?
	var/honorific_position = HONORIFIC_POSITION_NONE
	/// What is our selected honorific?
	var/chosen_honorific

/datum/armor/card_id
	fire = 100
	acid = 100

/obj/item/card/id/Initialize(mapload)
	. = ..()
	if(mapload && access_txt)
		access = text2access(access_txt)

	apply_employer()

	RegisterSignal(src, COMSIG_ATOM_UPDATED_ICON, PROC_REF(update_in_wallet))

	RegisterSignal(src, COMSIG_ITEM_EQUIPPED, PROC_REF(update_intern_status))
	RegisterSignal(src, COMSIG_ITEM_DROPPED, PROC_REF(remove_intern_status))

/obj/item/card/id/Destroy()
	if (registered_account)
		registered_account.bank_cards -= src
	if (my_store && my_store.my_card == src)
		my_store.my_card = null
	if(LAZYLEN(access_grants))
		var/list/temporary = get_non_skeleton_access() - access
		if(length(temporary))
			log_card("destroyed with temporary access to [get_access_desc(temporary)]")
	QDEL_LAZYLIST(access_grants)
	acting_head = null

	UnregisterSignal(src, list(COMSIG_ITEM_EQUIPPED, COMSIG_ITEM_DROPPED))

	return ..()

/obj/item/card/id/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(isitem(loc))
		equip_to_item_loc(loc)

/obj/item/card/id/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if (slot & ITEM_SLOT_ID)
		if(ishuman(user))
			var/mob/living/carbon/human/as_human = user
			as_human.update_visible_name()

/obj/item/card/id/dropped(mob/user, silent = FALSE)
	if(isitem(loc))
		equip_to_item_loc(loc)
	if(ishuman(user))
		var/mob/living/carbon/human/as_human = user
		as_human.update_visible_name()
	return ..()

/// Getter for the registered name, with optional honorifics
/obj/item/card/id/get_displayed_name(honorifics = FALSE)
	if(honorifics && honorific_position != HONORIFIC_POSITION_NONE && honorific_title)
		return honorific_title
	return registered_name

/// Resolves this card's employer singleton and, unless the card already defines its own honorific
/// menu, derives honorifics/honorific_positions from the employer's rank ladder (restricted to
/// allowed_ranks). The employer is a displayed identity only - it grants no access or authority.
/obj/item/card/id/proc/apply_employer()
	var/datum/employer/company = get_employer(employer)
	if(!company)
		return
	employer = company // cache the resolved singleton in place of the typepath
	if(!length(honorifics))
		honorifics = company.get_honorifics(allowed_ranks)
	if(honorific_positions == NONE)
		honorific_positions = company.get_honorific_positions(allowed_ranks)
/obj/item/card/id/proc/get_assignment()
	return acting_head ? "Acting [acting_head.job.title]" : assignment

/obj/item/card/id/proc/get_hud_state()
	if(!acting_head)
		return hud_state
	return get_hud_by_jobname("Acting [acting_head.job.title]", returns_unknown = FALSE) || get_hud_by_jobname(acting_head.job.title)

/obj/item/card/id/proc/set_hud_icon_on_spawn(jobname)
	if(jobname)
		var/temp = get_hud_by_jobname(jobname)
		if(temp != JOB_HUD_UNKNOWN)
			hud_state = temp
	// This is needed for some irregular jobs

/// Returns the sechud icon state.
/obj/item/card/id/proc/get_sechud_icon_state()
	return get_hud_state() || JOB_HUD_UNKNOWN

/obj/item/card/id/proc/equip_to_item_loc(atom/new_loc)
	RegisterSignal(new_loc, COMSIG_ITEM_EQUIPPED, PROC_REF(on_loc_equipped), override = TRUE)
	RegisterSignal(new_loc, COMSIG_ITEM_DROPPED, PROC_REF(on_loc_dropped), override = TRUE)
	if (ismob(new_loc.loc))
		var/mob/wearer = new_loc.loc
		// Equip chain shenanigans
		on_loc_equipped(new_loc, wearer, wearer.get_slot_by_item(new_loc))

/obj/item/card/id/proc/on_loc_equipped(datum/source, mob/equipper, slot)
	if(istype(loc, /obj/item/storage/wallet) || istype(loc, /obj/item/modular_computer))
		update_intern_status(source, equipper, slot)

/obj/item/card/id/proc/on_loc_dropped(datum/source, mob/dropper)
	if(istype(loc, /obj/item/storage/wallet) || istype(loc, /obj/item/modular_computer))
		remove_intern_status(source, dropper)

/obj/item/card/id/proc/update_intern_status(datum/source, mob/user, slot)
	SIGNAL_HANDLER

	if(!user?.client)
		return
	if(!CONFIG_GET(flag/use_exp_tracking))
		return
	if(!CONFIG_GET(flag/use_low_living_hour_intern))
		return
	if(!SSdbcore.Connect())
		return

	var/intern_threshold = (CONFIG_GET(number/use_low_living_hour_intern_hours) * 60) || (CONFIG_GET(number/use_exp_restrictions_heads_hours) * 60) || INTERN_THRESHOLD_FALLBACK_HOURS * 60
	var/playtime = user.client.get_exp_living(pure_numeric = TRUE)

	if((intern_threshold >= playtime) && (user.mind?.assigned_role.job_flags & JOB_CAN_BE_INTERN))
		is_intern = TRUE
		update_label()
		return

	if(!is_intern)
		return

	is_intern = FALSE
	update_label()

/obj/item/card/id/proc/remove_intern_status(datum/source, mob/user)
	SIGNAL_HANDLER

	if(!is_intern)
		return

	is_intern = FALSE
	update_label()

/obj/item/card/id/proc/add_access(list/access_to_add, source, mob/user)
	if(isnull(access_to_add))
		return FALSE
	if(!islist(access_to_add))
		access_to_add = list(access_to_add)
	var/list/added = access_to_add - access
	access |= access_to_add
	if(source && length(added))
		log_access_change(added, source, user, granting = TRUE)
	return TRUE

/obj/item/card/id/proc/remove_access(list/access_to_remove, source, mob/user)
	if(isnull(access_to_remove))
		return FALSE
	var/list/removed = get_non_skeleton_access() & access_to_remove
	access -= access_to_remove
	for(var/datum/access_grant/grant as anything in access_grants)
		grant.access -= access_to_remove
		if(length(grant.access))
			continue
		if(grant == acting_head)
			acting_head.revoke(user = user)
		else
			qdel(grant)
	if(source && length(removed))
		log_access_change(removed, source, user, granting = FALSE)
	return TRUE

/// Head-only access goes on as a temporary grant
/// Remaining are added permanently, including crew access the card only held temporarily! (dont fuck that part up)
/obj/item/card/id/proc/add_console_access(list/access_to_add, source, mob/user)
	var/list/head_only = get_head_only(access_to_add)
	LAZYREMOVE(withheld_skeleton_access, access_to_add)
	_restore_acting_head_access(head_only, source, user)
	add_access(access_to_add - head_only, source, user)
	// leave alone head access the card has already
	var/list/temporary = head_only - GetAccess()
	if(length(temporary))
		grant_temporary_access(temporary, source, user)

/// Also withholds any skeleton crew access in the list
/obj/item/card/id/proc/remove_console_access(list/access_to_remove, source, mob/user)
	// Logged here since withheld skeleton access is gone from GetAccess() before remove_access() runs
	var/list/removed = GetAccess() & access_to_remove
	var/list/skeleton_removed = get_skeleton_access() & access_to_remove
	if(length(skeleton_removed))
		LAZYOR(withheld_skeleton_access, skeleton_removed)
	remove_access(access_to_remove, user = user)
	log_access_change(removed, source, user, granting = FALSE)

/// Gives the acting head back access its job grants that a console removed
/obj/item/card/id/proc/_restore_acting_head_access(list/access_list, source, mob/user)
	PRIVATE_PROC(TRUE)
	if(!acting_head)
		return
	var/list/restored = access_list & (acting_head.job.get_access() - acting_head.access)
	if(length(restored))
		log_access_change(restored, "[source] (restored to acting [acting_head.job.title] appointment)", user, granting = TRUE)
		acting_head.access |= restored

/// Accesses that consoles can only grant temporarily
/obj/item/card/id/proc/get_head_only(list/access_list)
	. = access_list & SSdepartment.get_head_only_access()
	var/datum/job/own_job = SSjob.get_job(job_title)
	if(own_job)
		. -= own_job.get_access()

/// Whether assigning this head job only makes the card acting. Goes by the bank account's starting job, otherwise the manifest
/obj/item/card/id/proc/needs_acting_head_for(datum/job/target_job)
	SHOULD_BE_PURE(TRUE)
	if(!(target_job.job_flags & JOB_HEAD_OF_STAFF) || target_job.title == job_title)
		return FALSE
	if(registered_account)
		return registered_account.account_job?.type != target_job.type
	var/datum/record/crew/record = find_record(registered_name, GLOB.manifest.general)
	return !record || record.initial_rank != target_job.title

/// Check needs_acting_head_for() first
/obj/item/card/id/proc/assign_job(datum/job/new_job, mob/user)
	var/same_job = job_title == new_job.title
	unassign_job("reassigned", user)
	access |= new_job.get_access()
	// Reprinting the same job isn't a new hire, so it stays covered by any handover
	if(same_job)
		job_title = new_job.title
	else
		set_job_title(new_job)
	assignment = new_job.title
	update_label()

/obj/item/card/id/proc/set_job_title(datum/job/new_job)
	job_title = new_job.title
	job_assignment_id = ++SSjob.job_assignment_count

/// Strips job access and temporary access. Callers set the new assignment
/obj/item/card/id/proc/unassign_job(reason = "unassigned", mob/user)
	clear_temporary_access(reason, user)
	access -= get_all_accesses()
	withheld_skeleton_access = null
	job_title = null

/// Replaces any current acting role. null if existing acting head on that job
/obj/item/card/id/proc/grant_acting_head(datum/job/head_job, source, mob/user, announce = TRUE)
	RETURN_TYPE(/datum/access_grant/acting_head)
	// Replacing it would restart skeleton crew handovers for this job
	if(acting_head?.job.type == head_job.type && !acting_head.revoking)
		return acting_head
	if(acting_head?.job.type != head_job.type && SSjob.has_acting_head(head_job.title))
		return null
	acting_head?.revoke("replaced", user)
	var/list/held_before = GetAccess()
	new /datum/access_grant/acting_head(src, head_job, source)
	var/list/gained = acting_head.access - held_before
	var/adding = length(gained) ? ", adding [get_access_desc(gained)]" : ""
	if(user)
		log_card("made [src] acting [head_job.title] using [source][adding]", user)
	else
		log_card("made acting [head_job.title] via [source][adding]")
	if(announce)
		card_talk("Appointed Acting [head_job.title].")
	return acting_head

/obj/item/card/id/proc/end_acting_head(cause, mob/user)
	if(!acting_head)
		return
	if(cause)
		acting_head.cause = cause
	acting_head.revoke(user = user)

/obj/item/card/id/proc/clear_temporary_access(reason = "revoked", mob/user)
	for(var/datum/access_grant/grant as anything in access_grants)
		grant.revoke(reason, user)

/obj/item/card/id/proc/sync_manifest()
	// The manifest goes by name, so another acting card with this name keeps its entry
	var/obj/item/card/id/source = acting_head ? src : (SSjob.get_acting_head_for(registered_name)?.card || src)
	GLOB.manifest.modify(registered_name, source.get_assignment(), source.get_hud_state(), source.job_title)

/// Renaming ends an acting appointment, since it belongs to the person named
/obj/item/card/id/proc/set_registered_name(new_name, mob/user)
	if(new_name == registered_name)
		return
	end_acting_head("registered name changed", user)
	registered_name = new_name
	update_label()

/obj/item/card/id/proc/set_registered_account(datum/bank_account/account)
	var/datum/bank_account/old_account = registered_account
	old_account?.bank_cards -= src
	registered_account = account
	account?.bank_cards += src
	acting_head?.on_account_changed(old_account)

/obj/item/card/id/proc/assignment_changed(old_assignment)
	update_label()
	refresh_holder(old_assignment)
	sync_manifest()

/obj/item/card/id/proc/refresh_holder(old_assignment)
	var/list/computers = list()
	var/mob/living/carbon/holder = get(src, /mob/living/carbon)
	if(holder)
		astype(holder, /mob/living/carbon/human)?.sec_hud_set_ID()
		for(var/obj/item/modular_computer/computer in holder.get_all_gear())
			computers += computer
	var/obj/item/modular_computer/container = get(src, /obj/item/modular_computer)
	if(container)
		computers |= container
	for(var/obj/item/modular_computer/computer as anything in computers)
		var/obj/item/computer_hardware/card_slot/card_slot = computer.all_components[MC_CARD]
		if(card_slot?.stored_card == src)
			card_slot.current_job = get_assignment()
		if(computer.saved_identification == registered_name && computer.saved_job == old_assignment)
			computer.saved_job = get_assignment()
			computer.update_id_display()

/obj/item/card/id/proc/log_access_change(list/changed_access, source, mob/user, granting)
	if(!length(changed_access))
		return
	var/access_desc = get_access_desc(changed_access)
	if(user)
		if(granting)
			log_card("added [access_desc] to [src] using [source]", user)
		else
			log_card("removed [access_desc] from [src] using [source]", user)
	else
		if(granting)
			log_card("gained [access_desc] via [source]")
		else
			log_card("lost [access_desc] via [source]")

/// With a user, text should name the card, like other log_id calls. Without one, the line starts with the card
/obj/item/card/id/proc/log_card(text, mob/user)
	if(user)
		log_id("[key_name(user)] [text] at [AREACOORD(user)].")
		return
	var/turf/card_turf = get_turf(src)
	log_id("[src] at [AREACOORD(card_turf)]: [text].")

/**
 * Returns the grant, so the caller can revoke() it early (e.g. on a condition change)
 * Arguments:
 * * duration - lifespan in deciseconds. 0 or null means indefinite
 */
/obj/item/card/id/proc/grant_temporary_access(list/access_to_grant, source, mob/user, duration)
	RETURN_TYPE(/datum/access_grant)
	var/list/new_access = access_to_grant - GetAccess()
	var/datum/access_grant/grant = new(src, access_to_grant, source, duration)
	var/access_desc = get_access_desc(grant.access)
	if(duration)
		log_access_change(new_access, "[source] (temporary, expires in [DisplayTimeText(duration)])", user, granting = TRUE)
		card_talk("Temporary [access_desc] access authorized, expiring in [DisplayTimeText(duration)].")
	else
		log_access_change(new_access, "[source] (temporary)", user, granting = TRUE)
		card_talk("Temporary [access_desc] access authorized.")
	return grant

/obj/item/card/id/proc/card_talk(message, warning = FALSE, check_pref = FALSE, boxed = FALSE)
	var/list/listeners
	var/atom/sound_source
	var/mob/holder = recursive_loc_check(src, /mob)
	if(holder)
		listeners = list(holder)
		sound_source = holder
	else if(isturf(loc))
		listeners = hearers(1, loc)
		sound_source = loc
	else
		listeners = list()
		for(var/mob/inside in loc)
			listeners += inside
		sound_source = drop_location()
	var/sound_file = warning ? 'sound/machines/twobeep.ogg' : 'sound/machines/twobeep_high.ogg'
	for(var/mob/listener in listeners)
		if(!listener.client || !listener.can_hear())
			continue
		if(check_pref && !listener.client.prefs.read_player_preference(/datum/preference/toggle/chat_bankcard))
			continue
		listener.playsound_local(get_turf(sound_source), sound_file, 50, TRUE)
		var/text = "[icon2html(get_cached_flat_icon(), listener)] [warning ? span_warning(message) : span_notice(message)]"
		to_chat(listener, boxed ? examine_block(text) : text)

/// Waits until roundstart so the roundstart text doesn't bury it
/obj/item/card/id/proc/queue_spawn_briefing()
	SSticker.OnRoundstart(CALLBACK(src, PROC_REF(start_spawn_briefing)))

/obj/item/card/id/proc/start_spawn_briefing()
	if(!QDELETED(src))
		addtimer(CALLBACK(src, PROC_REF(spawn_briefing)), 3 SECONDS)

/obj/item/card/id/proc/spawn_briefing()
	var/list/lines = list()
	if(acting_head && !acting_head.revoking)
		lines += "Appointed Acting [acting_head.job.title]."
	var/list/skeleton_lines = list()
	var/list/listed = list()
	for(var/datum/skeleton_access/rule as anything in get_skeleton_rules())
		if(!rule.notifies(job_title) || rule.revoking)
			continue
		var/list/gained = get_skeleton_gain(rule.access) - listed
		if(!length(gained))
			continue
		listed |= gained
		var/areas = span_tooltip(get_access_desc(gained), "[length(gained)] extra area\s")
		skeleton_lines += "&bull; [rule.covering_text(TRUE)]: [areas] ([rule.timing_text()])"
	if(length(skeleton_lines))
		lines += "<b>Skeleton crew protocol in effect</b>"
		lines += skeleton_lines
	if(length(lines))
		card_talk(jointext(lines, "\n"), boxed = TRUE)

/obj/item/card/id/attack_self(mob/user)
	if(Adjacent(user))
		var/id_href = "<a href='byond://?src=[REF(user)];see_id=1;id_ref=[REF(src)];id_name=[url_encode(registered_name)];examine_time=[world.time]'>[src.name]</a>"
		user.visible_message(
			span_notice("[user] shows you [id_href]"),
			span_notice("You show \the [id_href]."),
		)
	add_fingerprint(user)

/obj/item/card/id/Topic(href, href_list)
	. = ..()
	if(!usr.can_perform_action(src))
		return

	if(href_list["look_at_id"])
		if(!usr.can_examine_in_detail(src))
			return
		usr.examinate(src)
		return TRUE

/obj/item/card/id/vv_edit_var(var_name, var_value)
	if(var_name == NAMEOF(src, registered_name) && var_value != registered_name)
		end_acting_head("registered name changed", usr)
	. = ..()
	if(.)
		switch(var_name)
			if(NAMEOF(src, assignment),NAMEOF(src, registered_name))
				update_label()

/obj/item/card/id/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION("", "---------")
	VV_DROPDOWN_OPTION(VV_ID_PAYDAY, "Trigger Payday")
	VV_DROPDOWN_OPTION(VV_ID_GIVE_MINING_POINT, "Give Mining Points")

/obj/item/card/id/vv_do_topic(list/href_list)
	. = ..()
	if(href_list[VV_ID_PAYDAY])
		if(!registered_account)
			to_chat(usr, "There's no account registered!")
			return
		registered_account.payday(1)

	if(href_list[VV_ID_GIVE_MINING_POINT])
		if(!registered_account)
			to_chat(usr, "There's no account registered!")
			return
		var/target_value = input(usr, "How many mining points would you like to add? (use nagative to take)", "Give mining points") as num
		if(!registered_account.adjust_currency(ACCOUNT_CURRENCY_MINING, target_value))
			to_chat(usr, "Failed: Your input was [target_value], but [registered_account.account_holder]'s account has only [registered_account.report_currency(ACCOUNT_CURRENCY_MINING)].")
		else
			to_chat(usr, "Success: [target_value] points have been added. [registered_account.account_holder]'s account now holds [registered_account.report_currency(ACCOUNT_CURRENCY_MINING)].")

/obj/item/card/id/attackby(obj/item/W, mob/user, list/modifiers)
	if(iscash(W))
		insert_money(W, user)
		return
	else if(istype(W, /obj/item/storage/bag/money))
		var/obj/item/storage/bag/money/money_bag = W
		var/list/money_contained = money_bag.contents

		var/money_added = mass_insert_money(money_contained, user)

		if (money_added)
			to_chat(user, span_notice("You stuff the contents into the card! They disappear in a puff of bluespace smoke, adding [money_added] worth of credits to the linked account."))
		return
	else
		return ..()

/obj/item/card/id/get_id_examine_strings(mob/user)
	. = ..()
	. += list("[icon2html(get_cached_flat_icon(), user, extra_classes = "hugeicon idicon")]")

/obj/item/card/id/get_examine_icon(mob/user)
	return icon2html(get_cached_flat_icon(), user)

/obj/item/card/id/proc/insert_money(obj/item/I, mob/user)
	if(!registered_account)
		to_chat(user, span_warning("[src] doesn't have a linked account to deposit [I] into!"))
		return
	var/cash_money = I.get_item_credit_value()
	if(!cash_money)
		to_chat(user, span_warning("[I] doesn't seem to be worth anything!"))
		return

	registered_account.adjust_money(cash_money)
	SSblackbox.record_feedback("amount", "credits_inserted", cash_money)
	log_econ("[cash_money] credits were inserted into [src] owned by [src.registered_name]")
	if(istype(I, /obj/item/stack/spacecash) || istype(I, /obj/item/coin))
		to_chat(user, span_notice("You stuff [I] into [src]. It disappears in a small puff of bluespace smoke, adding [cash_money] credits to the linked account."))
	else
		to_chat(user, span_notice("You insert [I] into [src], adding [cash_money] credits to the linked account."))

	to_chat(user, span_notice("The linked account now reports a balance of [registered_account.account_balance] cr."))
	qdel(I)

/obj/item/card/id/proc/mass_insert_money(list/money, mob/user)
	if(!registered_account)
		to_chat(user, span_warning("[src] doesn't have a linked account to deposit into!"))
		return FALSE

	if (!money || !money.len)
		return FALSE

	var/total = 0

	for (var/obj/item/physical_money in money)
		total += physical_money.get_item_credit_value()
		CHECK_TICK

	registered_account.adjust_money(total)
	SSblackbox.record_feedback("amount", "credits_inserted", total)
	log_econ("[total] credits were inserted into [src] owned by [src.registered_name]")
	QDEL_LIST(money)

	return total

/obj/item/card/id/proc/alt_click_can_use_id(mob/living/user)
	if(!isliving(user) || QDELETED(user) || QDELETED(src))
		return

	return user.can_perform_action(src, interaction_flags_click | FORBID_TELEKINESIS_REACH)

// Returns true if new account was set.
/obj/item/card/id/proc/set_new_account(mob/living/user)
	. = FALSE

	var/new_bank_id = input(user, "Enter your account ID number.", "Account Reclamation", 111111) as num

	if(!alt_click_can_use_id(user))
		return
	if(!new_bank_id || new_bank_id < 111111 || new_bank_id > 999999)
		to_chat(user, span_warning("The account ID number needs to be between 111111 and 999999."))
		return
	if (registered_account && registered_account.account_id == new_bank_id)
		to_chat(user, span_warning("The account ID was already assigned to this card."))
		return

	var/datum/bank_account/B = SSeconomy.bank_accounts_by_id["[new_bank_id]"]
	if(B)
		set_registered_account(B)
		to_chat(user, span_notice("The provided account has been linked to this ID card."))

		return TRUE

	to_chat(user, span_warning("The account ID number provided is invalid."))
	return

/obj/item/card/id/click_alt(mob/living/user)
	if(!alt_click_can_use_id(user))
		return NONE

	if(!registered_account)
		set_new_account(user)
		return CLICK_ACTION_SUCCESS

	if (world.time < registered_account.withdrawDelay)
		registered_account.bank_card_talk(span_warning("ERROR: UNABLE TO LOGIN DUE TO SCHEDULED MAINTENANCE. MAINTENANCE IS SCHEDULED TO COMPLETE IN [(registered_account.withdrawDelay - world.time)/10] SECONDS."), TRUE)
		return CLICK_ACTION_BLOCKING

	var/amount_to_remove = round(tgui_input_number(user, "How much do you want to withdraw? Current: [registered_account.account_balance] cr", "Withdraw Funds", 0, registered_account.account_balance, 0))

	if(isnull(amount_to_remove) || amount_to_remove <= 0)
		return CLICK_ACTION_BLOCKING
	if(!alt_click_can_use_id(user))
		return CLICK_ACTION_BLOCKING
	if(registered_account.adjust_money(-amount_to_remove))
		var/obj/item/holochip/holochip = new (user.drop_location(), amount_to_remove)
		user.put_in_hands(holochip)
		to_chat(user, span_notice("You withdraw [amount_to_remove] credits into a holochip."))
		SSblackbox.record_feedback("amount", "credits_removed", amount_to_remove)
		log_econ("[amount_to_remove] credits were removed from [src] owned by [src.registered_name]")
		return CLICK_ACTION_SUCCESS
	else
		var/difference = amount_to_remove - registered_account.account_balance
		registered_account.bank_card_talk(span_warning("ERROR: The linked account requires [difference] more credit\s to perform that withdrawal."), TRUE)
		return CLICK_ACTION_BLOCKING

/obj/item/card/id/proc/get_temporary_access_examine()
	. = list()
	if(acting_head)
		var/list/role_access = acting_head.access - access
		var/timing = capitalize(acting_head.timing_text())
		var/role_tip
		if(length(role_access))
			role_tip = "Adds [get_access_desc(role_access)] access. [timing]."
		else
			role_tip = "[timing]."
		var/role_text = span_tooltip(role_tip, "Acting [acting_head.job.title]")
		. += span_notice("<b>Appointment:</b> [acting_head.revoking ? span_warning(role_text) : role_text]")
	var/list/listed_elsewhere = get_authority_access()
	var/list/entries = list()
	var/list/entry_ending = list()
	for(var/datum/access_grant/grant as anything in access_grants)
		if(grant != acting_head)
			_add_access_entries(entries, entry_ending, grant.access - listed_elsewhere, grant.get_examine_reason(), grant.timing_text(), grant.revoking)
	var/list/skeleton_access = get_skeleton_access()
	for(var/datum/skeleton_access/rule as anything in get_skeleton_rules())
		_add_access_entries(entries, entry_ending, (rule.access & skeleton_access) - listed_elsewhere, rule.covering_text(), rule.timing_text(), rule.revoking, rule.get_color_class())
	if(length(entries))
		var/list/entry_texts = list()
		for(var/key in entries)
			entry_texts += entries[key]
		. += span_notice("<b>Temporary access:</b> [jointext(entry_texts, ", ")]")

/obj/item/card/id/proc/_add_access_entries(list/entries, list/entry_ending, list/access_ids, reason, timing, ending, color_class)
	PRIVATE_PROC(TRUE)
	for(var/access_id in access_ids)
		var/key = "[access_id]"
		if(entries[key] && !entry_ending[key])
			continue
		var/entry = span_tooltip("[reason]. [capitalize(timing)].", get_access_desc(access_id))
		if(ending)
			entry = span_warning(entry)
		else if(color_class)
			entry = "<span class='[color_class]'>[entry]</span>"
		entries[key] = entry
		entry_ending[key] = ending

/obj/item/card/id/examine(mob/user)
	. = ..()
	if(!user.can_read(src))
		return
	var/datum/employer/company = get_employer(employer)
	if(company)
		. += "This card identifies its bearer as personnel of [span_info(company.name)]."
	. += get_temporary_access_examine()
	if(!electric)  // forces off bank info for paper slip
		return .
	if(registered_account)
		if(registered_account.report_currency(ACCOUNT_CURRENCY_MINING))
			. += "There's [registered_account.report_currency(ACCOUNT_CURRENCY_MINING)] mining equipment redemption point\s loaded onto the account of this card."
		. += "The account linked to the ID belongs to '[registered_account.account_holder]' and reports a balance of [registered_account.account_balance] cr."
		if(!istype(src, /obj/item/card/id/departmental_budget))
			var/list/payment_result = list()
			for(var/D in registered_account.payment_per_department)
				if(registered_account.payment_per_department[D] > 0)
					payment_result += "[D]: [registered_account.payment_per_department[D]] cr"
			if(length(payment_result))
				. += "The payment of this account is -"
				for(var/each in payment_result)
					. += "\t[each]"
			if(!HAS_TRAIT(SSstation, STATION_TRAIT_UNITED_BUDGET))
				for(var/datum/bank_account/department/D in SSeconomy.budget_accounts)
					if(D.department_bitflag & registered_account.active_departments)
						if(D.show_budget_information)
							. += "The [D.account_holder] reports a balance of [D.account_balance] cr."
			else
				var/datum/bank_account/B = SSeconomy.get_budget_account(ACCOUNT_CAR_ID)
				if(B)
					. += "The [B.account_holder] reports a balance of [B.account_balance] cr."


		. += span_info("Alt-Click the ID to pull money from the linked account in the form of holochips.")
		. += span_info("You can insert credits into the linked account by pressing holochips, cash, or coins against the ID.")
		if(registered_account.account_holder == user.real_name)
			. += span_boldnotice("If you lose this ID card, you can reclaim your account by Alt-Clicking a blank ID card while holding it and entering your account ID number.")
	else
		. += span_info("There is no registered account linked to this card. Alt-Click to add one.")

/obj/item/card/id/GetAccess()
	RETURN_TYPE(/list)
	if(!LAZYLEN(access_grants) && (!job_title || !length(SSjob.enabled_skeleton_rules)))
		return access
	return get_non_skeleton_access() | get_skeleton_access()

/obj/item/card/id/proc/get_skeleton_access()
	RETURN_TYPE(/list)
	. = list()
	if(!job_title)
		return
	for(var/datum/skeleton_access/rule as anything in SSjob.enabled_skeleton_rules)
		if(rule.gives_to(src))
			. |= rule.access
	if(withheld_skeleton_access)
		. -= withheld_skeleton_access

/// Skeleton crew rules giving this card access, in rule order
/obj/item/card/id/proc/get_skeleton_rules()
	RETURN_TYPE(/list)
	. = list()
	for(var/datum/skeleton_access/rule as anything in SSjob.skeleton_rules)
		if(rule.enabled && rule.gives_to(src))
			. += rule

/// Permanent access plus temporary grants, without the except grant
/obj/item/card/id/proc/get_non_skeleton_access(datum/access_grant/except)
	RETURN_TYPE(/list)
	. = access.Copy()
	for(var/datum/access_grant/grant as anything in access_grants)
		if(grant != except)
			. |= grant.access

/obj/item/card/id/proc/get_skeleton_gain(list/rule_access)
	RETURN_TYPE(/list)
	return rule_access - get_non_skeleton_access() - withheld_skeleton_access

/// Access that counts for editing IDs. Skeleton crew and console grants only open doors
/obj/item/card/id/proc/get_authority_access()
	RETURN_TYPE(/list)
	if(!acting_head)
		return access
	return access | acting_head.access

/// Departments this card can edit at an ID console, as a region bitflag
/obj/item/card/id/proc/get_accessible_regions(console_departments)
	. = NONE
	var/list/authority = get_authority_access()
	for(var/datum/department_group/department as anything in SSdepartment.department_datums)
		if(department.manager_access && (department.manager_access in authority))
			. |= department.department_bitflags
	if(console_departments)
		. &= console_departments

/obj/item/card/id/GetID()
	return src

/obj/item/card/id/RemoveID()
	return src

/// Called on COMSIG_ATOM_UPDATED_ICON. Updates the visuals of the wallet this card is in.
/obj/item/card/id/proc/update_in_wallet()
	SIGNAL_HANDLER

	if(istype(loc, /obj/item/storage/wallet))
		var/obj/item/storage/wallet/powergaming = loc
		if(powergaming.front_id == src)
			powergaming.update_label()
			powergaming.update_appearance()

/// Updates the name based on the card's vars and state.
/obj/item/card/id/proc/update_label()
	var/name_string
	if(registered_name)
		if(honorific_position & ~HONORIFIC_POSITION_NONE)
			name_string = "[update_honorific()]'s ID Card"
		else
			name_string = "[registered_name]'s ID Card"
	else
		name_string = initial(name)

	var/assignment_string = get_assignment()

	if(is_intern)
		if(!assignment_string)
			assignment_string = "Intern"
		else if(intern_alt_name && !acting_head)
			assignment_string = intern_alt_name
		else
			assignment_string = "Intern [assignment_string]"

	name = assignment_string ? "[name_string] ([assignment_string])" : name_string
	update_in_wallet()

	if(ishuman(loc))
		var/mob/living/carbon/human/human = loc
		human.update_visible_name()

/// Re-generates the honorific title. Returns the compiled honorific_title value
/obj/item/card/id/proc/update_honorific()
	switch(honorific_position)
		if(HONORIFIC_POSITION_FIRST)
			honorific_title = "[chosen_honorific] [first_name(registered_name)]"
		if(HONORIFIC_POSITION_LAST)
			honorific_title = "[chosen_honorific] [last_name(registered_name)]"
		if(HONORIFIC_POSITION_FIRST_FULL)
			honorific_title = "[chosen_honorific] [registered_name]"
		if(HONORIFIC_POSITION_LAST_FULL)
			honorific_title = "[registered_name][chosen_honorific]"
	return honorific_title

/obj/item/card/id/item_ctrl_click(mob/user)
	if(!in_contents_of(user) || user.incapacitated) //Check if the ID is in the ID slot, so it can be changed from there too.
		return NONE

	if(!length(honorifics))
		balloon_alert(user, "card has no honorific to use!")
		return CLICK_ACTION_BLOCKING

	var/list/choices = list()
	var/list/readable_names = HONORIFIC_POSITION_BITFIELDS()
	for(var/i in readable_names) //Filter out the options you don't have on your ID.
		if(honorific_positions & readable_names[i]) //If the positions list has the same bit value as the readable list.
			choices += i

	var/chosen_position = tgui_input_list(user, "What position do you want your honorific in?", "Flair!", choices)
	if(!chosen_position || user.incapacitated || !in_contents_of(user))
		return CLICK_ACTION_BLOCKING
	var/honorific_position_to_use = readable_names[chosen_position]

	honorific_position = initial(honorific_position) //In case you want to force an honorific on an ID, set a default that won't always be NONE.
	honorific_title = null //We reset this regardless so that we don't stack titles on accident.

	if(honorific_position_to_use & HONORIFIC_POSITION_NONE)
		balloon_alert(user, "honorific disabled")
	else
		var/new_honorific = tgui_input_list(user, "What honorific do you want to use?", "Flair!!!", honorifics)
		if(!new_honorific || user.incapacitated || !in_contents_of(user))
			return CLICK_ACTION_BLOCKING
		chosen_honorific = new_honorific
		switch(honorific_position_to_use)
			if(HONORIFIC_POSITION_FIRST)
				honorific_position = HONORIFIC_POSITION_FIRST
				balloon_alert(user, "honorific set: display first name")
			if(HONORIFIC_POSITION_LAST)
				honorific_position = HONORIFIC_POSITION_LAST
				balloon_alert(user, "honorific set: display last name")
			if(HONORIFIC_POSITION_FIRST_FULL)
				honorific_position = HONORIFIC_POSITION_FIRST_FULL
				balloon_alert(user, "honorific set: start of full name")
			if(HONORIFIC_POSITION_LAST_FULL)
				honorific_position = HONORIFIC_POSITION_LAST_FULL
				balloon_alert(user, "honorific set: end of full name")

	update_label()
	return CLICK_ACTION_SUCCESS

/obj/item/card/id/silver
	name = "silver identification card"
	desc = "A silver ID card, issued to positions which require honour and dedication."
	icon_state = "silver"
	inhand_icon_state = "silver_id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	hud_state = JOB_HUD_RAWCENTCOM

/obj/item/card/id/silver/reaper
	name = "Thirteen's ID Card (Reaper)"
	access = list(ACCESS_MAINT_TUNNELS)
	assignment = "Reaper"
	registered_name = "Thirteen"
	hud_state = JOB_HUD_SYNDICATE

/obj/item/card/id/gold
	name = "gold identification card"
	desc = "A golden ID card. issued to positions which wield power and might."
	icon_state = "gold"
	inhand_icon_state = "gold_id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	hud_state = JOB_HUD_RAWCOMMAND

/obj/item/card/id/silver/spacepol
	name = "space police access card"
	access = list(ACCESS_HUNTERS)
	hud_state = JOB_HUD_NOTCENTCOM

/obj/item/card/id/silver/bounty
	name = "bounty hunter access card"
	access = list(ACCESS_HUNTERS)
	hud_state = JOB_HUD_UNKNOWN

/obj/item/card/id/space_russian
	name = "space russian card"
	access = list(ACCESS_HUNTERS)
	hud_state = JOB_HUD_UNKNOWN

/obj/item/card/id/pirate
	name = "pirate ship card"
	access = list(ACCESS_PIRATES)
	hud_state = JOB_HUD_SYNDICATE

/obj/item/card/id/syndicate
	name = "agent card"
	access = list(ACCESS_MAINT_TUNNELS, ACCESS_SYNDICATE)
	icon_state = "syndicate"
	hud_state = JOB_HUD_SYNDICATE
	trade_flags = TRADE_NOT_SELLABLE | TRADE_CONTRABAND
	actions_types = list(/datum/action/item_action/chameleon/change/id)

	/// Can we forge the card right now? Modified by our chameleon action
	var/forge_disabled = FALSE
	/// Can anyone forge the ID or just syndicate?
	var/anyone = FALSE

/obj/item/card/id/syndicate/afterattack(obj/item/attacking_item, mob/user, proximity)
	if(!proximity)
		return
	if(!isidcard(attacking_item))
		return ..()

	var/obj/item/card/id/other_id = attacking_item
	access |= other_id.GetAccess()
	log_id("[key_name(user)] copied all avaliable access from [other_id] to agent ID [src] at [AREACOORD(user)].")
	if(isliving(user) && user.mind && (user.mind.special_role || anyone))
		to_chat(usr, span_notice("The card's microscanners activate as you pass it over the ID, copying its access."))

/obj/item/card/id/syndicate/attack_self(mob/user)
	if(forge_disabled || !isliving(user) || !user.mind)
		return ..()

	var/first_use = !registered_name
	if(!user.mind.special_role && !anyone) //Unless anyone is allowed, only syndies can use the card, to stop metagaming.
		if(first_use) //If a non-syndie is the first to forge an unassigned agent ID, then anyone can forge it.
			anyone = TRUE
		else
			return ..()

	var/popup_input = tgui_alert(user, "Choose Action", "Agent ID", list("Show", "Forge/Reset", "Change Account ID"))
	if(isnull(popup_input) || QDELETED(src) || user.incapacitated)
		return

	if(popup_input == "Change Account ID")
		set_new_account(user)
		return
	if(popup_input == "Show")
		return ..()

	// if we've gotten to this point, it's going to be "Forge/Reset"

	assignment ||= "Assistant"

	var/input_name = stripped_input(user, "What name would you like to put on this card? Leave blank to randomise.", "Agent card name", registered_name ? registered_name : (ishuman(user) ? user.real_name : user.name), MAX_NAME_LEN)
	input_name = reject_bad_name(input_name, allow_numbers = TRUE)
	if(!input_name)
		// Invalid/blank names give a randomly generated one.
		if(user.gender == MALE)
			input_name = "[pick(GLOB.first_names_male)] [pick(GLOB.last_names)]"
		else if(user.gender == FEMALE)
			input_name = "[pick(GLOB.first_names_female)] [pick(GLOB.last_names)]"
		else
			input_name = "[pick(GLOB.first_names)] [pick(GLOB.last_names)]"

	var/target_id_style = "-"
	while(target_id_style[1] == "-") // trick. "-" is only non-valid option here.
		target_id_style = input(user, "Select an ID skin (Cancel to change nothing)\nCard HUD icon will follow the job you choose.", "Chameleon card shape") as null|anything in get_card_style_list(TRUE)
		if(!target_id_style)
			break

	var/target_occupation = stripped_input(user, "What occupation would you like to put on this card?\nNote: This will not grant any access levels other than Maintenance.", "Agent card job assignment", !(assignment in get_card_style_list(TRUE)) ? assignment : target_id_style, MAX_MESSAGE_LEN) // ternary operator means you keep custom title if your title is special(not in standard job titles). if that is in job title list, you just get new job title.
	target_occupation ||= (assignment || JOB_NAME_ASSISTANT)

	log_id("[key_name(user)] forged agent ID [src] name to [input_name] and occupation to [target_occupation] [target_id_style ? "with [target_id_style] card style" : "with non changed [icon_state] shape, [hud_state] hud style"] at [AREACOORD(user)].")
	set_registered_name(input_name, user)
	assignment = capitalize(target_occupation)
	if(target_id_style)
		icon_state = get_cardstyle_by_jobname(target_id_style)
		hud_state = get_hud_by_jobname(target_id_style)
		astype(user, /mob/living/carbon/human)?.sec_hud_set_ID()

	update_label()
	to_chat(user, span_notice("You successfully forge the ID card."))
	log_game("[key_name(user)] has forged \the [initial(name)] with name \"[registered_name]\" and occupation \"[assignment]\"[target_id_style ? " with [target_id_style] card style" : " with non changed [icon_state] shape, [hud_state] hud style"].")

	// First time use automatically sets the account id to the user.
	if (first_use && !registered_account && ishuman(user))
		var/datum/bank_account/account = SSeconomy.bank_accounts_by_id["[user.mind.account_id]"]
		if(account)
			set_registered_account(account)
			to_chat(user, span_notice("Your account number has been automatically assigned."))

#define BREAK_CHAMELEON_ACTION(item) \
do { \
	var/datum/action/item_action/chameleon/change/_action = locate() in item.actions; \
	_action?.emp_randomise(INFINITY); \
	item.AddElement(/datum/element/empprotection, EMP_PROTECT_SELF); \
} while(FALSE)

// broken chameleon agent card
/obj/item/card/id/syndicate/broken
	access = list() // their access is even broken

/obj/item/card/id/syndicate/broken/afterattack(obj/item/O, mob/user, proximity)
	return

/obj/item/card/id/syndicate/broken/Initialize(mapload)
	. = ..()
	BREAK_CHAMELEON_ACTION(src)

#undef BREAK_CHAMELEON_ACTION

/obj/item/card/id/syndicate/anyone
	anyone = TRUE

/// Overt nuclear-operative card. A distinct subtype so the plain agent card (used by undercover
/// traitors) stays untagged - only openly-Syndicate operatives get the employer + honorific.
/obj/item/card/id/syndicate/nuke_op
	employer = /datum/employer/syndicate
	allowed_ranks = list("Operative")

/obj/item/card/id/syndicate/nuke_leader
	name = "lead agent card"
	access = list(ACCESS_MAINT_TUNNELS, ACCESS_SYNDICATE, ACCESS_SYNDICATE_LEADER)
	employer = /datum/employer/syndicate
	allowed_ranks = list("Team Leader")

/obj/item/card/id/syndicate/ratvar
	name = "servant ID card"
	icon_state = "ratvar"
	access = list(ACCESS_CLOCKCULT, ACCESS_MAINT_TUNNELS)
	hud_state = JOB_HUD_UNKNOWN

/obj/item/card/id/syndicate_command
	name = "syndicate ID card"
	desc = "An ID straight from the Syndicate."
	registered_name = "Syndicate"
	icon_state = "syndicate"
	assignment = "Syndicate Officer"
	access = list(ACCESS_SYNDICATE)
	hud_state = JOB_HUD_SYNDICATE
	employer = /datum/employer/syndicate
	allowed_ranks = list("Agent")

/obj/item/card/id/syndicate/debug
	name = "\improper Debug ID"
	desc = "A shimmering ID card with the ability to open anything."
	icon_state = "centcom"
	registered_name = JOB_CENTCOM_CENTRAL_COMMAND
	assignment = JOB_CENTCOM_ADMIRAL
	anyone = TRUE
	hud_state = JOB_HUD_CENTCOM

/obj/item/card/id/syndicate/debug/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_GLOBAL))
	registered_account = SSeconomy.get_budget_account(ACCOUNT_VIP_ID)
	. = ..()

/obj/item/card/id/captains_spare
	name = "captain's spare ID"
	desc = "The spare ID of the High Lord himself."
	icon_state = "gold"
	inhand_icon_state = "gold_id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	registered_name = JOB_NAME_CAPTAIN
	assignment = JOB_NAME_CAPTAIN
	investigate_flags = ADMIN_INVESTIGATE_TARGET
	hud_state = JOB_HUD_ACTINGCAPTAIN
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Captain")

/obj/item/card/id/captains_spare/Initialize(mapload)
	var/datum/job/captain/J = new/datum/job/captain
	access = J.get_access()
	. = ..()

/obj/item/card/id/centcom
	name = "\improper CentCom ID"
	desc = "A shimmering Central Command ID card. Simply seeing this is illegal for the majority of the crew."
	icon_state = "centcom"
	registered_name = JOB_CENTCOM_CENTRAL_COMMAND
	assignment = JOB_CENTCOM_OFFICIAL
	hud_state = JOB_HUD_CENTCOM
	// Base CentCom card = the Official sent to inspect the station (CentCom-only access). The
	// /admiral and /intern subtypes below override the rank for those roles, which share this card.
	employer = /datum/employer/centcom
	allowed_ranks = list("Official")

/obj/item/card/id/centcom/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_CENTCOM))
	. = ..()

/obj/item/card/id/centcom/admiral
	assignment = JOB_CENTCOM_ADMIRAL
	allowed_ranks = list("Admiral")

/obj/item/card/id/centcom/intern
	assignment = "CentCom Intern"
	allowed_ranks = list("Intern")

/obj/item/card/id/centcom/commander
	registered_name = JOB_CENTCOM_COMMANDER
	assignment = JOB_CENTCOM_COMMANDER
	// All-station + CentCom access (full oversight) - the operational commander.
	allowed_ranks = list("Colonel")

/obj/item/card/id/centcom/commander/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION, REGION_CENTCOM))
	. = ..()

/obj/item/card/id/centcom/deathsquad
	registered_name = JOB_CENTCOM_COMMANDER
	assignment = JOB_ERT_DEATHSQUAD
	// Max access black-ops kill team. "Commando", not "Operative" - that's the Syndicate's word.
	allowed_ranks = list("Commando")

/obj/item/card/id/centcom/deathsquad/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION)) + get_centcom_access(JOB_ERT_DEATHSQUAD)
	. = ..()

/obj/item/card/id/ert
	name = "\improper CentCom ID"
	desc = "A shimmering Emergency Response Team ID card. All access with style."
	icon_state = "ert"
	registered_name = JOB_ERT_COMMANDER
	assignment = JOB_ERT_COMMANDER
	hud_state = JOB_HUD_CENTCOM
	// Base ERT card = the team commander; subtypes below inherit this employer.
	employer = /datum/employer/centcom
	allowed_ranks = list("Major")

/obj/item/card/id/ert/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION))+get_ert_access("commander")-ACCESS_CHANGE_IDS
	. = ..()

/obj/item/card/id/ert/Security
	registered_name = JOB_ERT_OFFICER
	assignment = JOB_ERT_OFFICER
	icon_state = "ert"
	allowed_ranks = list("Sergeant")

/obj/item/card/id/ert/Security/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION))+get_ert_access("sec")-ACCESS_CHANGE_IDS
	. = ..()

/obj/item/card/id/ert/Engineer
	registered_name = JOB_ERT_ENGINEER
	assignment = JOB_ERT_ENGINEER
	icon_state = "ert"
	allowed_ranks = list("Sapper")

/obj/item/card/id/ert/Engineer/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION))+get_ert_access("eng")-ACCESS_CHANGE_IDS
	. = ..()

/obj/item/card/id/ert/Medical
	registered_name = JOB_ERT_MEDICAL_DOCTOR
	assignment = JOB_ERT_MEDICAL_DOCTOR
	icon_state = "ert"
	allowed_ranks = list("Corpsman")

/obj/item/card/id/ert/Medical/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION)) +get_ert_access("med")-ACCESS_CHANGE_IDS
	. = ..()

/obj/item/card/id/ert/Janitor
	registered_name = JOB_ERT_JANITOR
	assignment = JOB_ERT_JANITOR
	icon_state = "ert"
	honorifics = list("Custodian")
	honorific_positions = HONORIFIC_POSITION_LAST | HONORIFIC_POSITION_NONE

/obj/item/card/id/ert/Janitor/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION))
	. = ..()

/obj/item/card/id/ert/clown
	registered_name = JOB_ERT_CLOWN
	assignment = JOB_ERT_CLOWN
	icon_state = "ert"
	honorifics = list("the Clown")
	honorific_positions = HONORIFIC_POSITION_LAST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/ert/clown/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION))
	. = ..()

/obj/item/card/id/ert/kudzu
	registered_name = "Weed Whacker"
	assignment = "Weed Whacker"
	icon_state = "ert"
	allowed_ranks = list() // utility ERT - CentCom-tagged but no field rank (overrides the base's Major)

/obj/item/card/id/ert/kudzu/Initialize(mapload)
	access = SSid_access.get_region_access_list(list(REGION_ALL_STATION))
	. = ..()

/obj/item/card/id/ert/lawyer
	registered_name = "CentCom Attorney"
	assignment = "CentCom Attorney"
	icon_state = "centcom"
	// CentCom's own counsel - keeps its ", Esq." (inline, so the base's Major is not derived).
	honorifics = list(", Esq.")
	honorific_positions = HONORIFIC_POSITION_LAST_FULL | HONORIFIC_POSITION_NONE

/// Trim for Bounty Hunters hired by centcom.
/obj/item/card/id/ert/bounty
	registered_name = "Bounty Hunter"
	assignment = "Bounty Hunter"
	icon_state = "ert"
	allowed_ranks = list() // hired contractor - CentCom-tagged but no field rank (overrides the base's Major)

/obj/item/card/id/ert/bounty/Initialize(mapload)
	. = ..()
	access = list(ACCESS_CENT_GENERAL)

/obj/item/card/id/ert/lawyer/Initialize(mapload)
	. = ..()
	access = list(ACCESS_CENT_GENERAL, ACCESS_COURT, ACCESS_BRIG, ACCESS_FORENSICS_LOCKERS)

/obj/item/card/id/gulag
	name = "prisoner ID card"
	desc = "You are a number, you are not a free man."
	icon_state = "orange"
	inhand_icon_state = "orange-id"
	lefthand_file = 'icons/mob/inhands/equipment/idcards_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/idcards_righthand.dmi'
	var/goal = 0 //How far from freedom?
	var/points = 0
	var/permanent = FALSE
	hud_state = JOB_HUD_PRISONER

/obj/item/card/id/gulag/examine(mob/user)
	. = ..()

	if(!permanent)
		. += span_notice("A little display on the card reads: You have accumulated [points] out of the [goal] points you need for freedom.")

	else
		. += span_notice("The mark on the ID indicates the sentence is permanent.")

/obj/item/card/id/gulag/one
	name = "Prisoner #13-001"
	registered_name = "Prisoner #13-001"

/obj/item/card/id/gulag/two
	name = "Prisoner #13-002"
	registered_name = "Prisoner #13-002"

/obj/item/card/id/gulag/three
	name = "Prisoner #13-003"
	registered_name = "Prisoner #13-003"

/obj/item/card/id/gulag/four
	name = "Prisoner #13-004"
	registered_name = "Prisoner #13-004"

/obj/item/card/id/gulag/five
	name = "Prisoner #13-005"
	registered_name = "Prisoner #13-005"

/obj/item/card/id/gulag/six
	name = "Prisoner #13-006"
	registered_name = "Prisoner #13-006"

/obj/item/card/id/gulag/seven
	name = "Prisoner #13-007"
	registered_name = "Prisoner #13-007"

/obj/item/card/id/golem
	name = "Golem Mining ID"
	assignment = "Free Golem"
	hud_state = JOB_HUD_RAWCARGO
	access = list(ACCESS_MINING, ACCESS_MINING_STATION, ACCESS_MECH_MINING, ACCESS_MAILSORTING, ACCESS_MINERAL_STOREROOM)
	var/need_setup = TRUE

/obj/item/card/id/golem/Initialize(mapload)
	registered_account = SSeconomy.get_budget_account(ACCOUNT_GOLEM_ID)
	. = ..()

/obj/item/card/id/golem/pickup(mob/user)
	. = ..()
	if(need_setup)
		if(isgolem(user))
			set_registered_name(user.name) // automatically change registered name if it's picked up by a golem at first time
		need_setup = FALSE
		// if non-golem picks it up, the renaming feature will be disabled

/obj/item/card/id/golem/spawner
	need_setup = FALSE

/obj/item/card/id/paper
	name = "paper nametag"
	desc = "Some spare papers taped into a vague card shape, with a name scribbled on it. Seems trustworthy."
	icon_state = "paper"
	armor_type = /datum/armor/id_paper
	resistance_flags = null  // removes all resistance because its a piece of paper
	access = list()
	assignment = "Unknown"
	hud_state = JOB_HUD_PAPER
	electric = FALSE

/datum/armor/id_paper
	acid = 50

/obj/item/card/id/paper/attackby(obj/item/W, mob/user, list/modifiers)
	if(istype(W, /obj/item/pen))
		var/target_name = tgui_input_text(user, "What name would you like to write onto the card?", "Written name:", registered_name || "John Doe", MAX_MESSAGE_LEN)
		set_registered_name(target_name || registered_name, user)  // in case they hit cancel
		to_chat(user, span_notice("You scribble the name [target_name] onto the slip."))
		var/target_job = tgui_input_text(user, "What job would you like to be displayed on the card?", "Assignment:", assignment || "Assistant", MAX_MESSAGE_LEN)
		assignment = target_job || assignment
		playsound(src, /datum/sound_effect/writing_pen, 50, TRUE, SHORT_RANGE_SOUND_EXTRARANGE, SOUND_FALLOFF_EXPONENT + 3, ignore_walls = FALSE)
		to_chat(user, span_notice("You scribble the name [target_job] onto the slip."))
		update_label()

/obj/item/card/id/paper/alt_click_can_use_id(mob/living/user)
	to_chat(user, span_warning("There's no money circuitry in here!"))

/obj/item/card/id/paper/insert_money(obj/item/I, mob/user, physical_currency)
	to_chat(user, span_warning("You can't insert money into a slip!"))  // not sure if this is triggerable but just as a safeclip

/obj/item/card/id/paper/GetAccess()
	return list()

/obj/item/card/id/paper/get_authority_access()
	return list()

/obj/item/card/id/away
	name = "\proper a perfectly generic identification card"
	desc = "A perfectly generic identification card. Looks like it could use some flavor."
	hud_state = JOB_HUD_UNKNOWN
	icon_state = "retro"
	registered_age = null
	access = list(ACCESS_AWAY_GENERAL)

/obj/item/card/id/away/hotel
	name = "Staff ID"
	desc = "A staff ID used to access the hotel's doors."
	hud_state = JOB_HUD_RAWSERVICE
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_MAINTENANCE)

/obj/item/card/id/away/hotel/securty
	name = "Officer ID"
	hud_state = JOB_HUD_RAWSECURITY
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_MAINTENANCE, ACCESS_AWAY_SEC)

/obj/item/card/id/away/old
	name = "\proper a perfectly generic identification card"
	desc = "A perfectly generic identification card. Looks like it could use some flavor."
	hud_state = JOB_HUD_RAWCENTCOM

/obj/item/card/id/away/old/sec
	name = "Charlie Station Security Officer's ID card"
	desc = "A faded Charlie Station ID card. You can make out the rank \"Security Officer\"."
	assignment = "Charlie Station Security Officer"
	hud_state = JOB_HUD_RAWSECURITY
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_SEC)

/obj/item/card/id/away/old/sci
	name = "Charlie Station Scientist's ID card"
	desc = "A faded Charlie Station ID card. You can make out the rank \"Scientist\"."
	assignment = "Charlie Station Scientist"
	hud_state = JOB_HUD_RAWSCIENCE
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_SCIENCE)

/obj/item/card/id/away/old/eng
	name = "Charlie Station Engineer's ID card"
	desc = "A faded Charlie Station ID card. You can make out the rank \"Station Engineer\"."
	assignment = "Charlie Station Engineer"
	hud_state = JOB_HUD_RAWENGINEERING
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_ENGINEERING)

/obj/item/card/id/away/old/equipment
	name = "Engineering Equipment Access"
	desc = "A special ID card that allows access to engineering equipment."
	hud_state = JOB_HUD_UNKNOWN
	access = list(ACCESS_AWAY_GENERAL, ACCESS_AWAY_ENGINEERING, ACCESS_ENGINE, ACCESS_ENGINE_EQUIP)

/obj/item/card/id/away/old/robo
	name = "Delta Station Roboticist's ID card"
	desc = "An ID card that allows access to bots maintenance protocols."
	access = list(ACCESS_AWAY_GENERAL, ACCESS_ROBOTICS, ACCESS_TOX)

/obj/item/card/id/away/deep_storage //deepstorage.dmm space ruin
	name = "bunker access ID"

///Department Budget Cards///

/obj/item/card/id/departmental_budget
	name = "departmental card (budget)"
	desc = "Provides access to the departmental budget."
	icon_state = "budget"
	var/department_ID = ACCOUNT_CIV_ID
	var/department_name = ACCOUNT_CIV_NAME
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	investigate_flags = ADMIN_INVESTIGATE_TARGET

/obj/item/card/id/departmental_budget/Initialize(mapload)
	. = ..()
	var/datum/bank_account/department/B = SSeconomy.get_budget_account(department_ID)
	if(HAS_TRAIT(SSstation, STATION_TRAIT_UNITED_BUDGET) && !B.is_nonstation_account())
		department_ID = ACCOUNT_CAR_ID
		department_name = ACCOUNT_ALL_NAME
		B = SSeconomy.get_budget_account(department_ID)

	if(B)
		registered_account = B
		if(!B.bank_cards.Find(src))
			B.bank_cards += src
		name = "departmental card ([department_name])"
		desc = "Provides access to the [department_name] budget."
	SSeconomy.dep_cards += src

/obj/item/card/id/departmental_budget/Destroy()
	SSeconomy.dep_cards -= src
	return ..()

/obj/item/card/id/departmental_budget/civ
	department_ID = ACCOUNT_CIV_ID
	department_name = ACCOUNT_CIV_NAME
	icon_state = "budget"
	hud_state = JOB_HUD_RAWCOMMAND

/obj/item/card/id/departmental_budget/eng
	department_ID = ACCOUNT_ENG_ID
	department_name = ACCOUNT_ENG_NAME
	icon_state = "budget_eng"
	hud_state = JOB_HUD_RAWENGINEERING

/obj/item/card/id/departmental_budget/sci
	department_ID = ACCOUNT_SCI_ID
	department_name = ACCOUNT_SCI_NAME
	icon_state = "budget_sci"
	hud_state = JOB_HUD_RAWSCIENCE

/obj/item/card/id/departmental_budget/med
	department_ID = ACCOUNT_MED_ID
	department_name = ACCOUNT_MED_NAME
	icon_state = "budget_med"
	hud_state = JOB_HUD_RAWMEDICAL

/obj/item/card/id/departmental_budget/srv
	department_ID = ACCOUNT_SRV_ID
	department_name = ACCOUNT_SRV_NAME
	icon_state = "budget_srv"
	hud_state = JOB_HUD_RAWSERVICE

/obj/item/card/id/departmental_budget/car
	department_ID = ACCOUNT_CAR_ID
	department_name = ACCOUNT_CAR_NAME
	icon_state = "budget_car"
	hud_state = JOB_HUD_RAWCARGO

/obj/item/card/id/departmental_budget/sec
	department_ID = ACCOUNT_SEC_ID
	department_name = ACCOUNT_SEC_NAME
	icon_state = "budget_sec"
	hud_state = JOB_HUD_RAWSECURITY

// These will never be spawned, but should be trackable by admins anyway.
/obj/item/card/id/departmental_budget/com
	department_ID = ACCOUNT_COM_ID
	department_name = ACCOUNT_COM_NAME
	icon_state = "budget_centcom"
	hud_state = JOB_HUD_ACTINGCAPTAIN

/obj/item/card/id/departmental_budget/vip
	department_ID = ACCOUNT_VIP_ID
	department_name = ACCOUNT_VIP_NAME
	icon_state = "budget_centcom"
	hud_state = JOB_HUD_VIP

/// Job Specific ID Cards///
// These should have default job name and hud state, etc, because chameleon card needs such information
// ---- Command ----
/obj/item/card/id/job/captain
	name = "Job card (Com) - Captain"
	icon_state = "captain"
	assignment = JOB_NAME_CAPTAIN
	hud_state = JOB_HUD_CAPTAIN
	intern_alt_name = "Captain-in-Training"
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Commander", "Captain")

/obj/item/card/id/job/rawcommand
	name = "Job card (Com) - Custom"
	icon_state = JOB_HUD_RAWCOMMAND
	hud_state = JOB_HUD_RAWCOMMAND

// ---- Service ----
/obj/item/card/id/job/assistant
	name = "Job card (Serv) - Assistant"
	icon_state = "id"
	assignment = JOB_NAME_ASSISTANT
	hud_state = JOB_HUD_ASSISTANT
	intern_alt_name = "Intern"

/obj/item/card/id/job/head_of_personnel
	name = "Job card (Serv) - HoP"
	icon_state = "hop"
	assignment = JOB_NAME_HEADOFPERSONNEL
	hud_state = JOB_HUD_HEADOFPERSONNEL
	intern_alt_name = "Head of Personnel-in-Training"
	// The Captain's right hand / executive officer: a Nanotrasen command commission.
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Lieutenant Commander", "Commander")

/obj/item/card/id/job/botanist
	name = "Job card (Serv) - Botanist"
	icon_state = "serv"
	assignment = JOB_NAME_BOTANIST
	hud_state = JOB_HUD_BOTANIST

/obj/item/card/id/job/cook
	name = "Job card (Serv) - Cook"
	icon_state = "serv"
	assignment = JOB_NAME_COOK
	hud_state = JOB_HUD_COOK
	honorifics = list("Cook", "Chef")
	honorific_positions = HONORIFIC_POSITION_FIRST | HONORIFIC_POSITION_LAST | HONORIFIC_POSITION_FIRST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/job/bartender
	name = "Job card (Serv) - Bartender"
	icon_state = "serv"
	assignment = JOB_NAME_BARTENDER
	hud_state = JOB_HUD_BARTENDER

/obj/item/card/id/job/barber
	name = "Job card (Serv) - Barber"
	icon_state = "serv"
	assignment = JOB_NAME_BARBER
	hud_state = JOB_HUD_BARBER

/obj/item/card/id/job/stage_magician
	name = "Job card (Serv) - Magician"
	icon_state = "serv"
	assignment = JOB_NAME_STAGEMAGICIAN
	hud_state = JOB_HUD_STAGEMAGICIAN

/obj/item/card/id/job/curator
	name = "Job card (Serv) - Curator"
	icon_state = "chap"
	assignment = JOB_NAME_CURATOR
	hud_state = JOB_HUD_CURATOR

/obj/item/card/id/job/chaplain
	name = "Job card (Serv) - Chaplain"
	icon_state = "chap"
	assignment = JOB_NAME_CHAPLAIN
	hud_state = JOB_HUD_CHAPLAIN
	honorifics = list("Chaplain", "Reverend")
	honorific_positions = HONORIFIC_POSITION_FIRST | HONORIFIC_POSITION_LAST | HONORIFIC_POSITION_FIRST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/job/janitor
	name = "Job card (Serv) - Janitor"
	icon_state = "janitor"
	assignment = JOB_NAME_JANITOR
	hud_state = JOB_HUD_JANITOR
	honorifics = list("Custodian")
	honorific_positions = HONORIFIC_POSITION_FIRST | HONORIFIC_POSITION_LAST | HONORIFIC_POSITION_FIRST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/job/clown
	name = "Job card (Serv) - Clown"
	icon_state = "clown"
	assignment = JOB_NAME_CLOWN
	hud_state = JOB_HUD_CLOWN
	honorifics = list(" the Clown")
	honorific_positions = HONORIFIC_POSITION_LAST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/job/mime
	name = "Job card (Serv) - Mime"
	icon_state = "mime"
	assignment = JOB_NAME_MIME
	hud_state = JOB_HUD_MIME
	honorifics = list(" the Mime")
	honorific_positions = HONORIFIC_POSITION_LAST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/job/lawyer
	name = "Job card (Serv) - Lawyer"
	icon_state = "lawyer"
	assignment = JOB_NAME_LAWYER
	hud_state = JOB_HUD_LAWYER
	// Nanotrasen's legal/compliance arm - the lore's "lawyers to keep the station in check".
	// The inline ", Esq." is kept (apply_employer only derives a menu when the card has none),
	// so they read as NT personnel but carry their own professional honorific.
	employer = /datum/employer/nanotrasen
	honorifics = list(", Esq.")
	honorific_positions = HONORIFIC_POSITION_LAST_FULL | HONORIFIC_POSITION_NONE

/obj/item/card/id/job/rawservice
	name = "Job card (Serv) - Custom"
	icon_state = JOB_HUD_RAWSERVICE
	hud_state = JOB_HUD_RAWSERVICE

// ---- Cargo ----
/obj/item/card/id/job/quartermaster
	name = "Job card (Cargo) - QM"
	icon_state = "qm"
	assignment = JOB_NAME_QUARTERMASTER
	hud_state = JOB_HUD_QUARTERMASTER
	intern_alt_name = "Quartermaster-in-Training"
	employer = /datum/employer/auri_freight
	allowed_ranks = list("Loadmaster", "Superintendent")

/obj/item/card/id/job/shaft_miner
	name = "Job card (Cargo) - Shaft Miner"
	icon_state = "miner"
	assignment = JOB_NAME_SHAFTMINER
	hud_state = JOB_HUD_SHAFTMINER
	employer = /datum/employer/auri_freight
	allowed_ranks = list("Prospector")

/obj/item/card/id/job/senior_technician
	name = "Job card (Cargo) - Senior Tech"
	icon_state = "cargo"
	assignment = JOB_NAME_SENIORTECHNICIAN
	hud_state = JOB_HUD_CARGOTECHNICIAN
	// Senior rung of the Auri Freight ladder defaults first in the honorific menu.
	employer = /datum/employer/auri_freight
	allowed_ranks = list("Loadmaster", "Logistician")

/obj/item/card/id/job/cargo_technician
	name = "Job card (Cargo) - Cargo Tech"
	icon_state = "cargo"
	assignment = JOB_NAME_CARGOTECHNICIAN
	hud_state = JOB_HUD_CARGOTECHNICIAN
	employer = /datum/employer/auri_freight
	allowed_ranks = list("Courier", "Logistician")

/obj/item/card/id/job/rawcargo
	name = "Job card (Cargo) - Custom"
	icon_state = "rawcargo"
	hud_state = JOB_HUD_RAWCARGO

// ---- Engineering -----
/obj/item/card/id/job/chief_engineer
	name = "Job card (Eng) - CE"
	icon_state = "ce"
	assignment = JOB_NAME_CHIEFENGINEER
	hud_state = JOB_HUD_CHIEFENGINEER
	intern_alt_name = "Chief Engineer-in-Training"
	employer = /datum/employer/emberline
	allowed_ranks = list("Foreman", "Chief Engineer")

/obj/item/card/id/job/senior_engineer
	name = "Job card (Eng) - Senior Engi"
	icon_state = "engi"
	assignment = JOB_NAME_SENIORENGINEER
	hud_state = JOB_HUD_STATIONENGINEER
	// Senior rung of the Emberline ladder defaults first in the honorific menu.
	employer = /datum/employer/emberline
	allowed_ranks = list("Senior Engineer", "Foreman")

/obj/item/card/id/job/station_engineer
	name = "Job card (Eng) - Station Engi"
	icon_state = "engi"
	assignment = JOB_NAME_STATIONENGINEER
	hud_state = JOB_HUD_STATIONENGINEER
	employer = /datum/employer/emberline
	allowed_ranks = list("Engineer", "Senior Engineer")

/obj/item/card/id/job/senior_engineer
	name = "Job card (Eng) - Senior Engi"
	icon_state = "engi"
	assignment = JOB_NAME_SENIORENGINEER
	hud_state = JOB_HUD_STATIONENGINEER
	employer = /datum/employer/emberline
	// The position is "Senior Engineer"; the holder may present under either Emberline rung -
	// "Senior Engineer" (experience) or "Foreman" (the appointed-boss word). Job and honorific
	// are separate axes: see code/datums/employers.dm.
	allowed_ranks = list("Senior Engineer", "Foreman")

/obj/item/card/id/job/atmospheric_technician
	name = "Job card (Eng) - Atmos"
	icon_state = "atmos"
	assignment = JOB_NAME_ATMOSPHERICTECHNICIAN
	hud_state = JOB_HUD_ATMOSPHERICTECHNICIAN
	// Atmospherics is a specialty; let them rank alongside station engineers, not strictly under.
	employer = /datum/employer/emberline
	allowed_ranks = list("Technician", "Engineer")

/obj/item/card/id/job/rawengineering
	name = "Job card (Eng) - Custom"
	icon_state = "rawengineering"
	hud_state = JOB_HUD_RAWENGINEERING

// ---- Medical ----
/obj/item/card/id/job/chief_medical_officer
	name = "Job card (Med) - CMO"
	icon_state = "cmo"
	assignment = JOB_NAME_CHIEFMEDICALOFFICER
	hud_state = JOB_HUD_CHIEFMEDICALOFFICER
	intern_alt_name = "Chief Medical Officer-in-Training"
	employer = /datum/employer/acrux
	allowed_ranks = list("Consultant")

/obj/item/card/id/job/senior_physician
	name = "Job card (Med) - Senior Phys"
	icon_state = "med"
	assignment = JOB_NAME_SENIORPHYSICIAN
	hud_state = JOB_HUD_MEDICALDOCTOR
	// Senior rung of the Acrux ladder defaults first in the honorific menu.
	employer = /datum/employer/acrux
	allowed_ranks = list("Physician", "Consultant")

/obj/item/card/id/job/medical_doctor
	name = "Job card (Med) - Medical Doctor"
	icon_state = "med"
	assignment = JOB_NAME_MEDICALDOCTOR
	hud_state = JOB_HUD_MEDICALDOCTOR
	employer = /datum/employer/acrux
	allowed_ranks = list("Doctor", "Physician")

/obj/item/card/id/job/paramedic
	name = "Job card (Med) - Paramedic"
	icon_state = "paramed"
	assignment = JOB_NAME_PARAMEDIC
	hud_state = JOB_HUD_PARAMEDIC
	employer = /datum/employer/acrux
	allowed_ranks = list("Medical Technician")

/obj/item/card/id/job/virologist
	name = "Job card (Med) - Virologist"
	icon_state = "viro"
	assignment = JOB_NAME_VIROLOGIST
	hud_state = JOB_HUD_VIROLOGIST
	employer = /datum/employer/acrux
	allowed_ranks = list("Doctor")

/obj/item/card/id/job/chemist
	name = "Job card (Med) - Chemist"
	icon_state = "chemist"
	assignment = JOB_NAME_CHEMIST
	hud_state = JOB_HUD_CHEMIST
	employer = /datum/employer/acrux
	allowed_ranks = list("Doctor")

/obj/item/card/id/job/geneticist
	name = "Job card (Med) - Geneticist"
	icon_state = "gene"
	assignment = JOB_NAME_GENETICIST
	hud_state = JOB_HUD_GENETICIST
	employer = /datum/employer/acrux
	allowed_ranks = list("Doctor")

/obj/item/card/id/job/psychiatrist
	name = "Job card (Med) - Psychiatrist"
	icon_state = "med"
	assignment = JOB_NAME_PSYCHIATRIST
	hud_state = JOB_HUD_PSYCHIATRIST
	employer = /datum/employer/acrux
	allowed_ranks = list("Consultant")

/obj/item/card/id/job/rawmedical
	name = "Job card (Med) - Custom"
	icon_state = "rawmedical"
	hud_state = JOB_HUD_RAWMEDICAL


// ---- Science -----
/obj/item/card/id/job/research_director
	name = "Job card (RND) - RD"
	icon_state = "rd"
	assignment = JOB_NAME_RESEARCHDIRECTOR
	hud_state = JOB_HUD_RESEARCHDIRECTOR
	intern_alt_name = "Research Director-in-Training"
	// Science head - a senior civilian scientist, not a command officer.
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Senior Researcher", "Research Director")

/obj/item/card/id/job/senior_researcher
	name = "Job card (RND) - Senior Rsch"
	icon_state = "sci"
	assignment = JOB_NAME_SENIORRESEARCHER
	hud_state = JOB_HUD_SCIENTIST
	// Senior rung of the Nanotrasen research ladder defaults first in the honorific menu.
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Senior Researcher", "Researcher")

/obj/item/card/id/job/scientist
	name = "Job card (RND) - Scientist"
	icon_state = "sci"
	assignment = JOB_NAME_SCIENTIST
	hud_state = JOB_HUD_SCIENTIST
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Researcher", "Senior Researcher")

/obj/item/card/id/job/roboticist
	name = "Job card (RND) - Roboticist"
	icon_state = "roboticist"
	assignment = JOB_NAME_ROBOTICIST
	hud_state = JOB_HUD_ROBOTICIST
	// A robotics specialist ranks with scientists, not below them.
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Researcher", "Senior Researcher")

/obj/item/card/id/job/exploration_crew
	name = "Job card (RND) - Explo Crew"
	icon_state = "exploration"
	assignment = JOB_NAME_EXPLORATIONCREW
	hud_state = JOB_HUD_EXPLORATIONCREW
	employer = /datum/employer/nanotrasen
	allowed_ranks = list("Researcher", "Explorer")

/obj/item/card/id/job/rawscience
	name = "Job card (RND) - Custom"
	icon_state = "rawscience"
	hud_state = JOB_HUD_RAWSCIENCE

// ---- Security ----
/obj/item/card/id/job/head_of_security
	name = "Job card (Sec) - HoS"
	icon_state = "hos"
	assignment = JOB_NAME_HEADOFSECURITY
	hud_state = JOB_HUD_HEADOFSECURITY
	intern_alt_name = "Head of Security-in-Training"
	employer = /datum/employer/auri
	allowed_ranks = list("Lieutenant", "Chief Officer")

/obj/item/card/id/job/warden
	name = "Job card (Sec) - Warden"
	icon_state = "warden"
	assignment = JOB_NAME_WARDEN
	hud_state = JOB_HUD_WARDEN
	employer = /datum/employer/auri
	allowed_ranks = list("Officer", "Sergeant", "Lieutenant")

/obj/item/card/id/job/senior_officer
	name = "Job card (Sec) - Senior Officer"
	icon_state = "sec"
	assignment = JOB_NAME_SENIOROFFICER
	hud_state = JOB_HUD_SECURITYOFFICER
	// Senior NCO rung of the Auri ladder - Sergeant, which line officers cannot use.
	employer = /datum/employer/auri
	allowed_ranks = list("Sergeant", "Corporal")

/obj/item/card/id/job/security_officer
	name = "Job card (Sec) - Security Officer"
	icon_state = "sec"
	assignment = JOB_NAME_SECURITYOFFICER
	hud_state = JOB_HUD_SECURITYOFFICER
	employer = /datum/employer/auri
	allowed_ranks = list("Officer", "Corporal")

/obj/item/card/id/job/detective
	name = "Job card (Sec) - Detective"
	icon_state = "detective"
	assignment = JOB_NAME_DETECTIVE
	hud_state = JOB_HUD_DETECTIVE
	employer = /datum/employer/auri
	allowed_ranks = list("Detective")

/obj/item/card/id/job/brig_physician
	name = "Job card (Sec) - Brig Phys"
	icon_state = "brigphys"
	assignment = JOB_NAME_BRIGPHYSICIAN
	hud_state = JOB_HUD_BRIGPHYSICIAN
	// Cross-cutting case: an Acrux medic embedded in an Auri-run department.
	employer = /datum/employer/acrux
	allowed_ranks = list("Doctor")

/obj/item/card/id/job/deputy
	name = "Job card (Sec) - Deputy"
	icon_state = "deputy"
	assignment = JOB_NAME_DEPUTY
	hud_state = JOB_HUD_DEPUTY

/obj/item/card/id/job/rawsecurity
	name = "Job card (Sec) - Custom"
	icon_state = "rawsecurity"
	hud_state = JOB_HUD_RAWSECURITY

// ---- ???? ----
/obj/item/card/id/job/unknown
	name = "Job card - unassigned"
	icon_state = "id"
	hud_state = JOB_HUD_UNKNOWN

/obj/item/card/id/job/prisoner
	name = "Prisoner Identification Card"
	desc = "A rugged plastized ID card designed for use by prisoners. Purely to facilitate the convenience of digitalised currency."
	icon_state = "orange"
	assignment = JOB_NAME_PRISONER
	hud_state = JOB_HUD_PRISONER

/obj/item/card/id/gold/vip
	name = "important gold identification card"
	assignment = JOB_NAME_VIP
	hud_state = JOB_HUD_VIP

/obj/item/card/id/gold/king
	name = "their majesty's gold identification card"
	assignment = JOB_NAME_KING
	hud_state = JOB_HUD_KING

/obj/item/card/id/pass
	name = "promotion pass"
	desc = "A card that, when swiped on your ID card, will grant you all the access. Should not substitute your actual ID card."
	icon_state = "data_1"
	registered_name = "Unregistered ID"
	assignment = "Access Pass"
	hud_state = JOB_HUD_UNKNOWN

/obj/item/card/id/pass/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if (!proximity)
		return .
	var/obj/item/card/id/idcard = target
	if(istype(idcard))
		if(!idcard.electric)
			to_chat(user, to_chat(user, span_warning("You swipe the id card. Nothing happens. ")))
			return
		idcard.add_access(access)
		if(assignment!=initial(assignment))
			idcard.assignment = assignment
		if(name!=initial(name))
			idcard.name = name

		on_applied(target, user, idcard)

/obj/item/card/id/pass/proc/on_applied(atom/target, mob/user, obj/item/card/id/idcard)
	to_chat(user, "You upgrade your [idcard] with the [name].")
	log_id("[key_name(user)] added access to '[idcard]' using [src] at [AREACOORD(user)].")
	qdel(src)

#undef ID_ICON_BORDERS
#undef INTERN_THRESHOLD_FALLBACK_HOURS
