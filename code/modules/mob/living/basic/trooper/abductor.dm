/// Abductor troopers
/mob/living/basic/trooper/abductor
	name = "Abductor Agent"
	desc = "Mezaflorp?"
	icon_state = "abductor"
	icon_living = "abductor"
	faction = list(FACTION_SYNDICATE)
	corpse = /obj/effect/mob_spawn/human/corpse/abductor

/mob/living/basic/trooper/abductor/melee
	icon_state = "abductor_melee"
	icon_living = "abductor_melee"
	melee_damage = 15
	corpse = /obj/effect/gibspawner/human
	attack_verb_continuous = "beats"
	attack_verb_simple = "beat"
	attack_sound = 'sound/weapons/egloves.ogg'
	attack_vis_effect = ATTACK_EFFECT_SLASH

/mob/living/basic/trooper/abductor/ranged
	icon_state = "abductor_ranged"
	icon_living = "abductor_ranged"
	corpse = /obj/effect/gibspawner/human
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged
	/// Type of bullet we use
	var/obj/item/ammo_casing/casingtype = /obj/item/ammo_casing/energy/lasergun
	/// Sound to play when firing weapon
	var/projectilesound = 'sound/weapons/laser2.ogg'
	/// number of burst shots
	var/burst_shots = 1
	/// Time between taking shots
	var/ranged_cooldown = 5 SECONDS

/mob/living/basic/trooper/abductor/ranged/Initialize(mapload)
	. = ..()
	AddComponent(\
		/datum/component/ranged_attacks,\
		casing_type = casingtype,\
		projectile_sound = projectilesound,\
		cooldown_time = ranged_cooldown,\
		burst_shots = burst_shots,\
	)
	ai_controller.set_blackboard_key(BB_RANGED_CAN_SHOOT_METHOD, CAN_SHOOT_METHOD_LOSCHECK)
	var/obj/projectile/myproj = initial(casingtype.projectile_type)
	ai_controller.set_blackboard_key(BB_RANGED_PROJECTILE_MOVE_FLAGS, initial(myproj.pass_flags))
