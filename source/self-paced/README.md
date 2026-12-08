# AIM Hands-On Lab: SQL Server to Snowflake on Your Mac

![AIM Hands-On Lab cover](images/00-cover.png)

A self-paced lab. You migrate a synthetic SQL Server 2022 database (TastyBytes) to **your own Snowflake account** with the **Snowflake AIM** app, from your own Mac.

- **Audience:** data engineers and migration practitioners
- **You work:** alone, at your own pace, no facilitator needed
- **Platform:** a Mac with Docker Desktop and the Snowflake AIM app
- **Time:** about 4.5 hours. The times are estimates and vary with AI and network wait time

> **Badge form:** when you finish, take the [AIM badge form](https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform). It is scored instantly: 8 of 10 points earns the **AIM Practitioner** badge.

## What you will learn

- What AIM does and how its phases fit together
- How to build a disposable SQL Server source on your Mac
- How scripts can convert code before the AI agent starts, at 0 AI credits
- How to run an assessment and read the wave plan
- How to deploy, fix a converter bug, copy data and validate 185 rows
- How to test a view, a function and a procedure against the original behaviour
- How to turn an SSIS package into a dbt project
- How to prove the result with business queries and a cost report

## Start here

1. Read [Exercise 0](#exercise-0-getting-started). It introduces AIM and sets your names.
2. If your Mac is missing tools, follow [Appendix A](#appendix-a-install-prerequisites) first.
3. Work the exercises in order. Each ends with a **Verify** checklist. Do not continue until it is all ticked.

## Learning path

| Exercise | Focus | Time |
|---|---|---:|
| [0. Getting started](#exercise-0-getting-started) | AIM intro, scenario, your names, prerequisites check | 20 min |
| [1. Source database](#exercise-1-source-database) | SMELT and Docker Desktop | 30 min |
| [2. AIM project](#exercise-2-aim-project-extract-convert-ssis) | Extract, convert and register SSIS | 25 min |
| [3. Warm-up and stopwatch](#exercise-3-warm-up-and-cost-stopwatch) | Orchestrator and usage tracking | 15 min |
| [4. Assessment](#exercise-4-assessment-in-aim) | Full assessment and waves | 30 min |
| [5. Migration setup](#exercise-5-migration-setup-and-data-strategy) | ETL and data strategy | 25 min |
| [6. Wave 1](#exercise-6-wave-1-deploy-data-validation) | Deploy, copy and validate 185 rows | 40 min |
| [7. Tests](#exercise-7-tests-view-function-procedure) | View, function and procedure | 30 min |
| [8. SSIS to dbt](#exercise-8-ssis-to-dbt) | Stabilize and deploy dbt | 30 min |
| [9. Wrap-up](#exercise-9-wrap-up-and-business-scenario-validation) | Business validation and cost report | 30 min |
| [10. Badge form and feedback](#exercise-10-badge-and-feedback) | 10 scored questions (5 knowledge, 5 checks) and feedback in one online form | 20 min |
| [Appendix A](#appendix-a-install-prerequisites) | Install every prerequisite on a Mac | once |

## Current state to target state

![From SQL Server and SSIS to Snowflake](images/03-as-is-to-be.png)

```mermaid
flowchart LR
  subgraph ASIS["Today"]
    SQL[SQL Server 2022] --> SSIS[SSIS package]
    SSIS --> OPS[Windows runtime and manual checks]
  end
  subgraph TARGET["After"]
    SRC[SQL Server source] --> AIM[Snowflake AIM]
    AIM --> DB[(Snowflake database)]
    AIM --> DBT[dbt project + tasks]
    DB --> Q[Business validation]
  end
  ASIS -. migration .-> TARGET
  style SQL fill:#FDECEC,stroke:#EF4444
  style SSIS fill:#FDECEC,stroke:#EF4444
  style AIM fill:#29B5E8,stroke:#11567F,color:#fff
  style DB fill:#E8F4FA,stroke:#11567F
  style DBT fill:#E8F4FA,stroke:#11567F
```

| Stakeholder | Pain point | Simulated quote |
|---|---|---|
| Head of Data | Cannot prove migrated rows are complete | "I want a count I can defend." |
| Architect | Conversion effort is unknown until late | "Tell me what is hard before we start." |
| ETL owner | SSIS depends on a separate runtime | "The nightly job is the one thing nobody dares touch." |
| CFO | Migration cost is not measured by phase | "If I cannot explain cost, it did not happen." |

| Pain point | Exercise | How it is addressed |
|---|---|---|
| Unsafe source experimentation | 1 | Disposable Docker SQL Server with a rebuild path |
| Manual conversion | 2 and 4 | Scripted conversion plus AIM assessment |
| Unclear data completeness | 5 and 6 | Full copy and source-versus-target validation |
| Behavioural regression risk | 7 | View, function and procedure tests |
| SSIS runtime dependency | 8 | dbt project and Snowflake task graph |
| No business proof or cost view | 9 | Five validation scenarios and a usage report |

## What you need

- A Mac, Apple Silicon or Intel. SMELT comes in both builds: `darwin-arm64` for Apple Silicon and `darwin-amd64` for Intel
- A Snowflake account where you can create databases and warehouses, and a Snowflake CLI connection to it
- Docker Desktop, the Snowflake AIM app, Snowflake CLI, Python 3.10+, Git and the SQL Server ODBC driver
- The lab files: `aim-hol-kit.zip`, the SMELT zip that matches your Mac, and this package (`aim-hol-self-paced-mac.zip`)
- About 4.5 hours and a network that your Snowflake account allows

Everything is installed step by step in [Appendix A](#appendix-a-install-prerequisites).

## Conventions in this guide

- **Variables, not your names.** After Exercise 0 you load `$SF_CONN`, `$SUFFIX`, `$TGT_DB`, `$HOL_DIR` and `$PROJECT_DIR`. Commands use them, so you never type your own values.
- **One command per code block.** Copy a block, paste it into Terminal, check the result, then move on.
- **Run scripts with `bash`**, for example `bash 00_prereqs.sh`.
- **Every new terminal window** needs the variables again:

```bash
cd ~/aim-hol/aim-hol-kit && source self-paced/scripts/session.sh
```

- **Badge:** the online form in Exercise 10 scores you automatically. 8 of 10 points earns the AIM Practitioner badge.
- **Expected results** follow each step. Synthetic data is the same for everyone, so row counts and query results should match exactly. AI credits and timings are the author's reference values and will differ.
- **AIM version:** the questions and answers were captured with AIM 2.55.0-Pr. A newer version may word a question differently. Choose the equivalent **(recommended)** option unless this guide says otherwise.
- **K-numbers** such as K-13 refer to `KNOWN_ISSUES.md` in the kit.
- **"Reference metrics"** are from the author's run. They are not promises.

## Expected end state

- 10 TastyBytes tables plus `etl_logs` deployed
- 185 source rows copied and validated
- `Country.DisplayName` repaired to `VARCHAR(9)`
- `vw_TopSellingItems` rewritten and matching the source
- `fn_FormatCustomerName`: 14/14 tests passed
- `sp_UpdateInventory`: 21/21 tests passed
- `daily_sales_agg` deployed as dbt and accepted without a live SSIS run
- Five business validation queries return the expected results
