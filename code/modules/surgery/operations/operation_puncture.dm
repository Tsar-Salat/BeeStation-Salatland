/datum/surgery_operation/limb/repair_puncture
	name = "realign blood vessels"
	desc = "Realign a patient's torn blood vessels to prepare for sealing."
	required_bodytype = ~BODYTYPE_ROBOTIC
	implements = list(
		TOOL_HEMOSTAT = 1,
		TOOL_SCALPEL = 1.15,
		TOOL_WIRECUTTER = 2.5,
	)
	time = 3 SECONDS
	preop_sound = 'sound/surgery/hemostat1.ogg'
	operation_flags = OPERATION_AFFECTS_MOOD | OPERATION_PRIORITY_NEXT_STEP | OPERATION_NO_PATIENT_REQUIRED
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT

/datum/surgery_operation/limb/repair_puncture/get_default_radial_image()
	return image(/obj/item/hemostat)

/datum/surgery_operation/limb/repair_puncture/all_required_strings()
	return list("the limb must have an unoperated puncture wound") + ..()

/datum/surgery_operation/limb/repair_puncture/state_check(obj/item/bodypart/limb)
	return !isnull(limb.get_open_puncture(realigned = FALSE))

/datum/surgery_operation/limb/repair_puncture/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to realign the torn blood vessels in [FORMAT_LIMB_OWNER(limb)]..."),
		span_notice("[surgeon] begins to realign the torn blood vessels in [FORMAT_LIMB_OWNER(limb)] with [tool]."),
		span_notice("[surgeon] begins to realign the torn blood vessels in [FORMAT_LIMB_OWNER(limb)]."),
	)
	display_pain(limb.owner, "You feel a horrible stabbing pain in your [limb.plaintext_zone]!")

/datum/surgery_operation/limb/repair_puncture/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/datum/wound/puncture/puncture = limb.get_open_puncture(realigned = FALSE)
	puncture?.realigned = TRUE
	display_results(
		surgeon,
		limb.owner,
		span_notice("You successfully realign the blood vessels in [FORMAT_LIMB_OWNER(limb)]."),
		span_notice("[surgeon] successfully realigns the blood vessels in [FORMAT_LIMB_OWNER(limb)] with [tool]!"),
		span_notice("[surgeon] successfully realigns the blood vessels in [FORMAT_LIMB_OWNER(limb)]!"),
	)

/datum/surgery_operation/limb/repair_puncture/on_failure(obj/item/bodypart/limb, mob/living/surgeon, tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You jerk apart some of the blood vessels in [FORMAT_LIMB_OWNER(limb)]."),
		span_notice("[surgeon] jerks apart some of the blood vessels in [FORMAT_LIMB_OWNER(limb)] with [tool]!"),
		span_notice("[surgeon] jerks apart some of the blood vessels in [FORMAT_LIMB_OWNER(limb)]."),
	)
	limb.receive_damage(rand(4, 8), sharpness = SHARP, damage_source = tool)

/datum/surgery_operation/limb/seal_veins
	name = "seal blood vessels"
	desc = "Seal a patient's now-realigned blood vessels."
	required_bodytype = ~BODYTYPE_ROBOTIC
	implements = list(
		TOOL_CAUTERY = 1,
		/obj/item/gun/energy/laser = 1.12,
		TOOL_WELDER = 1.5,
		/obj/item = 3.33,
	)
	time = 3.2 SECONDS
	preop_sound = 'sound/surgery/cautery1.ogg'
	success_sound = 'sound/surgery/cautery2.ogg'
	operation_flags = OPERATION_AFFECTS_MOOD | OPERATION_PRIORITY_NEXT_STEP | OPERATION_NO_PATIENT_REQUIRED
	all_surgery_states_required = SURGERY_SKIN_OPEN|SURGERY_ORGANS_CUT

/datum/surgery_operation/limb/seal_veins/get_default_radial_image()
	return image(/obj/item/cautery)

/datum/surgery_operation/limb/seal_veins/get_any_tool()
	return "Any heat source"

/datum/surgery_operation/limb/seal_veins/all_required_strings()
	return list("the limb must have an operated puncture wound") + ..()

/datum/surgery_operation/limb/seal_veins/tool_check(obj/item/tool)
	if(istype(tool, /obj/item/gun/energy/laser))
		var/obj/item/gun/energy/laser/lasergun = tool
		return lasergun.cell?.charge > 0

	return tool.get_temperature() >= FIRE_MINIMUM_TEMPERATURE_TO_EXIST

/datum/surgery_operation/limb/seal_veins/state_check(obj/item/bodypart/limb)
	return !isnull(limb.get_open_puncture(realigned = TRUE))

/datum/surgery_operation/limb/seal_veins/on_preop(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	display_results(
		surgeon,
		limb.owner,
		span_notice("You begin to seal the realigned blood vessels in [FORMAT_LIMB_OWNER(limb)]..."),
		span_notice("[surgeon] begins to seal the realigned blood vessels in [FORMAT_LIMB_OWNER(limb)] with [tool]."),
		span_notice("[surgeon] begins to seal the realigned blood vessels in [FORMAT_LIMB_OWNER(limb)]."),
	)
	display_pain(limb.owner, "You feel a burning sensation in your [limb.plaintext_zone]!")

/datum/surgery_operation/limb/seal_veins/on_success(obj/item/bodypart/limb, mob/living/surgeon, obj/item/tool, list/operation_args)
	var/datum/wound/puncture/puncture = limb.get_open_puncture(realigned = TRUE)
	if(puncture)
		puncture.realigned = FALSE
		puncture.close()
		limb.update_wounds()
	display_results(
		surgeon,
		limb.owner,
		span_notice("You successfully seal the ruptured blood vessels in [FORMAT_LIMB_OWNER(limb)]."),
		span_notice("[surgeon] successfully seals the ruptured blood vessels in [FORMAT_LIMB_OWNER(limb)] with [tool]!"),
		span_notice("[surgeon] successfully seals the ruptured blood vessels in [FORMAT_LIMB_OWNER(limb)]!"),
	)
