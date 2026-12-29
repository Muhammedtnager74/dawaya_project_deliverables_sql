# Dawaya Pharmacy: Flat File to PostgreSQL

A 3NF PostgreSQL database built from `data/flat_sales_export.csv` (1 July to 30 September 2026).

## Run

From this folder, with PostgreSQL running (tested on PostgreSQL 16):

```bash
createdb -U postgres dawaya
psql -U postgres -v ON_ERROR_STOP=1 -d dawaya -f scripts/schema.sql
psql -U postgres -v ON_ERROR_STOP=1 -d dawaya -f scripts/seed.sql
psql -U postgres -v ON_ERROR_STOP=1 -d dawaya -f scripts/queries.sql
```

`schema.sql` drops and recreates the project tables. The "does not exist, skipping" notices on a first run are expected.
Run `seed.sql` once after each `schema.sql`.

## Contents

- `scripts/`: schema, data load and the 10 queries
- `docs/`: PDF report, data dictionary, business questions
- `data/`: the original export (unchanged)
