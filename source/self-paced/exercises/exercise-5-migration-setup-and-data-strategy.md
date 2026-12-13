# Exercise 5: Migration Setup and Data Strategy

- **Time:** 25 min
- **Tasks:** 3
- **Where you work:** Snowflake AIM app

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "I want to know exactly how the data moves and how we will prove it arrived." (Data owner)

| Before | After |
|---|---|
| Ad hoc copy scripts | A saved profile and a defined data strategy: direct ODBC read, full copy, full validation |

## What You'll Build

A saved `sandbox` profile, a choice of ETL path (dbt) and the data-movement settings for wave 1.

![How the data will move](images/08-setup-data-strategy.png)

```mermaid
graph LR
  P[Profile sandbox] --> E[ETL: dbt, stabilize first] --> D[Data: ODBC, native, full, replace] --> V[Validation: full]
  style D fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Migration setup

1. Mark the phase.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh && bash 04_usage.sh mark setup
   ```

2. In AIM, click **Continue** (or select **Migration setup** in the workflow sidebar) and answer AIM's questions:

   Note: selecting **Local (this machine)** may pause for about 1 minute while the orchestrator starts.

| AIM asks | You answer | Why |
|---|---|---|
| How should ETL packages proceed after conversion? | **Stabilize first** | The package has known issues: a missing table, `ORDER BY` for Merge Join, possible double counting |
| Full migration, or deploy and fix only? | **Full migration** | Deploy, data, validation and SSIS to dbt |
| Name of the sandbox profile | **sandbox** | Keeps the script's `hol-<suffix>` profile separate. Do not replace it |
| Database for `TastyBytesDB_<SUFFIX>` | **tastybytesdb_`<suffix>`** (recommended) | Same name as the bindings file |
| Database for ETL packages | **tastybytesdb_`<suffix>`** (recommended) | One database for the lab |
| Save this sandbox profile? | **Yes, save profile** | The header then shows `sandbox` |
| Does your source have representative data? | **Yes, use source data** | A generated test bed would cost AI credits for nothing |
| Migrate or validate table data? | **Yes** | |
| Where should the orchestrator run? | **Local (this machine)** | No SPCS needed; the worker runs on your Mac through ODBC |

3. You may or may not see these two:

| AIM asks | You answer |
|---|---|
| Repoint Homebrew's openssl link from OpenSSL 4 to 3? | **Yes**. `05_warmup.sh --fix` normally did this already (K-06b) |
| Stale lock held by a stopped process | **Wait for it to expire**. Never hand-edit the tracking database (K-11) |

## Task 2: Data strategy

| AIM asks | You answer | Why |
|---|---|---|
| SQL Server extraction mechanism | **Direct read (ODBC)** | Needs only the driver. CETAS, cloud-direct and BCP are for large volumes |
| Target table type | **Native (default)** | Iceberg needs an external volume |
| Migration type per table | **Full** | 185 rows move in seconds. Preliminary and Incremental are for big or changing tables |
| On re-run, rows already in the target | **Replace them (full-replace)** | *Append* would duplicate rows |
| Validation mode | **Full** | Complete source-versus-Snowflake comparison, cheap at this size |

## Task 3: Check the result

1. Look at the AIM header. It should show profile **sandbox**.
2. Check your source connection file. This hides the password.

   ```bash
   sed 's/password.*/password = "***"/' ~/.snowflake/scai/connections/sqlserver.toml
   ```

## Verify

- [ ] Profile `sandbox` is active in the AIM header
- [ ] You can explain why Full/Full was chosen and when you would not choose it
- [ ] The orchestrator question did not time out

## Troubleshooting

- *"The local orchestrator did not become ready ... 120 s" (K-11).* You skipped the warm-up. Choose **Wait for it to expire**, and run `bash 05_warmup.sh` if it keeps failing.
- *The ODBC driver will not load.* The OpenSSL link must point to version 3:

   ```bash
   ls -la "$(brew --prefix)/opt/openssl"
   ```

## Reference metrics

- About 5.32 AI credits for migration setup in the author's run. Yours will differ.

## Summary

- **You built:** a profile and a data strategy.
- **Next:** [Exercise 6](#exercise-6-wave-1-deploy-data-validation)
