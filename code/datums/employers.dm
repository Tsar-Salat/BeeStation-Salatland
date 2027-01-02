/*
 * Employer / Rank layer
 *
 * A codebase-native adaptation of the SEV Torch's Branch/Rank overlay to our corporate lore.
 * On the Torch, "Branch" answers "which military service do I belong to?" (Fleet, Expeditionary
 * Corps, Civilian). Here, "Employer" answers "which company runs my department?" (Nanotrasen,
 * Auri Private Security, Acrux Medical, ...) - a mapping the station lore already assigns per
 * department.
 *
 * Design (see also the honorific system on /obj/item/card/id):
 *  - The EMPLOYER is a fixed identity carried by a job's ID card, exactly like honorifics already
 *    are. It is DISPLAYED on the ID / manifest / records but grants NO authority: chain of command
 *    stays a job/head_position property. Rank is identity + flavor, never a permission source.
 *  - An employer OWNS an ordered rank ladder. A job card lists which rungs it may use
 *    (allowed_ranks); the player then chooses one of those honorifics via the existing CtrlClick
 *    menu on their ID.
 *  - "No rank" is modeled as a rank with a null honorific (independent civilians), so a single
 *    render path handles everyone.
 *
 * Employers are cheap singletons resolved lazily from their typepath - a card stores the typepath
 * in its `employer` var and get_employer() hands back the shared instance.
 */

/// Lazy singleton cache of employer datums, keyed by typepath.
GLOBAL_LIST_EMPTY(employer_singletons)

/**
 * Returns the singleton instance for an employer, instantiating it on first use.
 *
 * Accepts either a /datum/employer typepath (the usual case - what a card stores) or an already
 * resolved instance (returned as-is). Returns null for null.
 */
/proc/get_employer(datum/employer/employer_type)
	if(isnull(employer_type))
		return null
	if(!ispath(employer_type, /datum/employer))
		return employer_type // already an instance
	. = GLOB.employer_singletons[employer_type]
	if(!.)
		. = new employer_type()
		GLOB.employer_singletons[employer_type] = .

/datum/employer
	/// Full company name, shown on the ID readout and crew records. e.g. "Acrux Medical Technologies".
	var/name = "Independent"
	/// Short tag for the crew manifest / name badge. Defaults to `name`. e.g. "Acrux".
	var/short_name
	/// Flavor color for manifest / records display.
	var/color = "#ffffff"
	/**
	 * The rank ladder this employer owns, listed junior -> senior. May be given as a list of
	 * /datum/employer_rank typepaths (resolved to instances in New()) or instances. A rank with a
	 * null honorific confers no prefix.
	 */
	var/list/datum/employer_rank/ranks = list()

/datum/employer/New()
	. = ..()
	if(isnull(short_name))
		short_name = name
	var/list/resolved = list()
	for(var/datum/employer_rank/rank_entry as anything in ranks)
		resolved += ispath(rank_entry) ? new rank_entry() : rank_entry
	ranks = resolved

/**
 * Returns the flat list of honorific strings this employer offers.
 *
 * * allowed_rank_names - if provided, only ranks whose `name` is in this list are included (a job's
 *   allowed rungs). If null, every rung is offered. Ranks with no honorific (civilians) are skipped.
 */
/datum/employer/proc/get_honorifics(list/allowed_rank_names)
	. = list()
	for(var/datum/employer_rank/rank as anything in ranks)
		if(allowed_rank_names && !(rank.name in allowed_rank_names))
			continue
		if(!rank.honorific)
			continue
		. += rank.honorific // += flattens a list of aliases or appends a lone string

/**
 * Returns the union of honorific positions allowed by this employer's (allowed) ranks, as a
 * HONORIFIC_POSITION_* bitfield. Ranks with no honorific are skipped.
 */
/datum/employer/proc/get_honorific_positions(list/allowed_rank_names)
	. = NONE
	for(var/datum/employer_rank/rank as anything in ranks)
		if(allowed_rank_names && !(rank.name in allowed_rank_names))
			continue
		if(!rank.honorific)
			continue
		. |= rank.positions

/datum/employer_rank
	/// Spoken / records form of the rank. e.g. "Physician".
	var/name = "Employee"
	/**
	 * The honorific prefix(es) offered for this rank, inserted into the display name. A single
	 * string ("Dr.") or a list of interchangeable options (list("Doctor", "Dr.")). Null/empty means
	 * no prefix - this is how independent civilians are modeled.
	 */
	var/honorific
	/// Which HONORIFIC_POSITION_* placements this honorific may use.
	var/positions = HONORIFIC_POSITION_FIRST | HONORIFIC_POSITION_LAST | HONORIFIC_POSITION_FIRST_FULL | HONORIFIC_POSITION_NONE
	/// Ladder order, low = junior. Reserved for a future playtime-gated default rank.
	var/seniority = 0

// =====================================================================================
//  Employers
//  Company names follow the station lore. The two the lore leaves unnamed (the Engineering
//  contractor and the Supply shipping company) use placeholder names - rename to taste.
// =====================================================================================

// -------------------------------------------------------------------------------------
//  NANOTRASEN - the parent corp and the station's sovereign. Two rank cultures under one flag:
//  a civilian RESEARCH track (Science) and a naval COMMAND track (the Captain's corporate
//  commission, flowing up into CentCom's flag officers). Science jobs pick research rungs;
//  Command jobs pick command rungs. Authority still comes from the job, never the rank.
// -------------------------------------------------------------------------------------
/datum/employer/nanotrasen
	name = "Nanotrasen"
	short_name = "NT"
	color = "#6a9fd8"
	ranks = list(
		// Research track (Science)
		/datum/employer_rank/nanotrasen/researcher,
		/datum/employer_rank/nanotrasen/explorer,
		/datum/employer_rank/nanotrasen/senior_researcher,
		/datum/employer_rank/nanotrasen/research_director,
		// Command track (naval commission)
		/datum/employer_rank/nanotrasen/lieutenant_commander,
		/datum/employer_rank/nanotrasen/commander,
		/datum/employer_rank/nanotrasen/captain,
	)

/datum/employer_rank/nanotrasen/researcher
	name = "Researcher"
	honorific = "Researcher"
	seniority = 20

/datum/employer_rank/nanotrasen/explorer // parallel field-science role, for exploration crew
	name = "Explorer"
	honorific = "Explorer"
	seniority = 25

/datum/employer_rank/nanotrasen/senior_researcher
	name = "Senior Researcher"
	honorific = list("Senior Researcher", "Sr. Researcher")
	seniority = 30

/datum/employer_rank/nanotrasen/research_director // science head - civilian, not a command officer
	name = "Research Director"
	honorific = list("Research Director", "Director", "Dir.")
	seniority = 40

/datum/employer_rank/nanotrasen/lieutenant_commander
	name = "Lieutenant Commander"
	honorific = list("Lieutenant Commander", "Lt. Cdr.")
	seniority = 55

/datum/employer_rank/nanotrasen/commander
	name = "Commander"
	honorific = list("Commander", "Cdr.")
	seniority = 60

/datum/employer_rank/nanotrasen/captain
	name = "Captain"
	honorific = list("Captain", "Capt.", "Cpt.")
	seniority = 70

// -------------------------------------------------------------------------------------
//  AURI PRIVATE SECURITY - Nanotrasen's spun-off security subsidiary. Paramilitary ladder.
// -------------------------------------------------------------------------------------
/datum/employer/auri
	name = "Auri Private Security"
	short_name = "Auri"
	color = "#c34a4a"
	ranks = list(
		/datum/employer_rank/auri/officer,
		/datum/employer_rank/auri/detective,
		/datum/employer_rank/auri/corporal,
		/datum/employer_rank/auri/sergeant,
		/datum/employer_rank/auri/lieutenant,
		/datum/employer_rank/auri/chief_officer,
	)

/datum/employer_rank/auri/officer
	name = "Officer"
	honorific = list("Officer", "Watchman")
	seniority = 20

/datum/employer_rank/auri/detective // parallel investigative role, not a line rung
	name = "Detective"
	honorific = list("Detective", "Investigator")
	seniority = 25

/datum/employer_rank/auri/corporal
	name = "Corporal"
	honorific = list("Corporal", "Cpl.")
	seniority = 30

/datum/employer_rank/auri/sergeant
	name = "Sergeant"
	honorific = list("Sergeant", "Sgt.")
	seniority = 40

/datum/employer_rank/auri/lieutenant
	name = "Lieutenant"
	honorific = list("Lieutenant", "Lt.")
	seniority = 50

/datum/employer_rank/auri/chief_officer
	name = "Chief Officer"
	honorific = list("Chief Officer", "Chief")
	seniority = 60

// -------------------------------------------------------------------------------------
//  ACRUX MEDICAL TECHNOLOGIES - private medical contractor. Clinical / academic titles.
// -------------------------------------------------------------------------------------
/datum/employer/acrux
	name = "Acrux Medical Technologies"
	short_name = "Acrux"
	color = "#4aa3c3"
	ranks = list(
		/datum/employer_rank/acrux/medtech,
		/datum/employer_rank/acrux/nurse,
		/datum/employer_rank/acrux/doctor,
		/datum/employer_rank/acrux/physician,
		/datum/employer_rank/acrux/consultant,
		/datum/employer_rank/acrux/chief_physician,
	)

/datum/employer_rank/acrux/medtech
	name = "Medical Technician"
	honorific = list("EMT", "Med-Tech")
	seniority = 20

/datum/employer_rank/acrux/nurse
	name = "Nurse"
	honorific = "Nurse"
	seniority = 30

/datum/employer_rank/acrux/doctor
	name = "Doctor"
	honorific = list("Doctor", "Dr.")
	seniority = 40

/datum/employer_rank/acrux/physician
	name = "Physician"
	honorific = "Physician"
	seniority = 50

/datum/employer_rank/acrux/consultant
	name = "Consultant"
	honorific = list(", MD.", ", PhD.") // suffix-only: "Jane Doe, MD."
	positions = HONORIFIC_POSITION_LAST_FULL | HONORIFIC_POSITION_NONE
	seniority = 60

/datum/employer_rank/acrux/chief_physician
	name = "Chief Physician"
	honorific = list("Chief Physician", "Doctor", "Dr.")
	seniority = 70

// -------------------------------------------------------------------------------------
//  EMBERLINE REACTORWORKS - the small, local contractor trained in the station's bespoke
//  reactor/thruster maintenance. The blue-collar counterpart to Auri's PMC, not a megacorp.
// -------------------------------------------------------------------------------------
/datum/employer/emberline
	name = "Emberline Reactorworks"
	short_name = "Emberline"
	color = "#d8a94a"
	ranks = list(
		/datum/employer_rank/emberline/technician,
		/datum/employer_rank/emberline/engineer,
		/datum/employer_rank/emberline/senior_engineer,
		/datum/employer_rank/emberline/foreman,
		/datum/employer_rank/emberline/chief_engineer,
	)

/datum/employer_rank/emberline/technician
	name = "Technician"
	honorific = "Technician"
	seniority = 20

/datum/employer_rank/emberline/engineer
	name = "Engineer"
	honorific = "Engineer"
	seniority = 30

/datum/employer_rank/emberline/senior_engineer
	name = "Senior Engineer"
	honorific = list("Senior Engineer", "Sr. Engineer")
	seniority = 40

/datum/employer_rank/emberline/foreman
	name = "Foreman"
	honorific = "Foreman"
	seniority = 50

/datum/employer_rank/emberline/chief_engineer
	name = "Chief Engineer"
	honorific = "Chief Engineer" // bare "Chief" is left to Auri's Chief Officer, to keep the two distinct
	seniority = 60

// -------------------------------------------------------------------------------------
//  AURI ORBITAL FREIGHT - the Auri-system shipping monopoly running station supply. Same Auri
//  hub as Auri Private Security, but a separate company with its own branding.
// -------------------------------------------------------------------------------------
/datum/employer/auri_freight
	name = "Auri Orbital Freight"
	short_name = "Auri Freight"
	color = "#b08850"
	ranks = list(
		/datum/employer_rank/auri_freight/courier,
		/datum/employer_rank/auri_freight/prospector,
		/datum/employer_rank/auri_freight/logistician,
		/datum/employer_rank/auri_freight/loadmaster,
		/datum/employer_rank/auri_freight/superintendent,
	)

/datum/employer_rank/auri_freight/courier
	name = "Courier"
	honorific = "Courier"
	seniority = 20

/datum/employer_rank/auri_freight/prospector // parallel field role for miners, not a line rung
	name = "Prospector"
	honorific = "Prospector"
	seniority = 25

/datum/employer_rank/auri_freight/logistician
	name = "Logistician"
	honorific = "Logistician"
	seniority = 30

/datum/employer_rank/auri_freight/loadmaster
	name = "Loadmaster"
	honorific = "Loadmaster"
	seniority = 40

/datum/employer_rank/auri_freight/superintendent
	name = "Superintendent"
	honorific = list("Superintendent", "Super.")
	seniority = 50

// -------------------------------------------------------------------------------------
//  INDEPENDENT - Service civilians renting station space. No corporate rank; the "civilian"
//  branch. Its one rank has a null honorific, so holders show no prefix. Provided mainly so a
//  Service ID can still display an employer line; Service cards may keep their own flavor
//  honorifics (Chef, Reverend, ...) inline instead of drawing from this ladder.
// -------------------------------------------------------------------------------------
/datum/employer/independent
	name = "Independent"
	short_name = "Indep."
	color = "#9aa0a6"
	ranks = list(/datum/employer_rank/independent/civilian)

/datum/employer_rank/independent/civilian
	name = "Civilian"
	honorific = null // no prefix
	seniority = 0

// -------------------------------------------------------------------------------------
//  NANOTRASEN CENTRAL COMMAND - the off-station HQ and its forces. A mixed outfit: civilian
//  oversight (Interns, Officials sent to inspect the station), a MARINE / spec-ops field force
//  (ERT, Death Squad - where the station's own Command track is NAVAL, these are the boots on
//  the ground), and the flag command above them. A card's rank follows its access tier.
// -------------------------------------------------------------------------------------
/datum/employer/centcom
	name = "Nanotrasen Central Command"
	short_name = "CentCom"
	color = "#00b894"
	ranks = list(
		// Civilian / oversight
		/datum/employer_rank/centcom/intern,
		/datum/employer_rank/centcom/official,
		// Marine / spec-ops field force
		/datum/employer_rank/centcom/corpsman,
		/datum/employer_rank/centcom/sapper,
		/datum/employer_rank/centcom/sergeant,
		/datum/employer_rank/centcom/major,
		/datum/employer_rank/centcom/colonel,
		/datum/employer_rank/centcom/commando,
		// Flag command
		/datum/employer_rank/centcom/admiral,
	)

/datum/employer_rank/centcom/intern // CentCom Intern - the base card's default, inherited by interns
	name = "Intern"
	honorific = "Intern"
	seniority = 10

/datum/employer_rank/centcom/official // civilian oversight sent to inspect the station
	name = "Official"
	honorific = list("Official", "Inspector")
	seniority = 50

/datum/employer_rank/centcom/corpsman // marine field medic - ERT Medical
	name = "Corpsman"
	honorific = "Corpsman"
	seniority = 20

/datum/employer_rank/centcom/sapper // combat engineer - ERT Engineer
	name = "Sapper"
	honorific = "Sapper"
	seniority = 20

/datum/employer_rank/centcom/sergeant // rifleman NCO - ERT Security (AA access)
	name = "Sergeant"
	honorific = list("Sergeant", "Sgt.")
	seniority = 30

/datum/employer_rank/centcom/major // response-team commander - ERT Commander (AA + ERT access)
	name = "Major"
	honorific = list("Major", "Maj.")
	seniority = 50

/datum/employer_rank/centcom/colonel // full station + CentCom access - the operational commander
	name = "Colonel"
	honorific = list("Colonel", "Col.")
	seniority = 60

/datum/employer_rank/centcom/commando // black-ops raider - Death Squad. Distinct from the Syndicate's "Operative".
	name = "Commando"
	honorific = "Commando"
	seniority = 65

/datum/employer_rank/centcom/admiral // CentCom flag command - naval brass above a station Captain
	name = "Admiral"
	honorific = list("Admiral", "Adm.")
	seniority = 75

// -------------------------------------------------------------------------------------
//  THE SYNDICATE - Nanotrasen's shadowy rivals. This tags the OVERT spawns (nuclear operatives,
//  syndicate officers) only. Undercover traitors keep the plain chameleon agent card with NO
//  employer, so examining a forged ID never reveals the Syndicate and blows their cover.
// -------------------------------------------------------------------------------------
/datum/employer/syndicate
	name = "The Syndicate"
	short_name = "Syndicate"
	color = "#8b2020"
	ranks = list(
		/datum/employer_rank/syndicate/operative,
		/datum/employer_rank/syndicate/agent,
		/datum/employer_rank/syndicate/team_leader,
	)

/datum/employer_rank/syndicate/operative // nuclear operative
	name = "Operative"
	honorific = list("Operative", "Operator")
	seniority = 30

/datum/employer_rank/syndicate/agent // overt syndicate officer (syndicate_command card)
	name = "Agent"
	honorific = "Agent"
	seniority = 50

/datum/employer_rank/syndicate/team_leader // nuclear operative leader
	name = "Team Leader"
	honorific = "Team Leader"
	seniority = 60
