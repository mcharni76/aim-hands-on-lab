# Exercise 4: Assessment in AIM

- **Time:** 30 min
- **Tasks:** 4
- **Where you work:** Snowflake AIM app and browser

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "Tell me what is hard before we start, not after." (Architect)

| Before | After |
|---|---|
| Effort guessed in a spreadsheet | An assessment report with use cases, migration waves and ranked conversion issues |

## What You'll Build

A full assessment of the converted project, with an HTML report.

![Assessment: know what is hard before you start](images/07-assessment.png)

```mermaid
graph LR
  A[Open project] --> B[Run assessment: Full] --> C[Report + waves]
  style B fill:#29B5E8,stroke:#11567F,color:#fff
```

## Rules for the whole AIM part

- Pick AIM's **(recommended)** option unless this guide says otherwise. That was right about 85% of the time.
- When AIM asks to run a command, choose **Always allow** for Bash, or approve each prompt. An unanswered prompt times out and AIM retries (K-19).
- A red *"Could not reach the Cortex Agent API"* is a network blip. Wait a few seconds and type `continue` (K-18).
- The full list of 41 questions with reasons is in `ANSWER_SHEET.md`. This guide repeats each answer where it is asked.

## Task 1: Open AIM on the project

1. Load your variables and mark the phase.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh && bash 04_usage.sh mark assessment
   ```

2. Open the project folder in AIM.

   ```bash
   open -a "Snowflake AIM for Data Warehouses" "$PROJECT_DIR"
   ```

   If the app opens without the project, choose *Open project* in AIM and pick the folder printed by this command:

   ```bash
   echo "$PROJECT_DIR"
   ```

3. Check you land on **Run assessment**. The header may show *No profile* or *Database Bindings: None*. Both are normal here (K-10).
   - If AIM opens on an earlier stage (such as *Extract* or *Convert*) instead of **Run assessment**, do not re-run those stages. Select **Run assessment** in the workflow sidebar, or choose *Open project* and pick `$PROJECT_DIR`.

## Task 2: Answer the assessment questions

| AIM asks | You answer | Why |
|---|---|---|
| How much of the assessment do you want to run? | **Full** | Gives use cases, waves, AI analyses and the report. *Waves only* is free but has no report. Takes a few minutes |
| What else do you want? (Extended Events ...) | **None of these** | The container has no Extended Events captures |
| Include a Conversion Issues report? | **Yes** | Ranks the 2 EWIs |
| Assessment name | Accept the default | |
| Query logs: do you have an object usage summary? | **Skip for this run** | No real users in a synthetic source |
| Conversion target for SSIS package `daily_sales_agg` | **dbt** | Matches what convert produced |
| SQL Server Agent jobs: do you have the job history? | **Skip for this run** | No SQL Agent in the container |

## Task 3: Read the report

Do **not** use the HTML download button. It saves only the front page and every section link breaks (K-17). Open the report from disk.

1. Open it.

   ```bash
   open "$PROJECT_DIR/assessment/report/index.html"
   ```

2. Find the answers to four questions and write each down:
   - How many objects were converted, and how many have EWIs?
   - Which object has the `TOP PERCENT` problem?
   - What does the wave plan put in wave 1?
   - Which object is the SSIS package, and what target did you choose?

## Task 4: Record the phase

1. Mark it done.

   ```bash
   bash 04_usage.sh mark assessment-done
   ```

**Reference** (author's run): about 4.29 AI credits for the assessment. Yours will differ.

**Expected Key findings in the report** (all normal at this stage):
- **4 missing objects** (including `DailySalesAgg`): SMELT's DDL does not include `DailySalesAgg`. You will supply the kit's `DailySalesAgg.sql` in Exercise 8.
- **`TOP PERCENT` needs a manual rewrite:** this is the expected conversion issue in `vw_TopSellingItems`. You will fix it in Exercise 7.
- **AI review of the SSIS package was not run:** assessment only builds the ETL baseline. The AI-assisted SSIS to dbt conversion runs in Exercise 8.

## Verify

- [ ] The assessment finished and `assessment/report/index.html` opens
- [ ] You answered the four report questions
- [ ] The report shows about 18 objects, 2 EWIs, 69 functional differences and 27 performance notes (author's run)

## Troubleshooting

- *Report links give `ERR_FILE_NOT_FOUND` (K-17).* Open `assessment/report/index.html` directly, or unzip `assessment/assessment-report.zip`.
- *AIM waits and then retries a command (K-19).* Approve the Bash prompt or choose **Always allow**.
- *AIM uses the wrong Snowflake account (K-07).* Set your default connection, and make sure no `SNOWFLAKE_DEFAULT_CONNECTION_NAME` is exported in your shell:

   ```bash
   snow connection set-default "$SF_CONN"
   ```

## Summary

- **You built:** a full assessment and a wave plan.
- **Next:** [Exercise 5](#exercise-5-migration-setup-and-data-strategy)
