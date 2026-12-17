---
name: new-adr
description: Write a new Architecture Decision Record in docs/adr using the ADR-NNN-slug naming and update the index. Use when a design decision is made, a mandated library or baseline must change, or the owner asks to record a decision.
---

# Write an ADR

1. Read `docs/adr/README.md`. Take the next free number in the single sequence
   (ADR-004 and ADR-005 exist in the spec; ADR-006 and ADR-007 are reserved for
   versioned authorization and the transactional pipeline).
2. Create `docs/adr/ADR-NNN-<kebab-slug>.md` from `docs/adr/TEMPLATE.md`.
3. Status is `Proposed` unless the owner has approved it in writing; then
   `Accepted (YYYY-MM-DD, owner)`. Never mark an ADR accepted on your own.
4. Fill every section. Link spec modules, decision IDs (P*, GA-*, AM-*) and the
   acceptance criteria (AC-*) that prove it. State what it supersedes.
5. Add a row to the index table in `docs/adr/README.md`.
6. If it supersedes an ADR, set that ADR's status to `Superseded by ADR-NNN`.
7. If the decision changes the spec baseline, say so in the PR: the owner must
   approve a new spec version as well.
