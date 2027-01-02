# Station lore — the employers

Nanotrasen owns this station. Roughly a quarter of the people aboard work for them. The rest work
for contractors, and those contractors have their own interests, their own internal hierarchies,
and their own reasons to be here.

These documents describe what each company is *like* — enough that somebody writing a job
description, an examine string, or a piece of station paperwork can tell whether what they've
written fits, without having to ask.

## The companies

| Document | Department | Character in one line |
|---|---|---|
| [nanotrasen.md](nanotrasen.md) | Command, Science | The client, not the operator — and internally two companies |
| [acrux.md](acrux.md) | Medical | A credentialing institution that happens to run a medbay |
| [auri-private-security.md](auri-private-security.md) | Security | Locals policing locals on behalf of outsiders |
| [emberline-reactorworks.md](emberline-reactorworks.md) | Engineering | Irreplaceable, underpaid, and aware of both |
| [auri-orbital-freight.md](auri-orbital-freight.md) | Supply | Traders who happen to hold a supply contract |
| [independent.md](independent.md) | Service | The only people aboard who can leave |

## The three things that make this setting work

**1. Employment is split, so conflict is structural.** Medical genuinely has different
institutional interests from Engineering. Nobody has to be a villain for a scene to happen.

**2. Contracts come up for renewal.** This is what keeps split employment from becoming a station
full of departments refusing to help each other. Companies compete to *look good*, which mostly
means doing the job well and visibly. Conflict is competitive, not adversarial.

**3. Class runs crossways to employment.** Where someone is from is a separate axis from who pays
them, and the two don't line up:

| Class | Where from | Who |
|---|---|---|
| Administrative | nowhere in particular | NT Command |
| Credentialed | the academic worlds | NT Science, Acrux clinicians, Brig Physician, Curator |
| Local | the Auri system | Auri PS, Emberline, the deck, most of Service |
| Itinerant | the rigs | extraction crews |
| Outside | elsewhere, or nowhere | Chaplain, independents |

The command table has three of these classes sitting at it. The Chief Engineer and the
Superintendent came up through local subcontractors; the Research Director and Chief Medical
Officer are academic imports; the Captain is an administrator. None of them are from the same
world as each other.

## Writing against these documents

- **Additive, not replacement.** This codebase is a tg downstream — most content was written for a
  setting with one employer. Reinterpret it, don't rewrite it. `employers.dm` is the model: it
  didn't replace tg's Medical Doctor, it attached a company to the ID card.
- **One company at a time.** Each doc is independently ownable; contributions to different
  companies won't collide.
- **You do not need to know DM to work on this.** Job descriptions, examine text, paperwork,
  announcements — most of what's left is writing.

## Status

All six documents are **drafts**. Each one ends with a status note separating what's established in
`code/datums/employers.dm` from what's proposed characterisation, and flagging what it depends on.

Two things are known-unresolved:

1. **Auri Private Security's origin.** These docs say local firm; a comment in `employers.dm` says
   Nanotrasen spinoff. The code comment should be corrected — "Auri" is the system the station
   orbits, which is why two unrelated companies share the name.
2. **The language refactor is in progress.** Language count, fluency bands, and the names of
   individual languages are all still open. These documents describe the *shape* of class
   boundaries rather than specific allocations, so they should mostly survive that landing
   differently — but every language claim in them is provisional.
