/// Pirate trooper subtype
/mob/living/basic/trooper/pirate
	name = "Pirate"
	desc = "Does what he wants cause a pirate is free."
	icon_state = "pirate"
	icon_living = "pirate"
	response_help_continuous = "pushes"
	response_help_simple = "push"
	speak_emote = list("yarrs")
	faction = list(FACTION_PIRATE)
	corpse = /obj/effect/mob_spawn/human/corpse/pirate
	mobchatspan = "syndmob"

	/// The amount of money to steal with a melee attack
	var/plunder_credits = 25

/mob/living/basic/trooper/pirate/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/plundering_attacks, plunder_amount = plunder_credits)

/mob/living/basic/trooper/pirate/melee
	name = "Pirate Swashbuckler"
	icon_state = "piratemelee"
	icon_living = "piratemelee"
	melee_damage = 30
	armour_penetration = 35
	attack_verb_continuous = "slashes"
	attack_verb_simple = "slash"
	attack_sound = 'sound/weapons/blade1.ogg'
	attack_vis_effect = ATTACK_EFFECT_SLASH
	light_range = 2
	light_power = 2.5
	light_color = COLOR_SOFT_RED
	loot = list(
		/obj/item/melee/energy/sword/pirate,
	)
	plunder_credits = 50 //they hit hard so they steal more

/mob/living/basic/trooper/pirate/melee/space
	name = "Space Pirate Swashbuckler"
	icon_state = "piratespace"
	icon_living = "piratespace"
	unsuitable_atmos_damage = 0
	minimum_survivable_temperature = 0
	loot = null
	corpse = /obj/effect/mob_spawn/human/corpse/pirate/melee/space

/mob/living/basic/trooper/pirate/melee/space/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_SPACEWALK, INNATE_TRAIT)

/mob/living/basic/trooper/pirate/ranged
	name = "Pirate Gunner"
	icon_state = "pirateranged"
	icon_living = "pirateranged"
	corpse = /obj/effect/mob_spawn/human/corpse/pirate/ranged
	ai_controller = /datum/ai_controller/basic_controller/trooper/ranged
	/// Type of bullet we use
	var/obj/projectile/projectiletype = /obj/projectile/beam/laser
	/// Sound to play when firing weapon
	var/projectilesound = 'sound/weapons/laser.ogg'
	/// number of burst shots
	var/burst_shots = 2
	/// Time between taking shots
	var/ranged_cooldown = 6 SECONDS

/mob/living/basic/trooper/pirate/ranged/Initialize(mapload)
	. = ..()
	AddComponent(\
		/datum/component/ranged_attacks,\
		projectile_type = projectiletype,\
		projectile_sound = projectilesound,\
		cooldown_time = ranged_cooldown,\
		burst_shots = burst_shots,\
	)
	ai_controller.set_blackboard_key(BB_RANGED_CAN_SHOOT_METHOD, CAN_SHOOT_METHOD_LOSCHECK)
	ai_controller.set_blackboard_key(BB_RANGED_PROJECTILE_MOVE_FLAGS, initial(projectiletype.pass_flags))

/mob/living/basic/trooper/pirate/ranged/space
	name = "Space Pirate Gunner"
	icon_state = "piratespaceranged"
	icon_living = "piratespaceranged"
	unsuitable_atmos_damage = 0
	minimum_survivable_temperature = 0
	corpse = /obj/effect/mob_spawn/human/corpse/pirate/ranged/space

/mob/living/basic/trooper/pirate/ranged/space/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_SPACEWALK, INNATE_TRAIT)
