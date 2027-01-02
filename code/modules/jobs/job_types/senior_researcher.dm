/datum/job/senior_researcher
	title = JOB_NAME_SENIORRESEARCHER
	description = "Direct research projects, coordinate the labs, and mentor junior scientists. A trusted veteran of Science, one step below the Research Director."
	department_for_prefs = DEPARTMENT_NAME_SCIENCE
	department_head = list(JOB_NAME_RESEARCHDIRECTOR)
	supervisors = "the research director"
	faction = FACTION_STATION
	selection_color = "#ffeeff"
	// Fixed, limited seniority slot, gated by department tenure.
	total_positions = 1
	minimal_player_age = 7
	exp_requirements = 600
	exp_required_type = EXP_TYPE_SCIENCE
	exp_granted_type = EXP_TYPE_SCIENCE

	outfit = /datum/outfit/job/scientist/senior

	// Scientist access plus a modest senior extra (robotics cross-training). Not head access.
	base_access = list(ACCESS_TOX, ACCESS_TOX_STORAGE, ACCESS_RESEARCH, ACCESS_XENOBIOLOGY, ACCESS_MECH_SCIENCE,
						ACCESS_MINERAL_STOREROOM, ACCESS_AUX_BASE, ACCESS_EXPLORATION, ACCESS_ROBOTICS)

	departments_list = list(
		/datum/department_group/science,
		)
	bank_account_department = ACCOUNT_SCI_BITFLAG
	payment_per_department = list(ACCOUNT_SCI_ID = PAYCHECK_MEDIUM)

	display_order = JOB_DISPLAY_ORDER_SENIOR_RESEARCHER

	job_flags = STATION_JOB_FLAGS & ~JOB_CAN_BE_INTERN
	rpg_title = "Grand Thaumaturgist"

	species_outfits = list(
		SPECIES_PLASMAMAN = /datum/outfit/plasmaman/science
	)
	biohazard = 35

	manuscript_jobs = list(
		JOB_NAME_SENIORRESEARCHER,
		JOB_NAME_SCIENTIST
	)

/datum/job/senior_researcher/get_access()
	. = ..()
	if (SSjob.initial_players_to_assign < COMMAND_POPULATION_MINIMUM)
		. |= ACCESS_RD
		. |= ACCESS_RD_SERVER

/datum/outfit/job/scientist/senior
	name = JOB_NAME_SENIORRESEARCHER
	jobtype = /datum/job/senior_researcher

	id = /obj/item/card/id/job/senior_researcher
