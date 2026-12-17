# Plans

Two kinds of plan live here:

- **Phase plans** (`phase-N.md`): one per implementation phase from spec Module 19.
  Each has a goal, scope and non-goals, tasks as checkboxes, acceptance criteria
  (AC-*), exit evidence and open questions. Claude reads the current plan before
  starting work and ticks tasks as they finish. Ask Claude to draft the next plan
  from the spec when a phase closes; the owner approves it before work starts.
- **The Claude setup roadmap** (below): when to add each piece of the Claude Code
  setup. The structure grows with the code, so add a piece only when the stage
  needs it.

## Claude setup roadmap

Stages are named A–D so they don't clash with the spec's Phase 0–7 numbers. The
mapping to spec phases is shown on each stage.

### Stage A: Phase 0 proof (now, Gate B)

- [x] Root `CLAUDE.md`, folder `CLAUDE.md` files for Application, Web and ClientApp
- [x] `.claude/settings.json` with allowed commands, secret-file denies and the `dotnet format` hook
- [x] Edits to the generated client `api-client.ts` blocked (deny rule in `settings.json`)
- [x] Skills: `add-cqrs-feature`, `add-ef-migration`, `new-adr`, `angular-feature`
- [x] Agents: `security-reviewer`, `sql-reviewer`
- [x] `docs/adr/README.md` index and `TEMPLATE.md`; `docs/plans/phase-0.md`
- [ ] Merge PR 2
- [ ] Owner decides on the V1.2 amendments AM-01–14
- [ ] Each accepted amendment gets its ADR (`new-adr` skill) and loses its *(proposed)* tag in `CLAUDE.md` and the folder files
- [ ] Owner decides OD-01 (organization/scope model); record it as an ADR and update "Open decisions" in `CLAUDE.md`
- [ ] Scaffold the solution and the Angular app so every command in `CLAUDE.md` runs
- [ ] Commit the spec to `docs/spec/` and ADR-004/005 to `docs/adr/` at finalize

### Stage B: V1 foundation (spec Phases 1–5: auth, roles, sessions, Angular shell)

- [ ] `docs/plans/phase-1.md` (then one plan per phase as each starts)
- [ ] Skill `add-permission`: permission constant in Shared, catalog sync, policy, tests
- [ ] Agent `test-writer`: writes unit and Testcontainers integration tests for a change
- [ ] Hook (Stop event) that runs `dotnet build -warnaserror` before Claude finishes a turn
- [ ] `src/Infrastructure/MSDonation.Infrastructure/CLAUDE.md` once it has code (EF configurations, Identity, sessions)
- [ ] `src/Core/MSDonation.Domain/CLAUDE.md` once it has code (no EF/HTTP/Identity references)

### Stage C: donation domain (after V1, once a feature spec is approved)

Starts only when an approved feature spec exists and OD-01 is decided.

- [ ] Money rules in `src/Core/MSDonation.Domain/CLAUDE.md`: decimal precision, rounding, currency, Zakat calculation rules
- [ ] Skill `add-donation-type` (Zakat, Sadaqah, Fitrana, general)
- [ ] Skill `financial-report`
- [ ] Agent `finance-reviewer`: checks money logic, idempotency, reversals, AC-45
- [ ] If OD-01 chose organization scoping: rule in `CLAUDE.md` that every query filters by organization, plus a check in `security-reviewer`

### Stage D: production (spec Phases 6–7, Gate C)

- [ ] Skill `release`: immutable artifact, idempotent migration script, expand-only check
- [ ] Skill `rollback`: redeploy previous artifact; backup restore only as last resort
- [ ] `docs/ops-runbook.md`: backups and restore, key escrow, outages, incident response
- [ ] CI workflow that runs the reviewer agents on each PR (Claude Code GitHub Action)

### Ongoing habits

- [ ] Add a rule to the nearest `CLAUDE.md` whenever Claude repeats a mistake
- [ ] Keep the root `CLAUDE.md` under about 150 lines; move detail into folder files or skills
- [ ] Close each phase plan by moving its open questions into ADRs
- [ ] Review skills and agents at each phase close; delete ones nobody uses
