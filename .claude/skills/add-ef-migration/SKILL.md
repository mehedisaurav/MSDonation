---
name: add-ef-migration
description: Create and review an EF Core code-first migration for MSDonation-owned tables (entity configuration, migration, idempotent script, integration test). Use when an entity or schema change is needed.
---

# Add an EF Core migration

## 1. Model the change

- Entity in `MSDonation.Domain` (no EF attributes); configuration in
  `src/Infrastructure/MSDonation.Infrastructure/Persistence/Configurations/<Entity>Configuration.cs`.
- Explicit key, FKs, delete behaviour, unique constraints and indexes.
- Identity tables keep the `usr_` names and Guid keys. Application relationship
  entities use a single surrogate PK plus a unique index on the FK pair (ADR-005).
- `rowversion` concurrency token on owned entities that are updated concurrently.
- Money `decimal(19,4)`; timestamps UTC with `Utc` suffix.
- Never migrate a table that belongs to `Infrastructure.Data.Generated`.

## 2. Expand only

Each migration must work with the previous release *(proposed AM-12)*: add
nullable columns or columns with defaults, new tables, new indexes. Drops, renames
and NOT NULL tightening go in a later release as a separate contract step.

## 3. Generate

```bash
dotnet ef migrations add <PascalCaseName> \
  --project src/Infrastructure/MSDonation.Infrastructure \
  --startup-project src/Presentation/MSDonation.Web \
  --output-dir Persistence/Migrations
dotnet ef migrations script --idempotent \
  --project src/Infrastructure/MSDonation.Infrastructure \
  --startup-project src/Presentation/MSDonation.Web \
  -o artifacts/migrations/<PascalCaseName>.sql
```

## 4. Review

Read the generated migration and SQL. Check for unintended drops, table rebuilds,
missing indexes on FKs, and data loss. Then run the `sql-reviewer` agent on it.

## 5. Test

Add or extend an integration test (Testcontainers SQL Server) that applies all
migrations to an empty database and asserts the new constraints (unique pair,
FK, concurrency conflict → 409 where relevant).

Never run `dotnet ef database update` against anything but a local dev database.
Production migrations are applied by a separate deployment identity from the
reviewed script.
