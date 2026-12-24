/// Russian trooper subtype
/mob/living/basic/trooper/russian
	name = "Russian Mobster"
	desc = "For the Motherland!"
	icon_state = "russianmelee"
	icon_living = "russianmelee"
	speed = 1.2
	melee_damage = 15
	unsuitable_cold_damage = 1
	unsuitable_heat_damage = 1
	faction = list(FACTION_RUSSIAN)
	attack_verb_continuous = "slashes"
	attack_verb_simple = "slash"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	attack_vis_effect = ATTACK_EFFECT_SLASH
	corpse = /obj/effect/mob_spawn/human/corpse/russian
	loot = list(/obj/item/knife/kitchen)

/mob/living/basic/trooper/russian/ranged
	icon_state = "russianranged"
	icon_living = "russianranged"
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged
	corpse = /obj/effect/mob_spawn/human/corpse/russian/ranged
	loot = list(/obj/item/gun/ballistic/revolver/nagant)
	var/obj/item/ammo_casing/casingtype = /obj/item/ammo_casing/n762
	var/projectilesound = 'sound/weapons/gun/revolver/shot.ogg'

/mob/living/basic/trooper/russian/ranged/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ranged_attacks, casing_type = casingtype, projectile_sound = projectilesound, cooldown_time = 1 SECONDS)
	ai_controller.set_blackboard_key(BB_RANGED_CAN_SHOOT_METHOD, CAN_SHOOT_METHOD_LOSCHECK)
	var/obj/projectile/myproj = initial(casingtype.projectile_type)
	ai_controller.set_blackboard_key(BB_RANGED_PROJECTILE_MOVE_FLAGS, initial(myproj.pass_flags))

/mob/living/basic/trooper/russian/ranged/lootless
	loot = null
