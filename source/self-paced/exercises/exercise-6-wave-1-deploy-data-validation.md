# Exercise 6: Wave 1, Deploy, Data and Validation

- **Time:** 40 min
- **Tasks:** 5
- **Where you work:** Snowflake AIM app and Terminal

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "I do not care that it deployed. I care that every row is there." (Head of Data)

| Before | After |
|---|---|
| Manual DDL, hand-written copy jobs, spot checks | Ordered deploy, a data copy and a full source-versus-target validation |

## What You'll Build

The database, schemas and 10 tables plus `etl_logs` in Snowflake, with all **185 rows** copied and validated.

![Wave 1: deploy, fix, copy, validate](images/09-wave1.png)

```mermaid
graph LR
  D[Deploy db, schemas, tables] --> F{Country fails?}
  F -- fix --> R[Redeploy Country] --> C[Copy 11 tables] --> V[Validate 185/185] --> S[Save to main]
  style V fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Deploy in dependency order

1. Mark the phase.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh && bash 04_usage.sh mark wave1
   ```

2. Answer AIM:

| AIM asks | You answer |
|---|---|
| How would you like to proceed with wave 1? | **Database, schemas, then tables** |

## Task 2: Fix `Country`

AIM reports that **`TastyBytes.Country` failed to deploy**. The converter turned the untyped computed column `DisplayName` into `CHAR(1)`, which cannot hold the values (K-13).

1. Type this to AIM:

   > Yes, fix Country: make DisplayName a VARCHAR(9) computed column, redeploy it, then continue.

2. Confirm the fix from your terminal. This is read-only.

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -q "SELECT column_name, data_type, character_maximum_length FROM <% db %>.INFORMATION_SCHEMA.COLUMNS WHERE table_schema='TASTYBYTES' AND table_name='COUNTRY' AND column_name='DISPLAYNAME'"
   ```

   **Expected:** `DISPLAYNAME | TEXT | 9`.

## Task 3: Copy and validate the data

1. Answer AIM:

| AIM asks | You answer |
|---|---|
| Copy the rows of these 11 tables now? | **Yes, copy the data** |
| Validate the 11 copied tables now? | **Yes, validate the data** |
| Save the completed objects and continue? | **Save and continue** (commits to `main`) |

2. Know what is happening. AIM's local orchestrator reads SQL Server through ODBC and writes to Snowflake, then compares both sides. This runs ~14,000 small queries and takes a few minutes with little visible progress.

## Task 4: Check the row counts yourself

1. Count the rows in the ten source tables.

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/rowcounts.sql
   ```

**Expected:**

| Table | Rows |
|---|---|
| COUNTRY | 8 |
| CITY | 12 |
| FOODTRUCK | 12 |
| MENU | 12 |
| MENUITEM | 26 |
| CUSTOMER | 15 |
| ORDERHEADER | 25 |
| ORDERDETAIL | 39 |
| INVENTORY | 16 |
| EMPLOYEESHIFT | 20 |
| **Total** | **185** |

- `DAILYSALESAGG` is empty until the SSIS package runs (Exercise 8).
- `etl_results.etl_logs` holds 1 row of its own.

## Task 5: Record the phase

1. Mark it done.

   ```bash
   bash 04_usage.sh mark wave1-done
   ```

## Verify

- [ ] `DISPLAYNAME` is `VARCHAR(9)`
- [ ] The ten source tables sum to 185 rows
- [ ] AIM's validation reports all tables passing
- [ ] The AIM project has a new git commit:

```bash
git -C "$PROJECT_DIR" log --oneline | head -3
```

## Troubleshooting

- *The copy fails with an ODBC error.* Repair ODBC, then tell AIM `continue`:

   ```bash
   bash 05_warmup.sh --stage odbc --fix
   ```

- *Row counts are doubled.* A re-run used *Append*. Choose **Replace them (full-replace)** and copy again.
- *Counts come back empty.* Run the row-count script again; it uses `COUNT(*)`, not table statistics.

## Reference metrics

- About 4.11 AI credits for deploy, data and validation in the author's run.
- The whole lab used about 2.43 warehouse credits over about 14,000 small queries on one warehouse.

## Summary

- **You built:** a deployed schema with 185 validated rows.
- **Next:** [Exercise 7](#exercise-7-tests-view-function-procedure)
