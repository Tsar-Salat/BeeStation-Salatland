# The Torch's Job / Rank / Honorific System

An overview of the SEV Torch's honorific/rank system — the thing that makes "John Stevens,
Bridge Officer" get addressed as **"Ensign Stevens"** by the crew. This document explains *what*
the system is, *how* it works in-game, and *why* it's built the way it is, then gives a
**codebase-agnostic conceptual model** plus a **porting blueprint** for reproducing it elsewhere.

The single most important idea:

> **Job, Branch, and Rank are three orthogonal layers.** A player picks a *job* (what you do),
> and separately declares a *branch* + *rank* (who you are in the military hierarchy). The job
> system decides your mechanics; the rank system decides your identity/honorific. Neither is
> derived from the other — a job merely *constrains which* branch/rank combos are legal for it.

---

## Part 1 — The three layers

| Layer | Datum | Answers | Drives (mechanics) |
|-------|-------|---------|--------------------|
| **Job** | `/datum/job` | "What is my function?" (Bridge Officer, Engineer, CMO) | access, outfit, spawn point, department, workstation programs, skills, whether you're a `head_position` |
| **Branch** | `/datum/mil_branch` | "Which service do I belong to?" (Expeditionary Corps, Fleet, Civilian, SolGov) | which ranks are available to you, uniform flavor, email domain |
| **Rank** | `/datum/mil_rank` | "What is my grade in the hierarchy?" (Ensign, Crewman, Commander) | the honorific prefix, uniform insignia, enlisted-vs-commissioned category (+ one access perk) |

Key files:
- [code/datums/mil_ranks.dm](../code/datums/mil_ranks.dm) — the branch/rank datum framework (generic, map-agnostic).
- [maps/torch/torch_ranks.dm](../maps/torch/torch_ranks.dm) — the Torch's actual branches and rank ladders.
- [code/game/jobs/job/job.dm](../code/game/jobs/job/job.dm) — base job datum; where a job binds to branches/ranks.
- [maps/torch/job/](../maps/torch/job/) — the Torch's job roster (one file per department).
- [code/game/objects/items/weapons/cards_ids.dm](../code/game/objects/items/weapons/cards_ids.dm) — where the honorific is rendered.

### The rank datum ([mil_ranks.dm:177-198](../code/datums/mil_ranks.dm#L177-L198))
```dm
/datum/mil_rank
    var/name = "Unknown"      // "Ensign"        — the spoken/records form
    var/name_short            // "ENS"           — the honorific PREFIX; null == no prefix
    var/list/accessory        // uniform insignia equipped by job code
    var/sort_order = 0        // pay-grade number: E-1=10 … O-1=110 … O-10=200

/datum/mil_rank/proc/grade()          // "E-3", "O-1" — display only
/datum/mil_rank/proc/rank_category()  // enlisted vs commissioned singleton
```
The comment on the datum is the design thesis (paraphrased): *"in various places 'rank' is used
to refer to a character's job, so this is `mil_rank` to distinguish it."* The whole system exists
to separate the two meanings of "rank."

A `mil_branch` is just a named bucket of ranks ([mil_ranks.dm:94-116](../code/datums/mil_ranks.dm#L94-L116)):
`name`, `name_short`, a `rank_types` list (all ranks) and `spawn_rank_types` (the subset a player
may pick), an `email_domain`, and a fallback `assistant_job`.

---

## Part 2 — What roles sit under what ranks (the Torch roster)

The Torch is an **SCG (Sol Central Government) Expeditionary Corps** vessel. Two "real" military
branches crew it, plus two non-military branches, plus foreign/antag branches:

- **Expeditionary Corps (SCGEC)** — the exploration/science service that owns the ship's mission.
- **Fleet (SCGF)** — the naval service; provides the "hard" military billets (security, engineering, damage control) and full naval rank ladder.
- **Civilian (Civ)** — contractors, passengers, merchants. **No honorific** (see Part 4).
- **SolGov (SCG)** — government oversight (Representative, SFP Agent, Government Scientist).
- **Alien / Skrell Fleet / ICCGN / SCGA / AUF** — foreign & antagonist branches, for visitors/events, defined across [maps/torch/torch_ranks.dm](../maps/torch/torch_ranks.dm) and the antag/away files.

### Rank ladders (from [torch_ranks.dm](../maps/torch/torch_ranks.dm))
- **Fleet**, full naval ladder — Enlisted: Crewman Recruit (CR) → Crewman (CN) → Petty Officer 3rd/2nd/1st (PO3/PO2/PO1) → Chief/Senior/Master Chief Petty Officer (CPO/SCPO/MCPO). Officers: **Ensign (ENS, O-1)** → Sub-lieutenant (SLT) → Lieutenant (LT) → Lt. Commander (LCDR) → Commander (CDR) → Captain (CAPT) → Commodore/Admiral ranks.
- **Expeditionary Corps**, parallel but sparser — Enlisted: Explorer (XPL) / Senior Explorer (SXPL) / Chief Explorer (CXPL). Officers: **Ensign (ENS, O-1)** / Lieutenant (LT) / Commander (CDR) / Captain (CAPT) / Commandant. *EC and Fleet share the officer words*, so "Ensign Stevens" reads identically whether he's EC or Fleet.
- **Civilian** — Civilian / Contractor / Synthetic. **All `name_short == null`.**
- **SolGov** — SolGov Representative (SGR) / SFP Agent (AGT) / Government Scientist (GOVT); semi-honorific badges.

### Roles → ranks pattern (representative; see the per-department job files)
| Department | Role (job datum) | Branch(es) | Rank band |
|---|---|---|---|
| **Command** | Commanding Officer (`/datum/job/captain`) | EC | Captain (O-6) |
| Command | Executive Officer (`/datum/job/hop`) | EC / Fleet | O-4…O-5 |
| Command | Chief Sci/Med/Eng/Sec (`rd`,`cmo`,`chief_engineer`,`hos`) | EC / Fleet | O-3 (± O-2/O-4) |
| **Support** | Bridge Officer (`/datum/job/bridgeofficer`) | EC / Fleet | **Ensign (O-1)** ← the running example |
| Support | Senior Enlisted Advisor (`/datum/job/sea`) | Fleet | E-8/E-9 (senior enlisted) |
| Support | SolGov Representative (`/datum/job/representative`) | **SolGov** | SolGov Representative |
| Support | Workplace Liaison (`/datum/job/liaison`) | **Civilian** | Contractor |
| **Exploration** | Pathfinder (`/datum/job/pathfinder`) | EC | Ensign (O-1) |
| Exploration | Explorer (`/datum/job/explorer`) | EC | Explorer / Senior Explorer (E-3/E-5) |
| **Engineering** | Senior Engineer / Engineer / Trainee | EC / Fleet / (Civ contractor) | E-2…E-8 |
| **Medical** | Physician / Resident / Med-Tech / Pharmacist | EC / Fleet / (Civ contractor) | O-1…O-2 or E-2…E-6 |
| Medical | Counselor (`/datum/job/psychiatrist`) | **Civilian** / EC / Fleet | Contractor or O-1 |
| **Science** | Senior Researcher / Scientist / Research Asst | EC / **Civilian** / **SolGov** | O-1 or E-3/E-5 or Contractor/Govt |
| **Security** | Brig Chief / Forensic Tech / Master-at-Arms | EC / Fleet / (Civ/SolGov for forensics) | E-3…E-8 |
| **Civilian** | Passenger (`/datum/job/assistant`) | **Civilian** | Civilian / Contractor |
| Civilian | Merchant (`/datum/job/merchant`) | **Civilian** / Alien | Civilian |
| **Synthetic** | AI / Cyborg | **Civilian** | Synthetic |

**Which roles are "civilian / not under a rank system":** anything whose only legal ranks are
`civ/*` — Passenger, Merchant, Workplace/Corporate Liaison, AI/Cyborg, and the *contractor
variants* of technical jobs (a contractor Doctor, Engineer, Roboticist, Pilot, Counselor,
Scientist…). These people appear on the manifest and get access from their **job**, but carry **no
rank prefix**. SolGov roles are a middle case: technically a branch, but a non-military one used
for oversight, with badge-style short names rather than a rank ladder.

**Design tell worth noting:** the job *type paths* are the legacy NanoTrasen/station names
(`/datum/job/captain`, `/hop`, `/rd`, `/cmo`, `/hos`, `/qm`) but every `title` is overridden to a
naval one (Commanding Officer, Executive Officer, Chief Science Officer, Deck Chief…). Bay layered
a military identity **on top of** the generic SS13 station-job framework instead of replacing it.
That reuse decision is the key lesson for porting (Part 6/8).

---

## Part 3 — How a job binds to a rank

Every job may declare `allowed_branches` and `allowed_ranks`
([job.dm:30-31](../code/game/jobs/job/job.dm#L30-L31)). Both may be plain lists **or** associative
lists whose value is an **alternate outfit** for that branch/rank. Example — the running example,
Bridge Officer ([command_jobs.dm:374-394](../maps/torch/job/command_jobs.dm#L374-L394)):
```dm
/datum/job/bridgeofficer
    title = "Bridge Officer"
    allowed_branches = list(
        /datum/mil_branch/expeditionary_corps,
        /datum/mil_branch/fleet = /singleton/hierarchy/outfit/.../bridgeofficer/fleet  // branch → alt uniform
    )
    allowed_ranks = list(
        /datum/mil_rank/ec/o1,      // EC Ensign
        /datum/mil_rank/fleet/o1    // Fleet Ensign
    )
```
So a Bridge Officer is **always an Ensign**, EC or Fleet — matching the fiction that BOs are the
ship's junior officers. Contrast the Executive Officer, who may be an EC Commander *or* a Fleet
Lt. Commander/Commander: **one job, several legal identities**, same duties and access, different
flavor and insignia.

Outfit resolution walks alt-title → branch → rank
([job.dm:108-114](../code/game/jobs/job/job.dm#L108-L114)), so uniform can vary by any of the three
layers while access/duties stay tied to the job.

---

## Part 4 — Dissemination: how JOB vs RANK show up in-game

Both live on the **ID card**, but in different fields and different renderings.

**The honorific** is built in [`get_display_name()`](../code/game/objects/items/weapons/cards_ids.dm#L321-L328):
```dm
/obj/item/card/id/proc/get_display_name()
    . = registered_name                                   // "Stevens"
    if(military_rank && military_rank.name_short)
        . = "[military_rank.name_short] [.][formal_name_suffix]"   // "ENS Stevens"
    else if(formal_name_prefix || formal_name_suffix)
        . = "[formal_name_prefix][.][formal_name_suffix]"          // civilians: cultural "Dr." etc.
    if(assignment)
        . += ", [assignment]"                             // "ENS Stevens, Bridge Officer"
```
Two honorific channels, checked in priority order:
1. **Military rank** — `name_short` prefix (`ENS`, `LT`, `CDR`). Present only if the person holds a rank *with* a short name.
2. **Cultural formal name** — `formal_name_prefix/suffix` from the culture system (e.g. academic/aristocratic honorifics). This is the **only** channel civilians have — a civilian's `mil_rank` has `name_short == null`, so they fall through to (2) and never get a rank prefix.

> Precise nuance: the *code* always prefixes with the **abbreviation** (`ENS Stevens`). The full
> word **"Ensign"** appears as the standalone `Rank:` field on the ID readout and in crew records.
> "Ensign Stevens" is how players *speak* it in-character; "ENS Stevens" is the literal ID/manifest badge.

| Surface | Shows JOB (assignment) | Shows RANK |
|---|---|---|
| ID card name badge / examine | `, Bridge Officer` suffix | `ENS ` prefix on the name |
| ID card detailed readout ([`dat()`](../code/game/objects/items/weapons/cards_ids.dm#L369)) | `Assignment:` field | `Branch:` + `Rank:` (full words) |
| Crew manifest ([manifest.dm:53](../code/modules/modular_computers/file_system/manifest.dm#L53)) | Position column | `name_short` abbr w/ tooltip of full rank+branch |
| Crew records ([crew_record.dm](../code/modules/modular_computers/file_system/reports/crew_record.dm)) | `get_job()` | `get_branch()` / `get_rank()` |
| Radio / say | `(Bridge Officer)` after the voice name | (rank rides on the name via the ID) |
| HUD | job icon (`hud_icon`) | — |
| Uniform | job outfit | rank **insignia accessory** on the tie slot |
| Access | job `access` list | commissioned category adds `access_o_mess` |

**How it's populated at spawn** ([cards_ids.dm:356-367](../code/game/objects/items/weapons/cards_ids.dm#L356-L367)):
`set_id_info()` copies `char_branch`/`char_rank` from the human onto the ID **only if the map sets
`MAP_HAS_BRANCH`/`MAP_HAS_RANK`** (the Torch sets both in
[torch_define.dm:5](../maps/torch/torch_define.dm#L5)). If the rank is commissioned, its category's
accesses are added to the ID right there. The rank's `accessory` insignia is equipped by the job
equip path in [jobs.dm](../code/controllers/subsystems/jobs.dm). Heads of staff can later rewrite any
of it via the ID-console program ([card.dm](../code/modules/modular_computers/file_system/programs/command/card.dm)):
assign job, set branch (which clears rank), set rank, or "Terminate."

---

## Part 5 — Choosing a rank vs. choosing a job (the player flow)

These are **two different acts in character setup**, stored separately in
[`/datum/preferences`](../code/modules/client/preferences.dm):

- **Choosing a JOB is competitive & prioritized.** You fill a High / Medium / Low priority list
  (`job_high`, `job_medium`, `job_low`). At round start `SSjobs` *competes* players for limited
  `spawn_positions`, honoring priority, jobbans, player age, and head-weighting by character age
  ([jobs.dm](../code/controllers/subsystems/jobs.dm)). You may not get your first choice.
- **Choosing a BRANCH + RANK is a per-job declaration, not competitive.** For *each* job you might
  spawn as, you also pick a branch and a rank, stored as `prefs.branches[title]` and
  `prefs.ranks[title]`. There are no "slots" — it's an identity you carry into whatever job you
  land. It's only *validated*: if your chosen branch/rank isn't in that job's `allowed_branches`/
  `allowed_ranks`, the job is greyed out with "Wrong branch/rank for [title]"
  ([job.dm:205-210](../code/game/jobs/job/job.dm#L205-L210)).

So: **job = "what I'll do, subject to availability"; branch+rank = "who I am in the hierarchy,
subject to what that job permits."** At spawn, `equip_rank` reads the prefs, sets
`H.char_branch`/`H.char_rank`, and the dissemination in Part 4 follows.

---

## Part 6 — Why it's built this way (the thought process)

1. **Fiction demands a naval hierarchy; mechanics only need functions.** SS13's base job system
   models *functions* (access + gear + workstation). A military vessel also needs *rank identity*.
   Rather than cram rank into the job (which would explode the job list — "Ensign Bridge Officer",
   "Lieutenant Bridge Officer"…), Bay adds rank as an **orthogonal overlay**. One "Bridge Officer"
   job, many possible rank/branch identities.
2. **Separation of concerns keeps both systems simple.** Jobs don't know about honorifics; the ID
   render hook doesn't know about access; branches don't know about spawn logic. Each layer has one
   responsibility.
3. **Authority is deliberately NOT computed from rank.** Verified across the codebase:
   `sort_order`/`grade()`/`rank_category()` are used **only** for display, ordering, and a single
   access perk (commissioned → officer's mess). Nothing compares two people's `sort_order` to
   decide who's "in charge." Command is a **job** property (`head_position`) plus the
   human-readable `supervisors` string on each job. **Chain of command is roleplay, informed by the
   visible rank, not enforced by code.** This is a feature: it avoids brittle "rank math," lets
   admins/players handle edge cases socially, and means adding a rank never risks breaking
   command logic. (The job description blurbs — e.g. the CO "delegates to the XO, department heads,
   and the Senior Enlisted Advisor"; the BO "does not give orders of your own" — encode the
   hierarchy in prose, not code.)
4. **Reuse over rewrite.** Bay kept the stock station job datums and *retitled* them, bolting on
   branch/rank as new datums + a few hooks. Minimal blast radius, maximal reuse of the assignment,
   access, and outfit plumbing. **This is exactly the porting strategy.**
5. **"No rank" is modeled as a rank.** Civilians aren't a special case in the render code — they're
   a branch whose ranks simply have `name_short == null`. One code path handles everyone.

---

## Part 7 — Codebase-agnostic conceptual model (what you must reproduce)

If you strip away Bay specifics, the portable idea is **seven pieces**:

1. **A Rank type**: `{ name, short_name (honorific prefix; empty ⇒ no prefix), sort/grade,
   category (enlisted|commissioned|none), insignia item(s), optional granted-access }`.
2. **A Branch type**: a named set of ranks (+ optional flavor: uniform family, email/domain,
   which ranks are player-selectable).
3. **A registry + an on/off switch** so the whole overlay only applies where you want it (per-map
   or global config).
4. **Per-character state**: the chosen `branch` + `rank`, carried from preferences to the spawned
   character and onto their ID.
5. **A job↔identity constraint**: each job lists which branches/ranks are legal; selection is
   validated against it (optionally with per-branch alternate uniforms).
6. **One render hook**: wherever the game turns an ID/character into a display string
   ("Name, Assignment"), prepend the rank's short name when present.
7. **Spawn wiring**: at equip time, copy branch/rank onto the ID, equip the insignia, and add any
   rank-granted access.

Everything else (manifest columns, records, ID-console editing, species gating) is polish you can
add incrementally. Deliberately **keep authority out of it** — don't let anything compute power
from rank.

---

## Part 8 — Porting to a `/tg/`-derived, pre-`id_trim` fork

If the target fork predates `id_trim` and **still stores access as a list on the ID**, Bay's "rank
category adds access to the ID" step maps 1:1 — no trim indirection to fight.

### Mapping table
| Bay concept | Where it goes in a `/tg/`-derived fork |
|---|---|
| `/datum/mil_branch`, `/datum/mil_rank` | **New datums** — `/tg/` has no equivalent; add wholesale (copy Bay's shape). |
| `GLOB.mil_branches` registry + `populate_*` hook | A global list or a tiny controller/subsystem initialized at world start. |
| `MAP_HAS_BRANCH` / `MAP_HAS_RANK` flags | A config bool (or per-map var) gating the whole overlay. |
| `human.char_branch` / `char_rank` | New vars on `/mob/living/carbon/human` (or on `mind`). |
| `id.military_branch` / `military_rank` | New vars on `/obj/item/card/id`. |
| `get_display_name()` prepends `name_short` | Hook `/obj/item/card/id/examine()` **and** the manifest name builder; prepend the short name when the ID has a rank. This is the "Ensign Stevens" moment. |
| `job.allowed_branches` / `allowed_ranks` (+ alt outfits) | New lists on `/datum/job`; consult them in job-selection validation and in `equip`. |
| `prefs.branches[title]` / `ranks[title]` | New assoc vars on `/datum/preferences`; add branch/rank dropdowns to the occupation menu; **add them to character save/load + sanitize** or they won't persist. |
| `equip_rank` sets `char_*`, insignia, category access | In `/datum/job/equip` (or `after_spawn`): read prefs → set char branch/rank → copy to the freshly-created ID → equip insignia accessory → add commissioned access ints to the ID (access is on the ID — matches Bay). |
| crew manifest via `data_core` shows rank | Extend `/datum/datacore` + `/datum/data/record` with branch/rank fields and show the abbreviation. (Optional but high-impact.) |
| `rank_category → access_o_mess` | Add your own access int(s) for officer areas; grant at spawn. |

### Recommended build order (each step independently testable)
1. **Datums + registry.** Add `/datum/mil_branch` and `/datum/mil_rank`; define **one** military
   branch (e.g. "Fleet") with a short ladder and **one** civilian branch whose ranks have empty
   short names. Register them in a global list behind a config bool.
2. **Character + ID state.** Add `char_branch/char_rank` to the human and `military_branch/
   military_rank` to the ID.
3. **The render hook (the payoff).** Prepend `rank.short_name` in the ID examine + manifest name.
   Now a character with a rank shows "ENS Stevens"; a civilian shows no prefix. Verify before
   going further — this is 80% of the felt effect for ~20% of the work.
4. **Preferences.** Store a chosen branch+rank (global first, or per-job like Bay), add UI, and
   persist to the savefile. Apply it at spawn in `equip`.
5. **Insignia + access.** Equip the rank's insignia accessory; add commissioned access to the ID.
6. **Job constraints.** Add `allowed_branches/allowed_ranks` to jobs and gate selection; add
   per-branch alt outfits if you want Fleet vs EC uniforms.
7. **Records/manifest + ID console editing.** Full parity: manifest rank column, records, and a
   command console to reassign branch/rank in-game.

### Minimum-viable "just the idea" (if you don't want the full system)
Steps 1–3 + a single global rank dropdown (skip per-job constraints): a `/datum/mil_rank` with
`name/short_name/category`, a `char_rank` on the mob copied to the ID at spawn, the render hook,
and insignia + officer access. That alone gives you honorifics + an enlisted/commissioned
distinction with a tiny footprint.

### Gotchas / decisions to make deliberately
- **Keep authority off of rank** (see Part 6.3). Resist "higher `sort_order` can override lower."
  Keep command tied to job/head roles; let rank be identity + insignia + minor access.
- **Model "no rank" as a null short-name rank**, not a special case — one render path for all.
- **`/tg/` jobs carry a single `outfit` datum.** To get Bay's branch-specific uniforms, have
  `equip` choose the outfit by branch (replicating Bay's assoc-list-value trick).
- **Prefs persistence is the usual footgun.** New pref vars must be added to save/load + sanitized
  against your defined branches/ranks, or they silently reset.
- **Species/legal-combo gating** (Bay's map whitelists/blacklists) is optional — add only if your
  setting needs it.

---

## Verification / how to check the port

After each build-order step, start a round, set a character's branch+rank in prefs, spawn, and
confirm: (1) ID/examine/manifest show "`<SHORT> <Surname>, <Job>`"; (2) a civilian shows *no*
prefix; (3) a commissioned officer gets the insignia + officer access; (4) picking a branch/rank a
job forbids greys the job out. A cheap unit test: assert the render hook returns the prefixed
string for a ranked ID and the bare name for a civilian ID.

To confirm this write-up against the live Bay code: examine a Bridge Officer's ID → "ENS <name>,
Bridge Officer"; examine a Passenger → no rank prefix; check the manifest's rank column and an
officer's O-mess access. The authoritative files are
[torch_ranks.dm](../maps/torch/torch_ranks.dm) (ladders),
[command_jobs.dm](../maps/torch/job/command_jobs.dm) (roles→ranks), and
[cards_ids.dm:321-367](../code/game/objects/items/weapons/cards_ids.dm#L321-L367) (honorific + spawn copy).

---

## Scope notes
- Foreign/antag branches (Skrell Fleet, ICCGN, SCGA, AUF, Alien) exist for visitors/events and are
  out of scope for a first port; start with one military + one civilian branch.
- The role→rank bands in Part 2 are representative; the per-department files under
  [maps/torch/job/](../maps/torch/job/) are the source of truth for exact `allowed_ranks` per role.
