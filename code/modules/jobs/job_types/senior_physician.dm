/datum/job/senior_physician
	title = JOB_NAME_SENIORPHYSICIAN
	description = "Lead the treatment of patients, oversee surgeries, and mentor junior doctors. A trusted veteran of Medical, one step below the Chief Medical Officer."
	department_for_prefs = DEPARTMENT_NAME_MEDICAL
	department_head = list(JOB_NAME_CHIEFMEDICALOFFICER)
	supervisors = "the chief medical officer"
	faction = FACTION_STATION
	selection_color = "#d4ebf2"
	// Fixed, limited seniority slot, gated by department tenure.
	total_positions = 1
	minimal_player_age = 7
	exp_requirements = 600
	exp_required_type = EXP_TYPE_MEDICAL
	exp_granted_type = EXP_TYPE_MEDICAL

	outfit = /datum/outfit/job/medical_doctor/senior

	// Medical Doctor access plus a modest senior extra (genetics). Not head access.
	base_access = list(ACCESS_MEDICAL, ACCESS_MORGUE, ACCESS_SURGERY, ACCESS_CLONING, ACCESS_MECH_MEDICAL,
						ACCESS_MINERAL_STOREROOM, ACCESS_MAINT_TUNNELS, ACCESS_VIROLOGY, ACCESS_GENETICS)

	departments_list = list(
		/datum/department_group/medical,
		)
	bank_account_department = ACCOUNT_MED_BITFLAG
	payment_per_department = list(ACCOUNT_MED_ID = PAYCHECK_MEDIUM)
	mind_traits = list(TRAIT_MEDICAL_METABOLISM)

	display_order = JOB_DISPLAY_ORDER_SENIOR_PHYSICIAN

	job_flags = STATION_JOB_FLAGS & ~JOB_CAN_BE_INTERN
	rpg_title = "High Cleric"

	species_outfits = list(
		SPECIES_PLASMAMAN = /datum/outfit/plasmaman/medical
	)
	biohazard = 40

	manuscript_jobs = list(
		JOB_NAME_SENIORPHYSICIAN,
		JOB_NAME_MEDICALDOCTOR,
		JOB_NAME_CHEMIST
	)

/datum/job/senior_physician/get_access()
	. = ..()
	if (SSjob.initial_players_to_assign < COMMAND_POPULATION_MINIMUM)
		. |= ACCESS_CMO

/datum/outfit/job/medical_doctor/senior
	name = JOB_NAME_SENIORPHYSICIAN
	jobtype = /datum/job/senior_physician

	id = /obj/item/card/id/job/senior_physician
	glasses = /obj/item/clothing/glasses/hud/health
