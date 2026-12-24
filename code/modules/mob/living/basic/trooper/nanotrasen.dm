/// Nanotrasen Private Security forces
/mob/living/basic/trooper/nanotrasen
	name = "\improper Nanotrasen Private Security Officer"
	desc = "An officer of Nanotrasen's private security force. Seems rather unpleased to meet you."
	icon_state = "nanotrasen"
	icon_living = "nanotrasen"
	melee_damage = 12
	faction = list(FACTION_NANOTRASEN_PRIVATE)
	corpse = /obj/effect/mob_spawn/human/corpse/nanotrasensoldier

/mob/living/basic/trooper/nanotrasen/assess_threat(judgment_criteria, lasercolor, datum/callback/weaponcheck)
	return -10 // Respect our troops

/// A variant that calls for reinforcements on spotting a target
/mob/living/basic/trooper/nanotrasen/screaming
	ai_controller = /datum/ai_controller/basic_controller/trooper/calls_reinforcements

/mob/living/basic/trooper/nanotrasen/ranged
	icon_state = "nanotrasenranged"
	icon_living = "nanotrasenranged"
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged
	/// Type of bullet we use
	var/obj/item/ammo_casing/casingtype = /obj/item/ammo_casing/c45
	/// Sound to play when firing weapon
	var/projectilesound = 'sound/weapons/gun/pistol/shot_alt.ogg'
	/// number of burst shots
	var/burst_shots
	/// Time between taking shots
	var/ranged_cooldown = 1 SECONDS

/mob/living/basic/trooper/nanotrasen/ranged/Initialize(mapload)
	. = ..()
	AddComponent(\
		/datum/component/ranged_attacks,\
		casing_type = casingtype,\
		projectile_sound = projectilesound,\
		cooldown_time = ranged_cooldown,\
		burst_shots = burst_shots,\
	)
	if (ranged_cooldown <= 1 SECONDS)
		AddComponent(/datum/component/ranged_mob_full_auto)
	ai_controller.set_blackboard_key(BB_RANGED_CAN_SHOOT_METHOD, CAN_SHOOT_METHOD_LOSCHECK)
	var/obj/projectile/myproj = initial(casingtype.projectile_type)
	ai_controller.set_blackboard_key(BB_RANGED_PROJECTILE_MOVE_FLAGS, initial(myproj.pass_flags))

/mob/living/basic/trooper/nanotrasen/ranged/smg
	icon_state = "nanotrasenrangedsmg"
	icon_living = "nanotrasenrangedsmg"
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged/burst
	casingtype = /obj/item/ammo_casing/c46x30mm
	projectilesound = 'sound/weapons/gun/smg/shot.ogg'
	burst_shots = 3
	ranged_cooldown = 3 SECONDS

/mob/living/basic/trooper/nanotrasen/ranged/assault
	name = "Nanotrasen Assault Officer"
	desc = "Nanotrasen Assault Officer. Contact CentCom if you saw him on your station. Prepare to die, if you've been found near Syndicate property."
	icon_state = "nanotrasenrangedlmg"
	icon_living = "nanotrasenrangedlmg"
	casingtype = /obj/item/ammo_casing/c46x30mm
	burst_shots = 4
	ranged_cooldown = 3 SECONDS
	projectilesound = 'sound/weapons/gun/smg/shot.ogg'
	corpse = /obj/effect/mob_spawn/human/corpse/nanotrasenassaultsoldier

/mob/living/basic/trooper/nanotrasen/ranged/elite
	name = "Nanotrasen Elite Assault Officer"
	desc = "Pray for your life, syndicate. Run while you can."
	icon_state = "nanotrasenrangedshot"
	icon_living = "nanotrasenrangedshot"
	maxHealth = 150
	health = 150
	unsuitable_atmos_damage = 0
	unsuitable_cold_damage = 0
	casingtype = /obj/item/ammo_casing/energy/laser
	burst_shots = 3
	projectilesound = 'sound/weapons/laser.ogg'
	ranged_cooldown = 5 SECONDS
	corpse = /obj/effect/gibspawner/human

/// A more peaceful variant that will only attack when attacked, or when another Nanotrasen officer calls for help.
/mob/living/basic/trooper/nanotrasen/peaceful
	desc = "An officer of Nanotrasen's private security force."
	ai_controller = /datum/ai_controller/basic_controller/trooper/peaceful

/mob/living/basic/trooper/nanotrasen/peaceful/Initialize(mapload)
	. = ..()
	var/datum/callback/retaliate_callback = CALLBACK(src, PROC_REF(ai_retaliate_behaviour))
	AddComponent(/datum/component/ai_retaliate_advanced, retaliate_callback)

/mob/living/basic/trooper/nanotrasen/ranged/smg/peaceful
	desc = "An officer of Nanotrasen's private security force."
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged/burst/peaceful_burst

/mob/living/basic/trooper/nanotrasen/ranged/smg/peaceful/Initialize(mapload)
	. = ..()
	var/datum/callback/retaliate_callback = CALLBACK(src, PROC_REF(ai_retaliate_behaviour))
	AddComponent(/datum/component/ai_retaliate_advanced, retaliate_callback)

/mob/living/basic/trooper/nanotrasen/proc/ai_retaliate_behaviour(mob/living/attacker)
	if (!istype(attacker))
		return
	for (var/mob/living/basic/trooper/nanotrasen/potential_trooper in oview(src, 7))
		potential_trooper.ai_controller.set_blackboard_key_assoc_lazylist(BB_BASIC_MOB_RETALIATE_LIST, attacker, world.time)
