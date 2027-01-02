/datum/job/senior_engineer
	title = JOB_NAME_SENIORENGINEER
	// DRAFT DESCRIPTION - functional, written to encode the role's design. Rewrite in Emberline's
	// voice (see docs/lore/emberline-reactorworks.md): an executive, not an administrator. Carries the
	// same kit as the engineers below - leads by coordinating and unblocking them, not by outranking
	// them - is accountable for the department's output, and runs Engineering when there is no CE.
	description = "Coordinate the engineering team and turn the Chief Engineer's priorities into assigned work. You carry the same access and gear as the engineers under you: your job is to direct and unblock them, not to outrank them. Run Engineering yourself when there is no Chief Engineer."
	department_for_prefs = DEPARTMENT_NAME_ENGINEERING
	department_head = list(JOB_NAME_CHIEFENGINEER)
	supervisors = "the chief engineer"
	faction = FACTION_STATION
	total_positions = 1
	selection_color = "#fff0b3"
	// Requires accumulated Engineering tenure, not just crew time - you rank up by doing the work.
	// Station Engineer and Atmos Tech both grant EXP_TYPE_ENGINEERING, so this is the rung above them.
	exp_requirements = 300
	exp_required_type = EXP_TYPE_ENGINEERING
	exp_required_type_department = EXP_TYPE_ENGINEERING
	exp_granted_type = EXP_TYPE_ENGINEERING
	// Deliberately NO min_pop: this role exists precisely for the shifts where the Chief Engineer
	// does not spawn. It must be available exactly when the head is absent.

	outfit = /datum/outfit/job/senior_engineer

	// Deliberately identical to a Station Engineer's access. The Senior is NOT a more-capable engineer
	// - the difference is the role, not the kit; handing them more access is the "Engineer+" trap.
	// Extra breadth (atmospherics, EVA, CE controls) arrives only via the acting-head grant below, and
	// only when there is genuinely no Chief Engineer to hold it.
	base_access = list(ACCESS_ENGINE, ACCESS_ENGINE_EQUIP, ACCESS_TECH_STORAGE, ACCESS_MAINT_TUNNELS, ACCESS_MECH_ENGINE,
						ACCESS_EXTERNAL_AIRLOCKS, ACCESS_CONSTRUCTION, ACCESS_TCOMSAT, ACCESS_MINERAL_STOREROOM, ACCESS_AUX_BASE)

	departments_list = list(
		/datum/department_group/engineering,
		)
	bank_account_department = ACCOUNT_ENG_BITFLAG
	payment_per_department = list(ACCOUNT_ENG_ID = PAYCHECK_HARD)

	display_order = JOB_DISPLAY_ORDER_SENIOR_ENGINEER

	job_flags = STATION_JOB_FLAGS

	rpg_title = "Elder Crystallomancer"

	species_outfits = list(
		SPECIES_PLASMAMAN = /datum/outfit/plasmaman/engineering
	)

	lightup_areas = list(/area/station/engineering/atmos)

/datum/job/senior_engineer/get_access()
	. = ..()
	// Stand in for the head: when no Chief Engineer is present at low population, the Senior Engineer
	// assumes the CE's access and, with it, responsibility for the department.
	LOWPOP_GRANT_ACCESS(JOB_NAME_CHIEFENGINEER, ACCESS_CE)

/datum/outfit/job/senior_engineer
	name = JOB_NAME_SENIORENGINEER
	jobtype = /datum/job/senior_engineer

	id = /obj/item/card/id/job/senior_engineer
	belt = /obj/item/storage/belt/utility/full/engi
	l_pocket = /obj/item/modular_computer/tablet/pda/preset/station_engineer
	ears = /obj/item/radio/headset/headset_eng
	uniform = /obj/item/clothing/under/rank/engineering/engineer
	shoes = /obj/item/clothing/shoes/workboots
	head = /obj/item/clothing/head/utility/hardhat
	r_pocket = /obj/item/t_scanner

	backpack = /obj/item/storage/backpack/industrial
	satchel = /obj/item/storage/backpack/satchel/eng
	duffelbag = /obj/item/storage/backpack/duffelbag/engineering
	messenger = /obj/item/storage/backpack/messenger/eng

	box = /obj/item/storage/box/survival/engineer
	pda_slot = ITEM_SLOT_LPOCKET
