# Exercise 2: AIM Project, Extract, Convert and SSIS

- **Time:** 25 min
- **Tasks:** 4
- **Where you work:** Terminal

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "Every AI credit we burn on work a script can do is budget we cannot spend on the hard problems." (Finance partner)

| Before | After |
|---|---|
| The AI agent does extraction and conversion | Scripts extract and convert first, at **0 AI credits**. AIM starts at *Run assessment* |

## What You'll Build

An AIM project folder with the SQL Server code extracted, the SSIS package added and everything converted to Snowflake SQL.

![Scripts convert first, for 0 AI credits](images/05-convert-pipeline.png)

```mermaid
graph LR
  P[project] --> S[source connection] --> X[extract] --> E[ssis] --> C[convert] --> B[profile bindings]
  style C fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Create the project and register the source

1. Load your variables.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh
   ```

2. Preview the steps.

   ```bash
   bash 03_aim_project.sh --dry-run
   ```

3. Run them.

   ```bash
   bash 03_aim_project.sh
   ```

**Expected:**

- project folder `tastybytes-sqlserver-to-snowflake/`
- project name `TastyBytes_<SUFFIX>_SQLServer_Migration`
- source connection `smelt-tastybytes-<suffix>` pointing at `localhost,1433` (login `demo_user`, read-only)
- connection test `Success`
- default profile `hol-<suffix>`
- `project doctor` reports 0 problems

## Task 2: Extract, add SSIS and convert

1. Run the three stages together.

   ```bash
   bash 03_aim_project.sh --stage ssis,convert,profile
   ```

2. Know why you script it instead of letting AIM do it.
   - AIM's **Migration extras** option ticks itself and cannot be reopened, so the SSIS package would be skipped silently (K-09).
   - The `ssis` stage copies `daily_sales_agg.dtsx` into `etl/ssis/`.
   - The `convert` stage runs `scai code convert -e etl/ssis`, because `scai` needs the ETL path on every run.

**Expected** (reference values from the author's run; yours should be close):

- 18 of 18 objects converted
- 269 lines
- 2 EWIs, both for `TOP PERCENT` in the view
- about 9 seconds

## Task 3: Find the missing table

The SSIS package loads `TastyBytes.DailySalesAgg`, but SMELT's DDL does not create it (K-14). The kit ships a rebuilt `CREATE TABLE`.

1. Read it.

   ```bash
   cat "$PROJECT_DIR/etl/ssis/ddl/DailySalesAgg.sql"
   ```

2. Note the full path. AIM asks for it in Exercise 8.

   ```bash
   echo "$PROJECT_DIR/etl/ssis/ddl/DailySalesAgg.sql"
   ```

## Task 4: Look at the converted code

1. List the converted objects.

   ```bash
   ls "$PROJECT_DIR"/snowflake/tastybytesdb_*/tastybytes
   ```

   You should see `table`, `view`, `function` and `procedure` folders.

2. Find the EWI in the view.

   ```bash
   grep -rn "SSC-EWI" "$PROJECT_DIR"/snowflake/tastybytesdb_*/tastybytes/view
   ```

## Verify

- [ ] `project doctor` shows 0 problems
- [ ] `etl/ssis/daily_sales_agg.dtsx` exists in the project
- [ ] Converted SQL exists under `snowflake/`
- [ ] You found the EWI in `vw_TopSellingItems`

## Troubleshooting

- *The AIM header says "No profile" or "Database Bindings: None" (K-10).* Normal before convert. The `profile` stage attaches the bindings.
- *Connection test fails.* Check the container is healthy with `docker ps`, and that `~/.snowflake/scai/connections/sqlserver.toml` has your `smelt-tastybytes-<suffix>` entry.
- *Start over.* This deletes only the local project folder:

   ```bash
   bash 03_aim_project.sh --stage clean --yes
   ```

## Reference metrics

| Metric | Value (author's run) |
|---|---|
| AI credits for extract, convert and SSIS | 0 |
| Convert time | about 9 seconds |

## Summary

- **You built:** a converted project, ready for AIM, at no AI cost.
- **Next:** [Exercise 3](#exercise-3-warm-up-and-cost-stopwatch)
