/// Makes sure a base human can get every tier of cut and puncture, that they bleed, and that [/mob/living/proc/fully_heal] removes them
/datum/unit_test/test_human_base/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_CHEST)
	/// Projectiles make punctures, everything else sharp makes cuts
	var/list/damage_sources = list(null, allocate(/obj/projectile))

	var/i = 1
	for(var/list/iter_test_wound_list in list(
		list(/datum/wound/cut/small = 5, /datum/wound/cut/deep = 20, /datum/wound/cut/flesh = 30, /datum/wound/cut/gaping = 55, /datum/wound/cut/gaping_big = 65, /datum/wound/cut/massive = 75),
		list(/datum/wound/puncture/small = 5, /datum/wound/puncture/flesh = 20, /datum/wound/puncture/gaping = 40, /datum/wound/puncture/gaping_big = 55, /datum/wound/puncture/massive = 65),
	))
		for(var/datum/wound/iter_test_wound as anything in iter_test_wound_list)
			TEST_ASSERT(!LAZYLEN(tested_part.wounds), "Patient is somehow wounded before test")
			tested_part.receive_damage(iter_test_wound_list[iter_test_wound], sharpness = SHARP, damage_source = damage_sources[i])
			TEST_ASSERT_EQUAL(LAZYLEN(tested_part.wounds), 1, "Patient doesn't have exactly one wound. Expected: [iter_test_wound]")
			var/datum/wound/actual_wound = tested_part.wounds[1]
			TEST_ASSERT_EQUAL(actual_wound.type, iter_test_wound, "Patient has wound of incorrect severity")
			TEST_ASSERT(victim.is_bleeding(), "[iter_test_wound] isn't bleeding")
			victim.fully_heal(ADMIN_HEAL_ALL)
		i++

/// Makes sure limbs without BIO_BLOODED still get wounds, but don't bleed from them
/datum/unit_test/test_human_bloodless/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_CHEST)
	tested_part.biological_state &= ~BIO_BLOODED

	tested_part.receive_damage(30, sharpness = SHARP)
	TEST_ASSERT_EQUAL(LAZYLEN(tested_part.wounds), 1, "Bloodless limb didn't get a wound")
	TEST_ASSERT(!victim.is_bleeding(), "Bloodless limb is bleeding")

/// Makes sure sutures close small cuts but not large ones
/datum/unit_test/test_suture/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/stack/medical/suture/suture = allocate(/obj/item/stack/medical/suture)
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_CHEST)

	tested_part.receive_damage(10, sharpness = SHARP)
	var/list/stitchable = tested_part.get_stitchable_wounds(suture.stitch_damage)
	TEST_ASSERT_EQUAL(length(stitchable), 1, "Small cut can't be stitched")
	tested_part.heal_wound(stitchable[1])
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Stitching didn't heal the cut")
	TEST_ASSERT(!victim.is_bleeding(), "Still bleeding after stitching")

	tested_part.receive_damage(30, sharpness = SHARP)
	TEST_ASSERT(!length(tested_part.get_stitchable_wounds(suture.stitch_damage)), "Large cut can be stitched")

/// Makes sure big cuts open the limb for surgery without bleeding twice, and that closing the skin closes them
/datum/unit_test/test_wound_incision/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/cautery/cautery = allocate(/obj/item/cautery)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_CHEST)

	tested_part.receive_damage(WOUND_INCISION_CUT_DAMAGE, sharpness = SHARP)
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(tested_part, SURGERY_SKIN_CUT|SURGERY_VESSELS_UNCLAMPED), "Big cut didn't count as an incision")
	var/datum/wound/incision = tested_part.wounds[1]
	TEST_ASSERT_EQUAL(tested_part.get_bleed_rate(), WOUND_BLEED_RATE(incision), "Wound's open vessels bled on top of the wound")
	victim.fully_heal(ADMIN_HEAL_ALL)
	TEST_ASSERT(!tested_part.surgery_state, "Healed wound left surgical states")

	tested_part.receive_damage(WOUND_INCISION_OPEN_DAMAGE, sharpness = SHARP)
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(tested_part, SURGERY_SKIN_OPEN), "Huge cut didn't count as opened skin")
	tested_part.set_dressing(/obj/item/stack/medical/gauze)
	TEST_ASSERT(!tested_part.surgery_state, "Dressed wound left surgical states")
	victim.fully_heal(ADMIN_HEAL_ALL)

	tested_part.receive_damage(WOUND_INCISION_OPEN_DAMAGE, sharpness = SHARP)
	var/datum/surgery_operation/close_skin = GLOB.operations.operations_by_typepath[/datum/surgery_operation/limb/close_skin]
	UNLINT(close_skin.success(tested_part, surgeon, cautery, list()))
	TEST_ASSERT(!victim.is_bleeding(), "Still bleeding after closing the skin")
	TEST_ASSERT(!tested_part.surgery_state, "Closed wound left surgical states")
	victim.fully_heal(ADMIN_HEAL_ALL)

	tested_part.receive_damage(WOUND_INCISION_OPEN_DAMAGE, sharpness = SHARP)
	var/datum/surgery_operation/clamp_bleeders = GLOB.operations.operations_by_typepath[/datum/surgery_operation/limb/clamp_bleeders]
	UNLINT(clamp_bleeders.success(tested_part, surgeon, hemostat, list()))
	TEST_ASSERT(!victim.is_bleeding(), "Clamping didn't stop the wound bleeding")
	tested_part.heal_damage(WOUND_INCISION_OPEN_DAMAGE)
	TEST_ASSERT(LIMB_HAS_SURGERY_STATE(tested_part, SURGERY_SKIN_OPEN), "Healing mid-surgery closed the skin")

/// Makes sure realigning and sealing a puncture stops its bleeding
/datum/unit_test/test_puncture_repair/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/hemostat/hemostat = allocate(/obj/item/hemostat)
	var/obj/item/cautery/cautery = allocate(/obj/item/cautery)
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_CHEST)
	var/datum/surgery_operation/realign = GLOB.operations.operations_by_typepath[/datum/surgery_operation/limb/repair_puncture]
	var/datum/surgery_operation/seal = GLOB.operations.operations_by_typepath[/datum/surgery_operation/limb/seal_veins]

	tested_part.receive_damage(40, sharpness = SHARP, damage_source = allocate(/obj/projectile))
	tested_part.add_surgical_state(SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT)
	TEST_ASSERT(UNLINT(!seal.state_check(tested_part)), "Puncture could be sealed before realigning")
	UNLINT(realign.success(tested_part, surgeon, hemostat, list()))
	TEST_ASSERT(UNLINT(seal.state_check(tested_part)), "Realigned puncture can't be sealed")
	UNLINT(seal.success(tested_part, surgeon, cautery, list()))
	TEST_ASSERT(!victim.is_bleeding(), "Puncture still bleeding after sealing")

/// Makes sure a dressing shows a bandage on the limb until the wound is gone
/datum/unit_test/test_bandage_sprite/Run()
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/bodypart/tested_part = victim.get_bodypart(BODY_ZONE_CHEST)

	tested_part.receive_damage(10, sharpness = SHARP)
	tested_part.set_dressing(/obj/item/stack/medical/gauze)
	TEST_ASSERT(tested_part.bandage_state, "Dressed limb shows no bandage")
	victim.fully_heal(ADMIN_HEAL_ALL)
	TEST_ASSERT(!tested_part.bandage_state, "Healed limb still shows a bandage")
