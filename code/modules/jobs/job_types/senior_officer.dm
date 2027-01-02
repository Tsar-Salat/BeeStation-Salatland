/datum/job/senior_officer
	title = JOB_NAME_SENIOROFFICER
	description = "Lead patrols, coordinate junior officers on the ground, and enforce Space Law. A trusted veteran of Security, one step below the Warden and Head of Security. Unlike a Security Officer, you are not tied to a single department."
	department_for_prefs = DEPARTMENT_NAME_SECURITY
	auto_deadmin_role_flags = DEADMIN_POSITION_SECURITY
	department_head = list(JOB_NAME_HEADOFSECURITY)
	supervisors = "the head of security"
	faction = FACTION_STATION
	selection_color = "#ffeeee"
	// Fixed, limited seniority slot, gated by department tenure.
	total_positions = 1
	minimal_player_age = 7
	exp_requirements = 600
	exp_required_type = EXP_TYPE_SECURITY
	exp_granted_type = EXP_TYPE_SECURITY

	outfit = /datum/outfit/job/security_officer/senior

	// Security Officer access plus a modest senior extra (morgue, for investigations). Not head access.
	base_access = list(ACCESS_SECURITY, ACCESS_SEC_DOORS, ACCESS_SEC_RECORDS, ACCESS_BRIG, ACCESS_COURT, ACCESS_WEAPONS,
					ACCESS_MECH_SECURITY, ACCESS_MINERAL_STOREROOM, ACCESS_MORGUE)

	departments_list = list(
		/datum/department_group/security,
		)
	bank_account_department = ACCOUNT_SEC_BITFLAG
	payment_per_department = list(ACCOUNT_SEC_ID = PAYCHECK_HARD)
	mind_traits = list(TRAIT_LAW_ENFORCEMENT_METABOLISM, TRAIT_SECURITY)

	display_order = JOB_DISPLAY_ORDER_SENIOR_OFFICER

	job_flags = STATION_JOB_FLAGS & ~JOB_CAN_BE_INTERN
	rpg_title = "Captain of the Guard"

	species_outfits = list(
		SPECIES_PLASMAMAN = /datum/outfit/plasmaman/security_officer
	)
	biohazard = 25

	manuscript_jobs = list(
		JOB_NAME_SENIOROFFICER,
		JOB_NAME_SECURITYOFFICER
	)

/datum/job/senior_officer/get_access()
	. = ..()
	if(check_config_for_sec_maint())
		. |= ACCESS_MAINT_TUNNELS
	if (SSjob.initial_players_to_assign < LOWPOP_JOB_LIMIT)
		. |= ACCESS_MAINT_TUNNELS
	if (SSjob.is_job_empty(JOB_NAME_WARDEN) && SSjob.is_job_empty(JOB_NAME_HEADOFSECURITY) && SSjob.initial_players_to_assign < COMMAND_POPULATION_MINIMUM)
		. |= ACCESS_HOS

/datum/outfit/job/security_officer/senior
	name = JOB_NAME_SENIOROFFICER
	jobtype = /datum/job/senior_officer

	id = /obj/item/card/id/job/senior_officer
	glasses = /obj/item/clothing/glasses/hud/security
