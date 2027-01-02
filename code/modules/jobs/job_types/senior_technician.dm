/datum/job/senior_technician
	title = JOB_NAME_SENIORTECHNICIAN
	description = "Coordinate the cargo bay, manage supply lines, and mentor junior technicians. A trusted veteran of Supply, one step below the Quartermaster."
	department_for_prefs = DEPARTMENT_NAME_CARGO
	department_head_for_prefs = JOB_NAME_QUARTERMASTER
	department_head = list(JOB_NAME_QUARTERMASTER, JOB_NAME_HEADOFPERSONNEL)
	supervisors = "the quartermaster and the head of personnel"
	faction = FACTION_STATION
	selection_color = "#dcba97"
	// Fixed, limited seniority slot, gated by department tenure.
	total_positions = 1
	minimal_player_age = 7
	exp_requirements = 600
	exp_required_type = EXP_TYPE_SUPPLY
	exp_granted_type = EXP_TYPE_SUPPLY

	outfit = /datum/outfit/job/cargo_technician/senior

	// Cargo Technician access plus a modest senior extra (mining). Not head access.
	base_access = list(ACCESS_MAINT_TUNNELS, ACCESS_CARGO, ACCESS_MAILSORTING, ACCESS_MINERAL_STOREROOM, ACCESS_MINING)
	extra_access = list(ACCESS_QM, ACCESS_MINING_STATION, ACCESS_MECH_MINING, ACCESS_GATEWAY)

	departments_list = list(
		/datum/department_group/cargo,
		)
	bank_account_department = ACCOUNT_CAR_BITFLAG
	payment_per_department = list(ACCOUNT_CAR_ID = PAYCHECK_EASY)

	display_order = JOB_DISPLAY_ORDER_SENIOR_TECHNICIAN

	job_flags = STATION_JOB_FLAGS & ~JOB_CAN_BE_INTERN
	rpg_title = "Master Merchantman"

	species_outfits = list(
		SPECIES_PLASMAMAN = /datum/outfit/plasmaman/cargo_technician
	)
	biohazard = 25

/datum/job/senior_technician/get_access()
	. = ..()
	if (SSjob.initial_players_to_assign < COMMAND_POPULATION_MINIMUM)
		. |= ACCESS_QM

/datum/outfit/job/cargo_technician/senior
	name = JOB_NAME_SENIORTECHNICIAN
	jobtype = /datum/job/senior_technician

	id = /obj/item/card/id/job/senior_technician
