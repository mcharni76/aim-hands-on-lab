# Exercise 8: SSIS to dbt

- **Time:** 30 min
- **Tasks:** 5
- **Where you work:** Snowflake AIM app and Terminal

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "The nightly sales load is the one job nobody dares touch." (ETL owner)

| Before | After |
|---|---|
| An SSIS package that needs a Windows server and a licence | A dbt project on Snowflake, run by a task graph |

## What You'll Build

`daily_sales_agg.dtsx` converted to a deployed dbt project that loads `TastyBytes.DailySalesAgg`.

![SSIS package becomes a dbt project](images/11-ssis-to-dbt.png)

```mermaid
graph LR
  S[SSIS daily_sales_agg.dtsx] --> D[Register missing table DDL] --> T[Stabilize] --> U[Deploy helper UDF] --> C[Check data flow, 22 rows] --> A[Accept without live run]
  style A fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Stabilize the package

1. Mark the phase.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh && bash 04_usage.sh mark ssis
   ```

2. Print the DDL path that AIM will ask for.

   ```bash
   echo "$PROJECT_DIR/etl/ssis/ddl/DailySalesAgg.sql"
   ```

3. Answer AIM:

| AIM asks | You answer | Why |
|---|---|---|
| What next? | **Stabilize ETL package** | |
| `TastyBytes.DailySalesAgg` exists neither on SQL Server nor in the project | **Register its real DDL** | The table is missing from the SMELT DDL (K-14) |
| Where is the CREATE TABLE script? | Paste the path from step 2 | Created by the `ssis` stage in Exercise 2 |
| Start stabilizing the package? | **Start stabilization** | |
| Apply the column-type repair to the final model? | **Apply and deploy** | Aligns the dbt model output types with `DailySalesAgg` |

## Task 2: The helper that does not compile

AIM reports that the shared helper `BuildDbtVarsJsonUDF` will not compile on the first deploy. This is a deploy-ordering defect and the second deploy succeeds (K-15).

| AIM asks | You answer |
|---|---|
| Shared ETL helper `BuildDbtVarsJsonUDF` will not compile | **Diagnose further** |

## Task 3: Check the output

| AIM asks | You answer | Why |
|---|---|---|
| Continue to checking the package's output against SQL Server? | **Validate the package** | |
| Live package comparison cannot run on this server | **Accept the data-flow check** | There is no SSIS runtime in the container. The data flow is compared on 22 rows |

## Task 4: Answer the two cards and close out

| Card | You answer | Why |
|---|---|---|
| `daily_sales_agg` | **Accept without a live run** | Recorded as *accepted*, not *verified*. That is the honest status |
| `DailySalesAgg` | **Keep the table, copy no rows** | It is the package's output table |

1. AIM may not record card answers by itself (K-16). Type:

   > Both cards answered. Save the package and DailySalesAgg to main and close out wave 1, then give me a final per-object status summary.

2. Answer the last two questions:

| AIM asks | You answer |
|---|---|
| Stop the local data copy service? | **Stop it now** (stops warehouse use) |
| Run the `daily_sales_agg` task graph once in Snowflake? | Optional: **Run it once** (a demo that fills `DailySalesAgg`) |

## Task 5: See what was deployed

1. List the tasks.

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -q "SHOW TASKS IN DATABASE <% db %>"
   ```

**Expected:**

- four tasks, all `suspended`:
  - `DAILY_SALES_AGG`
  - `DAILY_SALES_AGG_INSERT_START_LOG`
  - `DAILY_SALES_AGG_DF_LOAD_DAILY_SALES`
  - `DAILY_SALES_AGG_INSERT_END_LOG`
- helper objects `PUBLIC.CONTROL_VARIABLES` and `PUBLIC.RUN_CONTEXT`
- `DAILYSALESAGG` empty, unless you ran the graph once

## Verify

- [ ] The dbt project is deployed and the task graph is suspended
- [ ] You can explain why the package is *accepted* and not *verified*
- [ ] `DailySalesAgg` exists

## Troubleshooting

- *AIM does not move on after the cards (K-16).* Type the close-out sentence above.
- *`etl_logs` shows "start" twice (K-22).* A known quirk of the sample package. AIM keeps it as is.
- *"SSC-FDM-0007 missing dependent object etl_results.etl_logs" in task code.* Cosmetic here, because the table exists after deploy.

## Reference metrics

- About 8.60 AI credits for SSIS and close-out in the author's run, the most expensive phase.

## Summary

- **You built:** the SSIS package as a dbt project plus a task graph on Snowflake.
- **Next:** [Exercise 9](#exercise-9-wrap-up-and-business-scenario-validation)
