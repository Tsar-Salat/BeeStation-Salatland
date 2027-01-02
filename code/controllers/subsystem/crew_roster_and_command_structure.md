# Crew Roster, Responsibilities & Command Structure

**Source codebase:** Baystation12 (SS13 / BYOND) — specifically the **SEV Torch**, the primary
crewed map. Roster as of the `dev` branch, July 2026.

This document is deliberately **codebase-agnostic**: no type paths, file paths, or DM syntax. It
describes the *setting* — what each role does, what it may call itself, and who answers to whom —
so it can be read by designers, writers, or ported to another codebase without reference to the
original implementation.

For the raw datum-level data (type paths, slot counts, access lists), see the companion
implementation aggregation. For the honorific/rank layer that sits orthogonally on top of jobs,
see the rank/honorific system document.

---

## 0. Premise

The **SEV Torch** is not a station. It is a Sol Central Government exploration vessel on a
long-duration deep-space mission, jointly funded by the government and by **EXO** (the
Expeditionary Corps Organisation), a government-owned corporate conglomerate. That funding
arrangement is the source of most of the setting's political friction: a military chain of command,
a civilian government watchdog, and a corporate/union representative all share one hull.

Crew are drawn from four **branches** — the Expeditionary Corps (EC), the Fleet, SolGov (civil
service), and Civilian (contractors and passengers). Branch is separate from job: a Chief Engineer
may be EC or Fleet, and their honorific changes accordingly. Most roles are open to more than one
branch.

**Departments:** Command · Support · Security · Medical · Engineering · Science · Exploration ·
Supply · Service · Civilian · Silicon.

---

## 1. Command structure

### The line of command

```
                 Sol Central Government
                 (+ the Sol Code of Uniform Justice)
                            │
                   Commanding Officer  ─────────── Senior Enlisted Advisor
                            │                      (advisory; reports direct to CO)
                    Executive Officer
                            │
        ┌───────────┬───────┴────────┬─────────────┐
   Chief Medical   Chief         Chief of      Chief Science
     Officer      Engineer        Security       Officer¹
        │            │               │               │
    Medical      Engineering     Security      Science ── Exploration²
                                                          (Pathfinder)

   Reporting directly to the Executive Officer, outside any department head:
        Deck Chief (Supply) · Chief Steward (Service) · Passengers · Contractors

   Bridge Officers: subordinate to all of Command; report to the CO and XO.
```

¹ The Chief Science Officer's stated supervisor is the Commanding Officer alone; the other three
department heads answer to the CO *and* the XO.
² Exploration is its own department but the Pathfinder reports to the Chief Science Officer.

### Authorities outside the chain

Three roles are deliberately **not** in the military chain and cannot be given orders through it:

| Role | Answers to | Function |
|---|---|---|
| **SolGov Representative** | Sol Central Government and the SCG Charter | Civilian oversight. Diplomacy and first contact; watches for miscarriages of justice or breaches of Sol law and advises the CO. |
| **Workplace Liaison** | Corporate Regulations, the Union Charter, and EXO | Corporate interests and contractor union rights. Explicitly *not* internal affairs. |
| **Silicons (AI / Robots)** | Their laws | Bound by lawset, not by rank. |

### Two hierarchies, one crew

Command authority runs through **job**. Social precedence and forms of address run through
**military rank**, which is a separate axis. The **Senior Enlisted Advisor** is the clearest
expression of this: as the most senior enlisted crew member they hold no command authority over
officers, yet they are expected to counsel — and pointedly "advise" — officers who err, and they
answer directly to the Commanding Officer. Rank does not confer command; job does.

---

## 2. Command department

| Role | Slots | Alternate titles |
|---|---|---|
| Commanding Officer | 1 | — |
| Executive Officer | 1 | — |
| Chief Science Officer | 1 | — |
| Chief Medical Officer | 1 | — |
| Chief Engineer | 1 | — |
| Chief of Security | 1 | — |

**Commanding Officer** — Ultimately responsible for everything aboard and for the vessel
fulfilling its exploration mission. An experienced professional officer. The role is explicitly
framed as delegatory: work through the XO, the department heads, and the SEA, and trust their
expertise. Answers to Sol Central Government and the Sol Code of Uniform Justice.

**Executive Officer** — Second in command; responsible for the smooth day-to-day operation of the
ship and expected to assume command in the CO's absence. Directly manages the department heads and
everyone who sits outside a department — including the Deck Chief, the Chief Steward, contractors,
and passengers. The SEA and the Bridge Officers are their instruments.

**Chief Science Officer** — Runs Research. Handles the scientific side of the mission and liaises
with EXO's corporate interests. Expected to get science done personally as well as directing it,
and to push scientists onto away missions. Advises the CO on scientific matters. The Pathfinder,
and thus Exploration, reports to them.

**Chief Medical Officer** — Runs Medical. Ensures the infirmary is staffed, that corpsmen and
paramedics are ready to respond, and that everyone in the department is trained and tasked. Expected
to act as second surgeon or backup pharmacist when either is missing. Must know medicine and
regulations thoroughly.

**Chief Engineer** — Runs Engineering. Keeps power on, breaches patched, and faults fixed. The
Senior Engineer is their right hand and should be delegated to and listened to. Also responsible for
the maintenance and control of the vessel's synthetics. Expected to have deep theoretical knowledge
and a working grasp of vessel regulations.

**Chief of Security** — Runs Security: the Masters at Arms, the Brig Chief, and the Forensic
Technician. Handles both internal and external security. Expected to know the Sol Code of Military
Justice, Sol law, and alert procedure to a very high standard. Subordinate to the CO and XO.

---

## 3. Support department

| Role | Slots | Alternate titles |
|---|---|---|
| SolGov Representative | 1 | — |
| Senior Enlisted Advisor | 1 | — |
| Bridge Officer | 3 | — |
| Workplace Liaison | 1 | Corporate Liaison · Union Representative · Corporate Representative · Corporate Executive |

**SolGov Representative** — A civilian assigned as diplomatic liaison for first contact and foreign
affairs, and as a watchdog for serious miscarriages of justice or ethical and legal breaches, which
they report and advise the CO on. A mid-level bureaucrat who liaises between crew and corporate
interests, and faxes mission progress back to Sol.

**Senior Enlisted Advisor** — The most senior enlisted person aboard, reporting directly to the CO.
Advises command on enlisted concerns and provides expertise to officers. Responsible for discipline
and good conduct among the enlisted, and for flagging problems to officers — including the officers'
own mistakes. Also carries out duties on behalf of the CO and XO. Knows the regulations better than
anyone aboard.

**Bridge Officer** — A very junior officer, subordinate to all of Command, who does not issue orders
of their own. Handles bridge matters, monitors bridge systems and communications, reports relevant
information to the CO and XO, takes the Torch's helm, and pilots the ship's transport when needed.

**Workplace Liaison** — A civilian EXO employee aboard to promote corporate interests and to protect
contractors' rights as their union leader. Advises command on corporate and union matters and
contractors on their rights and obligations. Explicitly not internal affairs. Maximises profit.

---

## 4. Security department

Reports to the **Chief of Security**.

| Role | Slots | Alternate titles |
|---|---|---|
| Brig Chief | 1 | — |
| Forensic Technician | 1 | Criminal Investigator |
| Master at Arms | 4 | — |

**Brig Chief** — Senior enlisted of the department; runs the brig, prisoner processing and welfare,
and the armoury. Custodian of warrants and of security equipment issue.

**Forensic Technician** — Evidence collection and criminal investigation. Scene work, forensics
lockers, casework rather than patrol. The alternate title *Criminal Investigator* signals the
investigative rather than laboratory framing of the same role.

**Master at Arms** — The department's patrol and response arm — the rank-and-file security force.
The largest security posting, and the entry point into the department.

> The Chief of Security's brief also references *Military Police* as a security element; it is
> setting flavour rather than a separately staffed posting on the roster.

---

## 5. Medical department

Reports to the **Chief Medical Officer**. Medical has an explicit internal seniority ladder:
Physicians outrank Medical Technicians, who outrank Trainees; the Pharmacist sits alongside rather
than above them.

| Role | Slots | Alternate titles |
|---|---|---|
| Physician | 2 | Surgeon |
| Medical Resident | 1 | — |
| Medical Technician | 3 | Paramedic · Corpsman |
| Trainee Medical Technician | 1 | Corpsman Trainee |
| Pharmacist | 1 | Chemist |
| Counselor | 1 | Psychiatrist · Psychologist · Mentalist |

**Physician** — The department's qualified doctors: diagnosis, treatment, and surgery. Supervise the
Resident and the Technicians beneath them.

**Medical Resident** — A qualified but still-supervised junior doctor, answering to the Physicians
and the CMO. The bridge between technician-level and physician-level practice.

**Medical Technician** — Frontline treatment and casualty recovery. Staffs the infirmary and
responds to incidents across the ship. Answers to the Physicians and the CMO. The alternate titles
mark emphasis: *Paramedic* for civilian-style emergency response, *Corpsman* for the military
framing of the same work.

**Trainee Medical Technician** — Learning treatment and casualty recovery from the rest of the
department; subordinate to all of it. Intended specifically for players new to the medical system.

**Pharmacist** — Produces medicines and other useful compounds. Explicitly **not** a clinician: they
supply the medicine rather than treat patients, and are subordinate to Physicians and Medical
Technicians.

**Counselor** — Responsible for the mental health and wellbeing of the crew. Answers to the CMO.

---

## 6. Engineering department

Reports to the **Chief Engineer**.

| Role | Slots | Alternate titles |
|---|---|---|
| Senior Engineer | 1 | — |
| Engineer | 6 | Engine Technician · Damage Control Technician · Electrician · Atmospheric Technician |
| Engineer Trainee | 2 | — |
| Roboticist | 2 | Mechsuit Technician |

**Senior Engineer** — A veteran senior NCO and the CE's right hand. Subordinate to the Chief
Engineer despite often having far more years of experience, and senior to everyone else in the
department. Expected to be expert across essentially every engineering discipline and to coordinate
the team's day-to-day work alongside the CE.

**Engineer** — The department's working body, subordinate to the Senior Engineer and the CE. May be
highly specialised, which is what the alternate titles express — engines, damage control, electrical
work, atmospherics — with general familiarity across other areas expected but not required.

**Engineer Trainee** — Learning the ship's engineering systems from senior staff; subordinate to
every other engineer. Intended specifically for players new to the engineering systems.

**Roboticist** — Repairs, upgrades, and handles the ship's synthetics, and produces exosuits and
bots for other departments. Answers to the Chief Engineer. *(Notable divergence: in the generic
setting this role belongs to Science; here it sits under Engineering.)*

---

## 7. Science department

Reports to the **Chief Science Officer**.

| Role | Slots | Alternate titles |
|---|---|---|
| Senior Researcher | 1 | Research Supervisor |
| Scientist | 6 | Xenoarcheologist · Anomalist · Researcher · Xenobiologist · Xenobotanist |
| Research Assistant | 4 | Testing Assistant · Intern · Clerk · Field Assistant |

**Senior Researcher** — Second in the department; supervises the research floor and coordinates
project work under the CSO.

**Scientist** — Carries out the research that justifies the mission. The alternate titles are
discipline labels rather than distinct postings — xenoarchaeology, anomalous materials, xenobiology,
xenobotany — and the Scientist is also the department's away-mission contributor, per the CSO's
standing instruction to get scientists into the field.

**Research Assistant** — Support staff for the research floor: sample handling, test running,
clerical work, and field assistance. Answers to the science personnel as well as the CSO. An entry
level posting.

---

## 8. Exploration department

Reports to the **Chief Science Officer** through the Pathfinder.

| Role | Slots | Alternate titles |
|---|---|---|
| Pathfinder | 1 | — |
| Shuttle Pilot | 1 | — |
| Explorer | 5 | — |

**Pathfinder** — Organises and leads expeditions to away sites, executing the Expeditionary Corps'
primary mission. Commands the Explorers, ensures each expedition has the supplies and people it
needs, can pilot the expedition shuttle if no pilot is available, and is responsible for getting
anything of scientific interest back to the relevant research lab.

**Shuttle Pilot** — Flies the expedition shuttle to and from away sites. Reports to the Pathfinder.

**Explorer** — Goes on the expeditions. Looks for anything of economic or scientific value to the
SCG — mineral deposits, alien flora and fauna, artifacts — while surviving hazardous environments,
aggressive wildlife, and malfunctioning defence systems. The Pathfinder is their team leader.

---

## 9. Supply department

Reports to the **Executive Officer** directly, via the Deck Chief — Supply has no Command-rank head.

| Role | Slots | Alternate titles |
|---|---|---|
| Deck Chief | 1 | — |
| Deck Technician | 3 | — |
| Prospector | 2 | Drill Technician · Shaft Miner · Salvage Technician |

**Deck Chief** — Senior enlisted running the deck: cargo, requisitions, the hangar and deck
management, mail, the commissary, and mining operations. Reports to the XO rather than to a
department head.

**Deck Technician** — Handles cargo, requisition orders, hauling, and mail sorting under the Deck
Chief. An entry level posting.

**Prospector** — Extracts resources off-ship: drilling, mining, and salvage. The alternate titles
distinguish the method — mechanised drilling, hand mining, wreck salvage.

---

## 10. Service department

Reports to the **Executive Officer** directly, via the Chief Steward.

| Role | Slots | Alternate titles |
|---|---|---|
| Chief Steward | 1 | — |
| Chaplain | 1 | — |
| Sanitation Technician | 2 | Custodian · Janitor |
| Steward | 2 | Bartender · Cook · Culinary Specialist |
| Crewman | 5 | — |

**Chief Steward** — Senior enlisted running the ship's hospitality and habitability: galley,
hydroponics, the commissary, the officers' mess, and sanitation. Reports to the XO.

**Chaplain** — Spiritual and pastoral care for the crew, and the chapel. Reports to the XO rather
than through Service, reflecting a duty of pastoral independence.

**Sanitation Technician** — Keeps the ship clean and habitable, under the Chief Steward.

**Steward** — Food and drink service: the galley and the bar. The alternate titles separate the
front-of-house (*Bartender*) from kitchen work (*Cook*, *Culinary Specialist*).

**Crewman** — General enlisted hands, under the Chief Steward. Minimal access and no specialisation:
the generic junior enlisted posting, and the largest single billet in Service.

---

## 11. Civilian

Not in the military chain of command. Passengers and contractors are the **Executive Officer's**
responsibility.

| Role | Slots | Alternate titles |
|---|---|---|
| Passenger | unlimited | Journalist · Historian · Botanist · Investor · Naturalist · Ecologist · Entertainer · Independent Observer · Sociologist · Trainer |
| Merchant | 2 | — |

**Passenger** — Civilians aboard without a duty posting. The alternate titles are pure characterisation
— they define who the character *is* rather than granting any additional duties or access. Two of
them (*Journalist*, *Investor*) come with their own distinct kit.

**Merchant** — An independent trader operating aboard, answering — in the roster's own phrasing — to
"the invisible hand of the market."

---

## 12. Silicon

| Role | Slots | Alternate titles |
|---|---|---|
| AI | 0 (disabled on this map) | — |
| Robot | 3 | *(module-dependent)* |

**AI** — Present in the setting but not staffed on this roster.

**Robot** — Synthetic crew bound by their lawset rather than by rank. Their capabilities and
displayed designation derive from the module they select on joining. Maintenance and control of
synthetics falls to the Chief Engineer.

---

## 13. Porting notes

Points worth preserving if this roster is reproduced elsewhere:

1. **Alternate titles carry no mechanical weight, with one exception.** They are almost entirely
   characterisation — the same duties, access, and place in the hierarchy under a different name.
   The exception is that an alternate title may swap the starting outfit (two Passenger titles and
   the Engineer specialisations do this). Design them as flavour first.

2. **Trainee roles are new-player onramps by explicit design.** The Engineer Trainee, Trainee
   Medical Technician, and Research Assistant descriptions state that they exist for players new to
   that department's systems. They are pedagogy, not just junior billets.

3. **Every department has a senior-enlisted second.** Senior Engineer, Brig Chief, Deck Chief, Chief
   Steward, Senior Researcher. This deliberately creates a role that is experienced and respected but
   *below* a possibly-greener commissioned head — the setting's main source of internal texture, and
   it only works if rank and job are modelled as separate axes.

4. **Three authorities sit outside the chain of command.** The SolGov Representative (government
   oversight), the Workplace Liaison (corporate and union), and the silicons (lawbound). Each has its
   own supervisor, none of which is the CO. Removing any of them collapses a distinct axis of
   political conflict.

5. **Two departments report to the XO rather than to a head.** Supply and Service have senior
   enlisted leads, not Command-rank heads, which keeps the XO operationally engaged rather than purely
   administrative.

6. **Roboticist sits under Engineering, not Science.** A deliberate divergence from the generic
   setting, coherent with the CE owning synthetics.

---

## Provenance

Role responsibilities marked below are quoted or paraphrased from **authored in-game role
descriptions** shown to players at spawn — these are authoritative statements of intent:

> Commanding Officer · Executive Officer · Chief Science Officer · Chief Medical Officer ·
> Chief Engineer · Chief of Security · SolGov Representative · Senior Enlisted Advisor ·
> Bridge Officer · Workplace Liaison · Senior Engineer · Engineer · Engineer Trainee · Roboticist ·
> Trainee Medical Technician · Pharmacist · Counselor · Pathfinder · Explorer

All other role descriptions are **derived** — reconstructed from the role's declared supervisor,
its access grants, its required skills, and its equipment. They are consistent with the code but are
not authored setting text, and should be treated as interpretation rather than canon.

Slot counts are roundstart/total spawn positions and may be adjusted by server configuration.
