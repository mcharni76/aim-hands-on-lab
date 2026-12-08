# AIM HOL · Shared Answer Sheet

What to answer when the Snowflake AIM app asks, in the order it asks. Built from a complete run of this lab (wave 1 closed, all 185 rows validated). Personal values are placeholders: `<SUFFIX>` comes from your name (Jane Smith → `JSMI`), `<lab>` is the lab folder, and `<conn>` is your `SF_CONN`.

**Before you open AIM:** run `00_prereqs.sh`, `01_source.sh`, `03_aim_project.sh --stage ssis,convert,profile`, and (the day before) `05_warmup.sh`. AIM then opens at **Run assessment**: extract and convert are already done, and the AI cost so far is zero.

**General rules**
- Pick AIM's **(recommended)** option unless this sheet says otherwise. That was right ~85% of the time.
- When AIM asks to run a command, choose **Always allow** for Bash, or approve each one. An unanswered prompt times out and AIM retries.
- A red "Could not reach the Cortex Agent API" error is a network or VPN blip. Wait a few seconds and type `continue`.

---

## 1 · Assessment setup (AIM opens on *Run assessment*)

| # | AIM asks | Answer | Why |
|---|---|---|---|
| 1 | How much of the assessment do you want to run? | **Full** | Use cases, waves, AI analyses and the HTML report: the part of the lab that teaches wave planning. (*Waves only* is free but has no report.) |
| 2 | What else do you want? (Extended Events …) | **None of these** | The SMELT container has no Extended Events captures; nothing to discover. |
| 3 | Include a Conversion Issues report? | **Yes** (recommended) | Ranks the 2 EWIs (`TOP PERCENT`) for the lab discussion. |
| 4 | What should this assessment be named? | Accept the default | — |
| 5 | Query logs: do you have an object usage summary? | **Skip for this run** (recommended) | No real users or query history in SMELT. |
| 6 | Which conversion target should the SSIS package `daily_sales_agg` use? | **dbt** | The lab's goal is SSIS → dbt Projects on Snowflake, and it matches what convert already produced. |
| 7 | SQL Server Agent jobs: do you have the job history? | **Skip for this run** (recommended) | No SQL Agent or SSIS catalog in the container. |

> **Viewing the report outside AIM:** don't use the HTML download (it saves only the front page, K-17). Open `<project>/assessment/report/index.html` directly.

## 2 · Migration setup

| # | AIM asks | Answer | Why |
|---|---|---|---|
| 8 | How should ETL packages proceed after conversion? | **Stabilize first** (recommended) | The package has known issues (missing table, `ORDER BY` for Merge Join, possible double counting); test-first stabilization catches them. |
| 9 | Full migration setup, or deploy & fix only? | **Full migration** (recommended) | Deploy + data + validation + SSIS → dbt. *Deploy & fix only* stops at code. |
| 10 | What should the sandbox profile be called? | **sandbox** (recommended) | Keeps the script's `hol-<suffix>` profile separate. Don't replace it. |
| 11 | Which Snowflake database should `TastyBytesDB_<SUFFIX>` migrate into? | **tastybytesdb_<suffix>** (recommended) | Same name as the bindings file. |
| 12 | Which Snowflake database should the ETL packages deploy into? | **tastybytesdb_<suffix>** (recommended) | One database for the whole lab. |
| 13 | Save this sandbox profile? | **Yes, save profile** (recommended) | Afterwards the header shows **sandbox**. |
| 14 | Testing path: does your source have representative data? | **Yes — use source data** | SMELT's 185 rows are synthetic but complete. A generated testbed adds AI cost for nothing. |
| 15 | Are you going to migrate or validate table data? | **Yes** | The lab copies and validates all tables. |
| 16 | Where should the data migration orchestrator run? | **Local (this machine)** | No SPCS needed; the worker runs on your laptop through ODBC. |
| 17 | Repoint Homebrew's openssl link from OpenSSL 4 to OpenSSL 3? | **Yes, repoint to OpenSSL 3** (recommended) | The SQL Server ODBC driver doesn't load with OpenSSL 4. *Prevented by `05_warmup.sh --stage odbc --fix`.* |
| 18 | Stale lock: the orchestrator's tracking-table lock is held by a stopped process | **Wait for it to expire** (recommended) | Never hand-edit the tracking DB. *Prevented by `05_warmup.sh` (K-11).* |

### Data strategy (how table data moves and is checked)

| # | AIM asks | Answer | Why |
|---|---|---|---|
| 19 | SQL Server extraction mechanism? | **Direct read (ODBC)** (recommended) | Needs only the ODBC driver. CETAS, cloud-direct and BCP are for large volumes. |
| 20 | Target table type? | **Native (default)** | Standard Snowflake tables. Iceberg would need an external volume. |
| 21 | Migration type per table? | **Full** | 185 rows in seconds. *Preliminary* and *Incremental* are for big or changing tables. |
| 22 | On re-run, what happens to rows already in the target? | **Replace them (full-replace)** | One copy per re-run. *Append* duplicates rows. |
| 23 | Validation mode? | **Full** | Complete source-vs-Snowflake comparison; cheap at this size. |

## 3 · Wave 1: deploy, data, tests

| # | AIM asks | Answer | Why |
|---|---|---|---|
| 24 | How would you like to proceed with wave 1? | **Database, schemas, then tables** (recommended) | Dependency order. |
| — | *AIM reports: `TastyBytes.Country` failed to deploy* | Type: *"Yes, fix Country: make DisplayName a VARCHAR(9) computed column, redeploy it, then continue."* | SnowConvert turned the untyped computed column into `CHAR(1)` (K-13). |
| 25 | Copy the rows of these 11 tables now? | **Yes, copy the data** (recommended) | — |
| 26 | Validate the 11 copied tables now? | **Yes, validate the data** (recommended) | Expect 185 rows, all passing. |
| 27 | Save the completed objects and continue? | **Save and continue** (recommended) | Commits to `main`. |
| 28 | Which objects next? | **View, function, procedure** (recommended) | `TOP 1 PERCENT` is rewritten here. |
| 29 | Procedure tests update Inventory rows in SQL Server: how to handle? | **Check isolation first** (recommended) | Tests run in a snapshot and are undone. |
| 30 | Snapshot isolation is off: how to proceed? | **Enable it, then test** (recommended) | *Already ON if you ran `01_source.sh` (`aimprep` stage); you shouldn't see this.* If you do: `bash 01_source.sh --stage aimprep`, then tell AIM "done". |
| 31 | Test schemas database? | **TASTYBYTESDB_<SUFFIX>** (recommended) | Needs CREATE SCHEMA/TABLE/FUNCTION/PROCEDURE. ACCOUNTADMIN has them. |

Expected: function **14/14** tests, procedure **21/21**, view rows match SQL Server.

## 4 · SSIS → dbt (ETL stabilization)

| # | AIM asks | Answer | Why |
|---|---|---|---|
| 32 | What next? | **Stabilize ETL package** (recommended) | — |
| 33 | `TastyBytes.DailySalesAgg` exists neither on SQL Server nor in the project | **Register its real DDL** (recommended) | The table is missing from the SMELT DDL (K-14). |
| 34 | Where is the CREATE TABLE script for `TastyBytes.DailySalesAgg`? | Paste: `<lab>/tastybytes-sqlserver-to-snowflake/etl/ssis/ddl/DailySalesAgg.sql` | Shipped by `03_aim_project.sh --stage ssis`, rebuilt from the package's destination metadata. |
| 35 | Start stabilizing the package? | **Start stabilization** (recommended) | — |
| 36 | Apply the column-type repair to the package's final model? | **Apply and deploy** (recommended) | — |
| 37 | Shared ETL helper `BuildDbtVarsJsonUDF` won't compile | **Diagnose further** (recommended) | It's a deploy-ordering defect: the second deploy succeeds (K-15). |
| 38 | Continue to checking the package's output against SQL Server? | **Validate the package** (recommended) | — |
| 39 | Live package comparison can't run on this server | **Accept the data-flow check** | No SSIS runtime in the container. The data flow matches SQL Server (22 rows). |
| — | Card `daily_sales_agg` | **Accept without a live run** | Recorded as *accepted*, not *verified*, which is the honest status. |
| — | Card `DailySalesAgg` | **Keep the table, copy no rows** | It's the package's output table; there's nothing to copy. |
| — | Close-out | Type: *"Both cards answered. Save the package and DailySalesAgg to main and close out wave 1, then give me a final per-object status summary."* | AIM may not record card answers by itself (K-16). |
| 40 | Stop the local data copy service? | **Stop it now** (recommended) | Stops warehouse use. |
| 41 | Run the `daily_sales_agg` task graph once in Snowflake? | Optional: **Run it once** | Demo only; it fills `DailySalesAgg`. |

---

## Expected end state

| Object | Result |
|---|---|
| 10 TastyBytes tables + `etl_logs` | Deployed; 185 rows copied and validated |
| `DailySalesAgg` | Deployed from the supplied DDL, empty |
| `vw_TopSellingItems` | Deployed after the `TOP PERCENT` rewrite; rows match |
| `fn_FormatCustomerName` / `sp_UpdateInventory` | 14/14 and 21/21 tests passed |
| SSIS `daily_sales_agg` | dbt project deployed, task graph suspended, accepted without a live run |

Then run `bash 04_usage.sh stop`, and `bash 04_usage.sh report` again the next day for final credits.
