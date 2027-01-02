# Station Jobs Reference

**Source codebase:** Forkulis — a Space Station 13 server codebase, downstream of Monkestation/OculisStation, which is itself downstream of Nova Sector (Skyrat) and tgstation. Job data below reflects the code defaults in this fork (including its Nova, Oculis, and Iris modular content); a running server may override slot counts via its own job config.

---

## Command Structure

```
Sectorial Administration (off-station corporate authority)
│
├── Nanotrasen Consultant ──┐ (oversight, not in the chain of command)
├── Blueshield ─────────────┘ (protects command staff)
│
└── Captain — final authority on station
    │
    ├── Head of Personnel ────── Service Department
    ├── Head of Security ─────── Security Department
    ├── Chief Engineer ───────── Engineering Department
    ├── Chief Medical Officer ── Medical Department
    ├── Research Director ────── Science Department  (+ oversight of Silicons)
    └── Quartermaster ────────── Cargo / Supply Department
```

**Notes on the hierarchy:**

- The **Captain** answers only to off-station corporate authority and Space Law.
- The six roles above are the **Heads of Staff**. If the Captain dies or is absent, the **Head of Personnel** typically assumes command.
- **Silicons** (AI and Cyborgs) are not bound by the normal chain of command — the AI answers to its **lawset** first, and Cyborgs answer to their lawset and their AI. The Research Director has administrative oversight of silicons.
- **Department Guards** (Orderly, Engineering Guard, Science Guard, Customs Agent, Bouncer) are a split role: they are security-trained, but report to the **head of the department they are assigned to**, not the Head of Security.
- Standard **Security Officers** report to the Head of Security, and secondarily to the head of any department they are assigned to.
- Some roles are **station-trait / event only** — they don't appear every shift.

---

## Command

### Captain
**Reports to:** Sectorial Administration and Space Law
**Duties:** Be responsible for the station, manage your Heads of Staff, keep the crew alive, be prepared to do anything and everything or die horribly trying.
**Alternate titles:** Commanding Officer, Site Manager, Site Supervisor, Site Overseer, Site Director, Site Administrator, Station Commander

### Head of Personnel
**Reports to:** Captain | **Heads:** Service
**Duties:** Alter access on ID cards, manage the service department, protect Ian, run the station when the Captain dies.
**Alternate titles:** Crew Supervisor, Employment Officer, Human Resources Officer, Executive Officer, First Officer, Senior Sophont Resources Agent

### Head of Security
**Reports to:** Captain | **Heads:** Security
**Duties:** Coordinate security personnel, ensure they are not corrupt, make sure every department is protected.
**Alternate titles:** Chief Constable, Chief of Security, Chief Security Officer, Security Commander, Security Supervisor, Security Director, Sheriff, Marshall

### Chief Engineer
**Reports to:** Captain | **Heads:** Engineering
**Duties:** Coordinate engineering, ensure equipment doesn't get stolen, make sure the Supermatter doesn't blow up, maintain telecommunications.
**Alternate titles:** Engineering Foreman, Engineering Supervisor, Head of Engineering

### Chief Medical Officer
**Reports to:** Captain | **Heads:** Medical
**Duties:** Coordinate doctors and other medbay employees, ensure they know how to save lives, check for injuries on the crew monitor.
**Alternate titles:** Chief Physician, Head of Medical, Medical Supervisor, Head Physician, Medical Director, Medical Administrator

### Research Director
**Reports to:** Captain | **Heads:** Science (and silicon oversight)
**Duties:** Supervise research efforts, ensure Robotics is in working order, make sure the AI and its Cyborgs aren't rogue, replace them if they are.
**Alternate titles:** Biorobotics Director, Chief Science Officer, Lead Researcher, Research Supervisor, Silicon Administrator, Research Administrator, Director of Science

### Quartermaster
**Reports to:** Captain | **Heads:** Cargo
**Duties:** Coordinate cargo technicians and shaft miners, assist with economical purchasing.
**Alternate titles:** Deck Chief, Head of Supply, Logistics Coordinator, Supply Foreman, Union Requisitions Officer, Warehouse Supervisor

### Nanotrasen Consultant
**Reports to:** Sectorial Administration
**Duties:** Represent the company on the station, argue with the HoS about why he can't just field execute people for petty theft, get drunk in your office. Corporate oversight role — advises and audits command rather than commanding.
**Alternate titles:** Nanotrasen Consultant, Nanotrasen Regulatory Advisor, Nanotrasen Diplomat, Corporate Adjutant, Corporate Representative, Corporate Advocate

### Blueshield
**Reports to:** Sectorial Administration and the Nanotrasen Consultant
**Duties:** Protect heads of staff, get your fancy gun stolen, cry as the captain touches the supermatter. A dedicated bodyguard for command staff.
**Alternate titles:** Command Bodyguard, Corporate Protection Specialist, Executive Protection Agent

### Bridge Assistant *(station-trait role — not always available)*
**Reports to:** the Captain, and in non-Bridge situations the other heads
**Duties:** Watch over the Bridge, command its consoles, and spend your days brewing coffee for higher-ups.
**Alternate titles:** Bridge Officer, Command Aide, Ensign, Command Cadet, Bridge Attendant, Command Secretary, Command Intern

---

## Security

### Security Officer
**Reports to:** Head of Security, and the head of your assigned department (if applicable)
**Duties:** Protect company assets, follow the Standard Operating Procedure, eat donuts.
**Alternate titles:** Security Operative, Security Cadet, Security Specialist, Junior Officer, Senior Officer, Deputy, Constable, Peace Officer

### Warden
**Reports to:** Head of Security
**Duties:** Watch over the Brig and Prison Wing, release prisoners when their time is up, issue equipment to security, be a security officer when they all eventually die.
**Alternate titles:** Brig Sergeant, Brig Governor, Dispatch Officer, Armaments Supervisor, Jailer, Sentry, Armorer

### Detective
**Reports to:** Head of Security
**Duties:** Investigate crimes, gather evidence, perform interrogations.
**Alternate titles:** Junior Detective, Forensic Specialist, Forensic Scientist, Forensic Technician, Forensic Investigator, Private Investigator

### Corrections Officer
**Reports to:** Head of Security
**Duties:** Guard the permabrig, stand around looking imposing, get fired for abusing the prisoners.
**Alternate titles:** Brig Officer, Brig Guard, Prison Guard

### Veteran Security Advisor *(station-trait role — not always available)*
**Reports to:** Head of Security
**Duties:** Advise the HoS and Captain on matters of Security. Train green Officers. Lay back in your wheelchair and say "I told you" to the HoS when the station collapses.
**Alternate titles:** none

---

## Department Guards
Security-trained personnel embedded in a non-security department. They answer to that department's head rather than to the Head of Security.

### Orderly (Medical Guard)
**Reports to:** Chief Medical Officer
**Duties:** Defend the medical department, hold down idiots who refuse the vaccine, assist medical with prep and/or cleanup.
**Alternate titles:** Medical Guard, Medical Guard In-Training

### Engineering Guard
**Reports to:** Chief Engineer
**Duties:** Monitor the supermatter, keep an eye on atmospherics, make sure everyone is wearing Proper Protective Equipment.
**Alternate titles:** OSHA Enforcer, Engineering Guard In-Training, Equipment Inspector, Power Plant Guard, Construction Guard

### Science Guard
**Reports to:** Research Director
**Duties:** Figure out why the emails aren't working, keep an eye on the eggheads, protect them from their latest mistakes.
**Alternate titles:** Research Facility Protector, Science Guard Trainee, Hazardous Experiment Overwatch, Xenobiological Recontainment Officer, Expedition Protection Agent

### Customs Agent (Supply Guard)
**Reports to:** Quartermaster
**Duties:** Inspect the packages coming to and from the station, protect the cargo department, stop contraband shipments.
**Alternate titles:** Supply Guard, Union Customs Agent, Supply Guard Trainee, Deck Defense Officer, Delivery Escort

### Bouncer (Service Guard)
**Reports to:** Head of Personnel
**Duties:** Make sure people don't jump the kitchen counter, stop Chapel vandalism, check bargoers' IDs, prevent the dreaded "food fight".
**Alternate titles:** Service Guard, Doorman, Doorwoman, Service Guard Cadet, Civil Protection Officer, Public Peacekeeper

---

## Engineering

### Station Engineer
**Reports to:** Chief Engineer
**Duties:** Start the Supermatter, wire the solars, repair station hull and wiring damage.
**Alternate titles:** Electrician, Damage Control Technician, Engine Technician, EVA Technician, Mechanic, Architect, Structural Engineer, Electrical Engineer, Apprentice Engineer

### Atmospheric Technician
**Reports to:** Chief Engineer
**Duties:** Ensure the air is breathable on the station, fill oxygen tanks, fight fires, purify the air.
**Alternate titles:** Atmospheric Trainee, Emergency Fire Technician, Fusion Reactor Operator, Gas Synthesis Technician, Nuclear Reactor Operator, Firefighter, Life Support Technician, Apprentice Atmospheric Technician

### Telecomms Specialist
**Reports to:** Chief Engineer
**Duties:** Monitor, configure, and maintain all station communications and assist with light engineering work.
**Alternate titles:** Wireless Operator, Network Engineer, Sysadmin, Telecomms Technician, Tram Technician

---

## Medical

### Medical Doctor
**Reports to:** Chief Medical Officer
**Duties:** Save lives, run around the station looking for victims, scan everyone in sight.
**Alternate titles:** General Practitioner, Medical Resident, Nurse, Physician, Surgeon, Medical Student, Clinician, Physician Assistant, Emergency Physician, Registered Nurse, Theoretical Physician

### Chemist
**Reports to:** Chief Medical Officer
**Duties:** Supply the doctors with chemicals, make medicine, cook up sketchy substances in the comfort of a fully reinforced room.
**Alternate titles:** Registered Pharmacist, Clinical Pharmacist, Assistant Pharmacist, Chemical Engineer, Pharmacist, Pharmacologist, Trainee Pharmacist

### Paramedic
**Reports to:** Chief Medical Officer
**Duties:** Run around the station looking for patients, respond to emergencies, give patients a roller bed ride to medbay.
**Alternate titles:** Emergency Medical Technician, Search and Rescue Technician, Trauma Team Responder, Emergency Medical Responder

### Virologist
**Reports to:** Chief Medical Officer
**Duties:** Study the effects of various diseases and synthesize a vaccine for them. Engineer beneficial viruses.
**Alternate titles:** Epidemiologist, Microbiologist, Pathologist, Junior Pathologist

### Coroner
**Reports to:** Chief Medical Officer
**Duties:** Perform autopsies whenever needed, update medical records accordingly, apply formaldehyde.
**Alternate titles:** Forensic Pathologist, Funeral Director, Medical Examiner, Mortician, Undertaker

### Psychologist
**Reports to:** the Head of Personnel and the Chief Medical Officer *(paid out of the Service budget, but medically supervised)*
**Duties:** Advocate sanity, self-esteem, and teamwork in a station staffed with headcases.
**Alternate titles:** Counsellor, Psychiatrist, Therapist

---

## Science

### Scientist
**Reports to:** Research Director
**Duties:** Do experiments, perform research, feed the slimes, make bombs.
**Alternate titles:** Anomalist, Circuitry Designer, Cytologist, Graduate Student, Lab Technician, Ordnance Technician, Plasma Researcher, Resonance Researcher, Theoretical Physicist, Xenoarchaeologist, Xenobiologist, Research Assistant

### Roboticist
**Reports to:** Research Director
**Duties:** Build and repair the AI and cyborgs, create mechs.
**Alternate titles:** Biomechanical Engineer, Cyberneticist, Mech Fabrication Specialist, Machinist, Mechatronic Engineer, Apprentice Roboticist

### Geneticist
**Reports to:** Research Director
**Duties:** Alter genomes, turn monkeys into humans (and vice-versa), and make DNA backups.
**Alternate titles:** Molecular Biologist, Gene Scientist, Gene Analyzer, Gene Tailor, Mutation Researcher, Genetic Engineer

---

## Cargo / Supply

### Cargo Technician
**Reports to:** Quartermaster
**Duties:** Distribute supplies to the departments that ordered them, collect empty crates, load and unload the supply shuttle, ship bounty cubes.
**Alternate titles:** Warehouse Technician, Commodities Trader, Deck Worker, Inventory Associate, Mailman, Cargo Associate, Mail Carrier, Receiving Clerk, Shipping Associate, Union Associate

### Shaft Miner
**Reports to:** Quartermaster
**Duties:** Travel to strange lands, mine ores, meet strange creatures, kill them for their gold.
**Alternate titles:** Union Miner, Excavator, Drill Technician, Prospector, Ore Excavation Specialist, Spelunker, Apprentice Miner

### Bitrunner
**Reports to:** Quartermaster
**Duties:** Surf the virtual domain for gear and loot, decrypt your rewards on station.
**Alternate titles:** Bitdomain Technician, Data Retrieval Specialist, Netdiver, Pod Jockey, Union Bitrunner, Junior Runner

### Explorer
**Reports to:** Quartermaster
**Duties:** Explore deep space. Partake in the Gateway program. Meet the strangest people. Acquire rare loot.
**Alternate titles:** none

### Cargo Gorilla *(station-trait role — not always available)*
**Reports to:** Quartermaster
**Duties:** Assist the supply department by moving freight and disposing of unwanted fruits.
**Alternate titles:** none

---

## Service

### Bartender
**Reports to:** Head of Personnel
**Duties:** Serve booze, mix drinks, keep the crew drunk.
**Alternate titles:** Barman, Barmaid, Barista, Bar Manager, Beverage Architect, Barkeeper, Mixologist

### Cook
**Reports to:** Head of Personnel
**Duties:** Serve food, cook meat, keep the crew fed.
**Alternate titles:** Butcher, Line Cook, Chef, Culinary Artist, Sous-Chef, Chef's Apprentice, Baker, Junior Chef

### Botanist
**Reports to:** Head of Personnel
**Duties:** Grow plants for the cook, for medicine, and for recreation.
**Alternate titles:** Botanical Researcher, Florist, Gardener, Beekeeper, Herbalist, Hydroponicist, Mycologist, Junior Botanist

### Janitor
**Reports to:** Head of Personnel
**Duties:** Clean up trash and blood, replace broken lights, slip people over.
**Alternate titles:** Concierge, Custodial Technician, Rat Catcher, Pest Control Technician, Custodian, Maid, Maintenance Technician, Sanitation Technician

### Curator
**Reports to:** Head of Personnel
**Duties:** Read and write books and hand them to people, stock bookshelves, report on station news.
**Alternate titles:** Archivist, Conservator, Journalist, Librarian, Scholar

### Chaplain
**Reports to:** Head of Personnel
**Duties:** Hold services and funerals, cremate people, preach your religion, protect the crew against cults.
**Alternate titles:** High Priest, High Priestess, Imam, Magister, Monk, Nun, Oracle, Preacher, Priest, Priestess, Pontifex, Rabbi, Reverend, Shrine Maiden, Shrine Guardian, Shaman, Acolyte

### Lawyer
**Reports to:** Head of Personnel
**Duties:** Advocate for prisoners, create law-binding contracts, ensure Security is following protocol and Space Law.
**Alternate titles:** Barrister, Defense Attorney, Sophont Resources Agent, Legal Clerk, Prosecutor, Attorney At Law, General Counsel, Corporate Attorney, Public Defender, Crew Advocate

### Barber
**Reports to:** Head of Personnel
**Duties:** Run your salon and meet the crew's sanitary needs — hair cutting, massaging and more.
**Alternate titles:** Aethestician, Colorist, Salon Manager, Salon Technician, Stylist

### Clown
**Reports to:** Head of Personnel
**Duties:** Entertain the crew, make bad jokes, go on a holy quest to find bananium, HONK!
**Alternate titles:** Comedian, Jester, Joker, Prankster

### Mime
**Reports to:** Head of Personnel
**Duties:** ...
**Alternate titles:** Mummer, Pantomimist

---

## Silicon

### AI
**Reports to:** your laws
**Duties:** Assist the crew, follow your laws, coordinate your cyborgs.
**Alternate titles:** Automated Overseer, Station Intelligence, Site Intelligence

### Cyborg
**Reports to:** your laws and the AI
**Duties:** Assist the crew, follow your laws, obey your AI.
**Alternate titles:** Android, Robot

### Human AI *(station-trait role — not always available)*
**Reports to:** the Captain, Research Director, and your lawset
**Duties:** Assist the crew, open airlocks, follow your lawset, and coordinate your cyborgs.
**Alternate titles:** none

---

## Unassigned / Civilian

### Assistant
**Reports to:** absolutely everyone
**Duties:** Get your space legs, assist people, ask the HoP to give you a job. No department access and no formal responsibilities.
**Alternate titles:** Artist, Businessman, Businesswoman, Civilian, Entertainer, Freelancer, Tourist, Trader, Off-Duty Crew, Off-Duty Staff, Colonist, Contractor, Visitor, Traveler

### Prisoner
**Reports to:** the security team
**Duties:** Keep yourself occupied in permabrig.
**Alternate titles:** Convict, Minimum Security Prisoner, Medium Security Prisoner, Maximum Security Prisoner, SuperMax Security Prisoner, Protective Custody Prisoner, Psychiatric Hold Prisoner
