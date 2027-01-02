# Job Datums by Department

A complete aggregation of every `/datum/job` in the codebase, grouped by department, with
positions, title, alternate titles, allowed rank titles, and type paths. Map restrictions are
ignored (0-slot and event/merchant jobs are included).

**Positions** are shown as **spawn / total** (`-1` = unlimited). **Rank options** are the
`allowed_ranks` resolved to their in-game `mil_rank` display names (branch → ranks); these only
exist on the Torch roster, which uses the branch/rank system.

This fork compiles the **Torch** map, whose files in `maps/torch/job/` re-open and override the
core `/datum/job/*` type paths (new titles/positions/ranks) **and** add Torch-only jobs. The core
`code/game/jobs/job/` definitions (Section 2) are the generic tg-style defaults that Torch replaces —
included here for completeness.

---

## 1. Torch crew roster (`maps/torch/job/`)

The active manifest on this map. Dept heads carry `COM` plus their department flag.

### Command (`COM`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Commanding Officer | `/datum/job/captain` | 1 / 1 | — | EC: Captain |
| Executive Officer | `/datum/job/hop` | 1 / 1 | — | EC: Commander · Fleet: Lieutenant Commander, Commander |

### Support (`SPT`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| SolGov Representative | `/datum/job/representative` | 1 / 1 | — | SolGov: SolGov Representative |
| Senior Enlisted Advisor | `/datum/job/sea` | 1 / 1 | — | Fleet: Senior Chief Petty Officer, Command Master Chief Petty Officer, Master Chief Petty Officer |
| Bridge Officer | `/datum/job/bridgeofficer` | 3 / 3 | — | EC: Ensign · Fleet: Ensign |
| Workplace Liaison | `/datum/job/liaison` | 1 / 1 | Corporate Liaison, Union Representative, Corporate Representative, Corporate Executive | Civilian: Contractor |

### Security (`SEC`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Chief of Security | `/datum/job/hos` | 1 / 1 | — | EC: Lieutenant · Fleet: Sub-lieutenant, Lieutenant |
| Brig Chief | `/datum/job/warden` | 1 / 1 | — | EC: Chief Explorer · Fleet: Petty Officer First Class, Chief Petty Officer, Senior Chief Petty Officer |
| Forensic Technician | `/datum/job/detective` | 1 / 1 | Criminal Investigator | Fleet: Crewman, PO3, PO2 · EC: Explorer, Senior Explorer · Civilian: Contractor · SolGov: SFP Agent |
| Master at Arms | `/datum/job/officer` | 4 / 4 | — | EC: Explorer · Fleet: Crewman, PO3, PO2 |

### Medical (`MED`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Chief Medical Officer | `/datum/job/cmo` | 1 / 1 | — | Fleet: Lieutenant, Lieutenant Commander · EC: Lieutenant |
| Physician | `/datum/job/senior_doctor` | 2 / 2 | Surgeon | EC: Ensign · Fleet: Ensign, Sub-lieutenant · Civilian: Contractor |
| Medical Resident | `/datum/job/junior_doctor` | 1 / 1 | — | EC: Ensign · Fleet: Ensign · Civilian: Contractor |
| Medical Technician | `/datum/job/doctor` | 3 / 3 | Paramedic, Corpsman | EC: Explorer, Senior Explorer · Fleet: Crewman, PO3, PO2, PO1 · Civilian: Contractor |
| Trainee Medical Technician | `/datum/job/medical_trainee` | 1 / 1 | Corpsman Trainee | EC: Explorer · Fleet: Crewman Apprentice |
| Pharmacist | `/datum/job/chemist` | 1 / 1 | Chemist | EC: Ensign · Fleet: Ensign · Civilian: Contractor |
| Counselor | `/datum/job/psychiatrist` | 1 / 1 | Psychiatrist, Psychologist, Mentalist | Civilian: Contractor · Fleet: Ensign · EC: Ensign |

### Engineering (`ENG`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Chief Engineer | `/datum/job/chief_engineer` | 1 / 1 | — | EC: Lieutenant · Fleet: Sub-lieutenant, Lieutenant |
| Senior Engineer | `/datum/job/senior_engineer` | 1 / 1 | — | EC: Chief Explorer · Fleet: Petty Officer First Class, Chief Petty Officer, Senior Chief Petty Officer |
| Engineer | `/datum/job/engineer` | 6 / 6 | Engine Technician, Damage Control Technician, Electrician, Atmospheric Technician | Fleet: Crewman, PO3, PO2 · EC: Explorer, Senior Explorer · Civilian: Contractor |
| Engineer Trainee | `/datum/job/engineer_trainee` | 2 / 2 | — | EC: Explorer · Fleet: Crewman Apprentice |
| Roboticist (`ENG\|ROB`) | `/datum/job/roboticist` | 2 / 2 | Mechsuit Technician | Fleet: PO2 · EC: Senior Explorer · Civilian: Contractor |

### Science (`SCI`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Chief Science Officer | `/datum/job/rd` | 1 / 1 | — | EC: Lieutenant |
| Senior Researcher | `/datum/job/senior_scientist` | 1 / 1 | Research Supervisor | EC: Ensign |
| Scientist | `/datum/job/scientist` | 6 / 6 | Xenoarcheologist, Anomalist, Researcher, Xenobiologist, Xenobotanist | EC: Ensign · Civilian: Contractor · SolGov: Government Scientist |
| Research Assistant | `/datum/job/scientist_assistant` | 4 / 4 | Testing Assistant, Intern, Clerk, Field Assistant | EC: Explorer, Senior Explorer · Civilian: Contractor · SolGov: Government Scientist |

### Exploration (`EXP`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Pathfinder | `/datum/job/pathfinder` | 1 / 1 | — | EC: Ensign |
| Shuttle Pilot | `/datum/job/nt_pilot` | 1 / 1 | — | Civilian: Contractor · EC: Chief Explorer · Fleet: PO1, Chief Petty Officer |
| Explorer | `/datum/job/explorer` | 5 / 5 | — | EC: Explorer, Senior Explorer |

### Supply (`SUP`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Deck Chief | `/datum/job/qm` | 1 / 1 | — | Fleet: PO1, Chief Petty Officer, Senior Chief Petty Officer · EC: Chief Explorer |
| Deck Technician | `/datum/job/cargo_tech` | 3 / 3 | — | Fleet: Crewman Apprentice, Crewman, PO3 · EC: Explorer · Civilian: Contractor |
| Prospector | `/datum/job/mining` | 2 / 2 | Drill Technician, Shaft Miner, Salvage Technician | Civilian: Contractor |

### Service (`SRV`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Chief Steward | `/datum/job/chief_steward` | 1 / 1 | — | EC: Chief Explorer · Fleet: Chief Petty Officer, Petty Officer First Class |
| Chaplain | `/datum/job/chaplain` | 1 / 1 | — | Civilian: Contractor · Fleet: Ensign, Sub-lieutenant · EC: Ensign |
| Sanitation Technician | `/datum/job/janitor` | 2 / 2 | Custodian, Janitor | Civilian: Contractor · Fleet: Crewman Apprentice, Crewman, PO3 · EC: Explorer |
| Steward | `/datum/job/chef` | 2 / 2 | Bartender, Cook, Culinary Specialist | Civilian: Contractor · EC: Explorer, Senior Explorer · Fleet: Crewman Apprentice, Crewman, PO3, PO2 |
| Crewman | `/datum/job/crew` | 5 / 5 | — | EC: Explorer · Fleet: Crewman Apprentice, Crewman, PO3 |

### Civilian (`CIV`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| Passenger | `/datum/job/assistant` | -1 / -1 | Journalist, Historian, Botanist, Investor, Naturalist, Ecologist, Entertainer, Independent Observer, Sociologist, Trainer | Civilian: Civilian, Contractor |
| Merchant | `/datum/job/merchant` | 2 / 2 | — | Civilian: Civilian · Alien: Alien |

### Silicon / Misc (`MSC`)
| Title | Type path | Positions | Alt titles | Rank options |
|---|---|---|---|---|
| AI | `/datum/job/ai` | 0 / 0 | — | Civilian: Synthetic |
| Robot | `/datum/job/cyborg` | 3 / 3 | *(from `SSrobots`)* | Civilian: Synthetic |

---

## 2. Core / base job definitions (`code/game/jobs/job/`)

Generic tg-style defaults. On the Torch map these type paths are overridden by Section 1, so the
titles/positions below are the pre-override values. No branch/rank data (rank options are `—`).

### Command (`COM`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Captain | `/datum/job/captain` | 1 / 1 | — |
| Head of Personnel (`COM\|CIV`) | `/datum/job/hop` | 1 / 1 | — |

### Security (`SEC`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Head of Security | `/datum/job/hos` | 1 / 1 | — |
| Warden | `/datum/job/warden` | 1 / 1 | — |
| Detective | `/datum/job/detective` | 2 / 2 | Forensic Technician |
| Security Officer | `/datum/job/officer` | 4 / 4 | Junior Officer |

### Medical (`MED`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Chief Medical Officer | `/datum/job/cmo` | 1 / 1 | — |
| Medical Doctor | `/datum/job/doctor` | 3 / 5 | Surgeon, Emergency Physician, Nurse, Virologist |
| Pharmacist | `/datum/job/chemist` | 2 / 2 | — |
| Geneticist | `/datum/job/geneticist` | 0 / 0 | — |
| Psychiatrist | `/datum/job/psychiatrist` | 1 / 1 | — |
| Paramedic | `/datum/job/Paramedic` | 2 / 2 | Emergency Medical Technician |

### Engineering (`ENG`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Chief Engineer | `/datum/job/chief_engineer` | 1 / 1 | — |
| Engineer | `/datum/job/engineer` | 7 / 8 | Maintenance Technician, Engine Technician, Electrician, Atmospheric Technician |

### Science (`SCI`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Chief Science Officer | `/datum/job/rd` | 1 / 1 | — |
| Scientist | `/datum/job/scientist` | 3 / 5 | Xenoarcheologist, Anomalist, Phoron Researcher |
| Xenobiologist | `/datum/job/xenobiologist` | 2 / 3 | Xenobotanist |
| Roboticist | `/datum/job/roboticist` | 2 / 2 | Biomechanical Engineer, Mechatronic Engineer |

### Supply / Cargo (`SUP`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Quartermaster | `/datum/job/qm` | 1 / 1 | — |
| Cargo Technician | `/datum/job/cargo_tech` | 2 / 2 | — |
| Shaft Miner | `/datum/job/mining` | 3 / 3 | Drill Technician, Prospector |

### Service (`SRV`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Chef | `/datum/job/chef` | 2 / 2 | Cook |
| Gardener | `/datum/job/hydro` | 1 / 2 | Hydroponicist |
| Janitor | `/datum/job/janitor` | 1 / 1 | Custodian, Sanitation Technician |

### Civilian (`CIV`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Librarian | `/datum/job/librarian` | 1 / 1 | Journalist |
| Chaplain | `/datum/job/chaplain` | 1 / 1 | — |
| Assistant | `/datum/job/assistant` | -1 / -1 | Technical Assistant, Medical Intern, Research Assistant, Visitor |

### Support (`SPT`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| Internal Affairs Agent | `/datum/job/lawyer` | 2 / 2 | — |

### Silicon / Misc (`MSC`)
| Title | Type path | Positions | Alt titles |
|---|---|---|---|
| AI | `/datum/job/ai` | — / 0 | — |
| Robot | `/datum/job/cyborg` | 2 / 2 | *(from `SSrobots`)* |

---

## 3. Away-site / submap jobs (`/datum/job/submap`)

Not part of the crew manifest — spawned into away sites and random ruins. No branch/rank data.

| Title | Type path | Positions | Source |
|---|---|---|---|
| Survivor (base) | `/datum/job/submap` | 4 | `code/modules/submaps/submap_job.dm` |
| Independant Captain | `/datum/job/submap/bearcat_captain` | 1 | `maps/away/bearcat/bearcat_jobs.dm` |
| Independant Crewman | `/datum/job/submap/bearcat_crewman` | 3 | `maps/away/bearcat/bearcat_jobs.dm` |
| Qrri-Vuxix | `/datum/job/submap/skrellscoutship_crew/leader` | 1 | `maps/away/skrellscoutship/skrellscoutship.dm` |
| Qrri-Zuumqix | `/datum/job/submap/skrellscoutship_crew` | 5 | `maps/away/skrellscoutship/skrellscoutship.dm` |
| Shoal Scavenger | `/datum/job/submap/voxship_vox` | 2 | `maps/away/voxship/voxship_jobs.dm` |
| Shoal Biotechnician | `/datum/job/submap/voxship_vox/doc` | 1 | `maps/away/voxship/voxship_jobs.dm` |
| Shoal Technician | `/datum/job/submap/voxship_vox/engineer` | 1 | `maps/away/voxship/voxship_jobs.dm` |
| Quill | `/datum/job/submap/voxship_vox/quill` | 1 | `maps/away/voxship/voxship_jobs.dm` |
| Salvage Pilot | `/datum/job/submap/scavver_pilot` | 1 | `maps/away/scavver/scavver_gantry_jobs.dm` |
| Salvage Doctor | `/datum/job/submap/scavver_doctor` | 1 | `maps/away/scavver/scavver_gantry_jobs.dm` |
| Salvage Engineer | `/datum/job/submap/scavver_engineer` | 2 | `maps/away/scavver/scavver_gantry_jobs.dm` |
| Ship Colonist | `/datum/job/submap/colonist2` | 4 | `maps/random_ruins/exoplanet_ruins/playablecolony2/playablecolony2.dm` |
| Colonist | `/datum/job/submap/colonist` | 4 | `maps/random_ruins/exoplanet_ruins/playablecolony/playablecolony.dm` |
| Stranded Survivor | `/datum/job/submap/pod` | 2 | `maps/random_ruins/exoplanet_ruins/crashed_pod/crashed_pod.dm` |

---

## Rank reference (`maps/torch/torch_ranks.dm`)

Abbreviations used above, resolved to `mil_rank` names.

**Fleet (SCGF):** e2 Crewman Apprentice · e3 Crewman · e4 PO3 (Petty Officer Third Class) ·
e5 PO2 (Second Class) · e6 PO1 (First Class) · e7 Chief Petty Officer · e8 Senior Chief Petty Officer ·
e9 Master Chief Petty Officer · e9_alt1 Command Master Chief Petty Officer · o1 Ensign ·
o2 Sub-lieutenant · o3 Lieutenant · o4 Lieutenant Commander · o5 Commander · o6 Captain

**Expeditionary Corps (SCGEC):** e3 Explorer · e5 Senior Explorer · e7 Chief Explorer ·
o1 Ensign · o3 Lieutenant · o5 Commander · o6 Captain

**Civilian:** Civilian · Contractor · Synthetic

**SolGov:** SolGov Representative · SFP Agent · Government Scientist

**Alien:** Alien

---

### Totals
- Torch crew roster: **30** jobs across `COM, SPT, SEC, MED, ENG, SCI, EXP, SUP, SRV, CIV, MSC`.
- Core/base definitions: **27** jobs (generic, overridden by Torch on this map).
- Away-site / submap jobs: **15**.
- The abstract base `/datum/job` (title `"NOPE"`) is not counted.
