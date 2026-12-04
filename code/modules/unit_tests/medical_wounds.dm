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
	tested_part.close_wound(stitchable[1])
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "Stitching didn't heal the cut")
	TEST_ASSERT(!victim.is_bleeding(), "Still bleeding after stitching")

	tested_part.receive_damage(30, sharpness = SHARP)
	TEST_ASSERT(!length(tested_part.get_stitchable_wounds(suture.stitch_damage)), "Large cut can be stitched")
