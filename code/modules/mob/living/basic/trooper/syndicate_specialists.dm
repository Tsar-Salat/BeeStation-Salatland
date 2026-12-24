/mob/living/basic/trooper/syndicate/ranged/sniper
	name = "Syndicate Sniper"
	desc = "One of the best snipers the syndicate has to offer. Take cover or get shot!"
	icon_state = "fsniper"
	icon_living = "fsniper"
	maxHealth = 250
	health = 250
	speed = 1.5
	melee_damage = 20
	melee_attack_cooldown = 0.8 SECONDS
	attack_verb_continuous = "hits"
	attack_verb_simple = "hit"
	attack_sound = 'sound/weapons/genhit3.ogg'
	death_sound = 'sound/creatures/wardendeath.ogg'
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged/sniper
	casingtype = /obj/item/ammo_casing/p50
	projectilesound = 'sound/weapons/gun/sniper/shot.ogg'
	ranged_cooldown = 4 SECONDS
	corpse = /obj/effect/mob_spawn/human/corpse/sniper
	loot = list(
		/obj/item/gun/ballistic/sniper_rifle,
		/obj/item/ammo_box/magazine/sniper_rounds,
		/obj/item/ammo_box/magazine/sniper_rounds/penetrator,
		/obj/item/ammo_box/magazine/sniper_rounds/soporific,
	)
	/// Lines we sometimes say when taking a shot
	var/list/taunts = list("You're pretty good.", "You can't dodge everything!", "Fall down already!")
	COOLDOWN_DECLARE(rack_cooldown)

/mob/living/basic/trooper/syndicate/ranged/sniper/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_BASICMOB_PRE_ATTACK_RANGED, PROC_REF(load_round))
	RegisterSignal(src, COMSIG_AI_BLACKBOARD_KEY_SET(BB_CURRENT_TARGET), PROC_REF(on_target_spotted))

/mob/living/basic/trooper/syndicate/ranged/sniper/proc/load_round(datum/source, atom/target, modifiers)
	SIGNAL_HANDLER
	var/datum/component/ranged_attacks/rifle = GetComponent(/datum/component/ranged_attacks)
	rifle.casing_type = pick(/obj/item/ammo_casing/p50, /obj/item/ammo_casing/p50/penetrator)
	if(prob(5))
		INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, say), pick(taunts))

/mob/living/basic/trooper/syndicate/ranged/sniper/proc/on_target_spotted(datum/source)
	SIGNAL_HANDLER
	if(!COOLDOWN_FINISHED(src, rack_cooldown))
		return
	COOLDOWN_START(src, rack_cooldown, 15 SECONDS)
	playsound(src, 'sound/weapons/gun/sniper/rack.ogg', 80, TRUE)

/mob/living/basic/trooper/syndicate/heavy
	name = "Heavy gunner"
	desc = "They didn't get that backpack for nothing."
	icon_state = "Heavy"
	icon_living = "Heavy"
	maxHealth = 300
	health = 300
	speed = 2
	melee_damage = 25
	attack_verb_continuous = "hits"
	attack_verb_simple = "hit"
	attack_sound = 'sound/weapons/genhit3.ogg'
	death_sound = 'sound/creatures/heavydeath1.ogg'
	corpse = /obj/effect/mob_spawn/human/corpse/heavy
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged/heavy
	/// How many beams one burst fires
	var/burst_shots = 65
	/// Time between beams in a burst
	var/burst_interval = 0.05 SECONDS
	/// TRUE while the minigun spins up before a burst
	var/spinning_up = FALSE
	/// TRUE once spun up, letting the next ranged attack through
	var/spun_up = FALSE
	COOLDOWN_DECLARE(sight_cooldown)

/mob/living/basic/trooper/syndicate/heavy/Initialize(mapload)
	. = ..()
	var/datum/component/ranged_attacks/minigun = AddComponent(\
		/datum/component/ranged_attacks,\
		projectile_type = /obj/projectile/beam,\
		burst_shots = burst_shots,\
		burst_intervals = burst_interval,\
		cooldown_time = 11 SECONDS,\
	)
	// A null argument takes the pistol sound default; the spin sounds cover the burst instead.
	minigun.projectile_sound = null
	ai_controller.set_blackboard_key(BB_RANGED_CAN_SHOOT_METHOD, CAN_SHOOT_METHOD_LOSCHECK)
	ai_controller.set_blackboard_key(BB_RANGED_PROJECTILE_MOVE_FLAGS, /obj/projectile/beam::pass_flags)
	RegisterSignal(src, COMSIG_BASICMOB_PRE_ATTACK_RANGED, PROC_REF(on_ranged_attack))
	RegisterSignal(src, COMSIG_AI_BLACKBOARD_KEY_SET(BB_CURRENT_TARGET), PROC_REF(on_target_spotted))

/mob/living/basic/trooper/syndicate/heavy/proc/on_ranged_attack(datum/source, atom/target, modifiers)
	SIGNAL_HANDLER
	if(spun_up)
		spun_up = FALSE
		playsound(src, 'sound/weapons/heavyminigunshoot.ogg', 30, FALSE)
		addtimer(CALLBACK(src, PROC_REF(spin_down)), burst_shots * burst_interval)
		return NONE
	if(!spinning_up)
		spinning_up = TRUE
		playsound(src, 'sound/weapons/heavyminigunstart.ogg', 30, FALSE)
		set_varspeed(initial(speed) + 2)
		addtimer(CALLBACK(src, PROC_REF(finish_spin_up), target), 1.5 SECONDS)
	return COMPONENT_CANCEL_RANGED_ATTACK

/mob/living/basic/trooper/syndicate/heavy/proc/finish_spin_up(atom/target)
	spinning_up = FALSE
	set_varspeed(initial(speed))
	if(stat == DEAD || QDELETED(target))
		return
	spun_up = TRUE
	RangedAttack(target)
	spun_up = FALSE

/mob/living/basic/trooper/syndicate/heavy/proc/spin_down()
	playsound(src, 'sound/weapons/heavyminigunstop.ogg', 30, FALSE)

/mob/living/basic/trooper/syndicate/heavy/proc/on_target_spotted(datum/source)
	SIGNAL_HANDLER
	if(!COOLDOWN_FINISHED(src, sight_cooldown))
		return
	COOLDOWN_START(src, sight_cooldown, 30 SECONDS)
	playsound(src, 'sound/creatures/heavysight1.ogg', 30, FALSE)

/datum/ai_controller/basic_controller/trooper/ranged/sniper
	behavior_tree_json = "code/modules/mob/living/basic/trooper/sniper.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
		BB_REINFORCEMENTS_SAY = "I've got you in my scope.",
		BB_CALLS_REINFORCEMENTS = TRUE,
		BB_RANGED_SKIRMISH_MIN_DISTANCE = 4,
		BB_RANGED_SKIRMISH_MAX_DISTANCE = 6
	)

/datum/ai_controller/basic_controller/trooper/ranged/heavy
	behavior_tree_json = "code/modules/mob/living/basic/trooper/heavy.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
		BB_RANGED_SKIRMISH_MIN_DISTANCE = 4,
		BB_RANGED_SKIRMISH_MAX_DISTANCE = 5
	)
