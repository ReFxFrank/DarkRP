# meridian/sql — versioned schema

Migrations are plain SQL files named `NNN_description.sql` (e.g. `001_create_heat.sql`),
applied strictly in filename order. An applied-migrations table records which have run,
so a restart never re-applies one. The migration runner lands with the first persistent
feature (no schema exists yet as of Phase 0).

Rules:

- Never edit an applied migration — add a new one.
- One concern per file.
- Every table prefixed `meridian_`.
