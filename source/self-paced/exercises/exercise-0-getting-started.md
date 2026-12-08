# Exercise 0: Getting Started

- **Time:** 20 min
- **Tasks:** 5
- **Where you work:** Terminal and browser on your Mac

## The Scenario

- You are a data engineer at **TastyBytes**, a food-truck company.
- Its operational database runs on **SQL Server 2022**. Leadership wants it on **Snowflake**.
- You will do the migration yourself with the **Snowflake AIM app**.
- You work alone, on your own Mac, against **your own** Snowflake account. Each step says what to run and what you should see.

### What is TastyBytes?

- A **synthetic** company. Every row is made up and safe to share.
- One database, `TastyBytesDB_<SUFFIX>`, with:
  - 10 tables
  - 1 audit table (`etl_results.etl_logs`)
  - 1 view, 1 function, 1 stored procedure
  - 1 SSIS package
- **185 rows** in total, so data moves in seconds and your time goes into decisions, not waiting.

## Meet AIM

**Snowflake AIM (AI Migration) for Data Warehouses** is a desktop app that migrates a source data warehouse to Snowflake. An AI agent drives the work, you approve each decision, and everything is saved in a git project folder on your Mac.

What AIM does, in order:

1. **Assess** the source: what it contains, what is hard, and how to split the work into waves.
2. **Convert** the source code to Snowflake SQL.
3. **Deploy** the converted objects to Snowflake.
4. **Migrate the data** and **validate** that it arrived complete.
5. **Test** views, functions and procedures against the original behaviour.
6. **Modernize ETL**: convert an SSIS package to a dbt project.

Words you will see:

- **Project:** the folder AIM works in. It holds source code, converted code, reports and git history.
- **Wave:** a group of objects migrated together.
- **EWI:** an error, warning or issue marker the converter leaves where a human or AIM must look.
- **Profile:** your saved Snowflake target settings.
- **Orchestrator:** the local service that copies table data from SQL Server to Snowflake.
- **`scai`:** the command-line tool inside the AIM app. Scripts in this lab use it to prepare work before you open the app.
- **SMELT:** the tool that builds the SQL Server source for this lab.

![What AIM does](images/01-aim-overview.png)

```mermaid
graph LR
  S[(SQL Server)] --> A[AIM app + scai]
  A --> C[Converted code]
  A --> D[(Snowflake)]
  A --> T[dbt project]
  style A fill:#29B5E8,stroke:#11567F,color:#fff
  style D fill:#E8F4FA,stroke:#11567F
```

## What are we building?

![Your path through the lab](images/02-lab-flow.png)

```mermaid
graph LR
  subgraph Prep["Ex 1 to 3: Prepare (scripts, 0 AI credits)"]
    A[SQL Server in Docker] --> B[AIM project] --> C[Convert + SSIS]
  end
  subgraph AIM["Ex 4 to 8: Migrate (AIM app)"]
    D[Assess] --> E[Setup] --> F[Deploy + data] --> G[Tests] --> H[SSIS to dbt]
  end
  subgraph Close["Ex 9: Prove it"]
    I[Business SQL + cost report]
  end
  C --> D
  H --> I
  style F fill:#29B5E8,stroke:#11567F,color:#fff
  style I fill:#29B5E8,stroke:#11567F,color:#fff
```

### How the lab differs from production

| In this lab | In production |
|---|---|
| Synthetic data, 185 rows | Millions of rows, incremental copies |
| One Mac, one container | A real SQL Server, network and firewall rules |
| `ACCOUNTADMIN` for simplicity | A least-privilege migration role |
| SSIS package accepted without a live run | Run the package side by side and compare |

> **Key point:** AIM produces real, deployable code. Only the data is synthetic.

## How you finish

At the end you take a short online form. It scores 5 knowledge questions and 5 checks from your own Mac and Snowflake account. 8 of 10 points earns the **AIM Practitioner** badge.

> **Badge form:** [Take the AIM badge form](https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform)

## Before you start

- You need a Mac, a Snowflake account where you may create objects, and about 4.5 hours.
- Everything you must install is in [Appendix A](#appendix-a-install-prerequisites). Do that first if `00_prereqs.sh` (Task 5 below) reports failures.
- You need these lab files:
  - `aim-hol-kit.zip`: scripts, answer sheet, known issues and the intro page
  - one SMELT zip, the one that matches your Mac (see the table below)
  - `aim-hol-self-paced-mac.zip`: this guide and its helper scripts

SMELT is available for both kinds of Mac. Pick **one**.

| Your Mac | How to tell | SMELT zip to use |
|---|---|---|
| Apple Silicon (M1, M2, M3, M4 ...) | The command below prints `arm64` | `smelt-tastybytes-sql2022-darwin-arm64.zip` |
| Intel | The command below prints `x86_64` | `smelt-tastybytes-sql2022-darwin-amd64.zip` |

Check your Mac.

```bash
uname -m
```

> Unzip only the SMELT build for your Mac. The lab scripts look for a folder that starts with `smelt-tastybytes-` next to the kit folder, and two of them would be ambiguous.

## Task 1: Unpack the lab

You will end with this layout:

```text
~/aim-hol/
  aim-hol-kit/                                  <- the lab kit (you work here)
    self-paced/                                 <- this guide and its helper scripts
  smelt-tastybytes-sql2022-darwin-<arch>/       <- SMELT for your Mac
```

1. Create the working folder.

   ```bash
   mkdir -p ~/aim-hol
   ```

2. Unzip the kit. It creates the folder `aim-hol-kit`.

   ```bash
   unzip -q ~/Downloads/aim-hol-kit.zip -d ~/aim-hol
   ```

3. Unzip SMELT next to the kit. Use the **Apple Silicon** command or the **Intel** command, not both.

   Apple Silicon:

   ```bash
   unzip -q ~/Downloads/smelt-tastybytes-sql2022-darwin-arm64.zip -d ~/aim-hol
   ```

   Intel:

   ```bash
   unzip -q ~/Downloads/smelt-tastybytes-sql2022-darwin-amd64.zip -d ~/aim-hol
   ```

4. Unzip this guide **inside** the kit folder. It creates `aim-hol-kit/self-paced`.

   ```bash
   unzip -q ~/Downloads/aim-hol-self-paced-mac.zip -d ~/aim-hol/aim-hol-kit
   ```

5. Go into the kit folder.

   ```bash
   cd ~/aim-hol/aim-hol-kit
   ```

6. Check the layout.

   ```bash
   ls . ..
   ```

   - In `aim-hol-kit` you should see `00_prereqs.sh` to `05_warmup.sh`, `ANSWER_SHEET.md`, `KNOWN_ISSUES.md`, `AIM_HOL_Intro.html` and `self-paced`.
   - One level up you should see `aim-hol-kit` and one `smelt-tastybytes-...` folder.

> **Where SMELT goes.** Unzip SMELT into `~/aim-hol`, **next to** `aim-hol-kit`, and not inside it. The lab scripts look for a folder named `smelt-tastybytes-...` beside the kit. Unzip only the build for your Mac.
>
> If your files are not in `~/Downloads`, change the path in the `unzip` commands.

## Task 2: Tell the lab who you are

1. Copy the personal settings template.

   ```bash
   cp local.env.example local.env
   ```

2. List your Snowflake connections and note the name of the one you will use.

   ```bash
   snow connection list
   ```

3. Open `local.env` in TextEdit and set two values.

   ```bash
   open -e local.env
   ```

   - `FULL_NAME="First Last"` is your name. The lab turns it into a four-letter **suffix** (first letter of the first name plus the first three letters of the last name). Jane Smith becomes `JSMI`.
   - `SF_CONN="your-connection-name"` is the connection from the previous step.

4. Save the file.

> **Why a suffix?** It keeps your database, project and source connection names unique, for example `TastyBytesDB_JSMI` and `TastyBytes_JSMI_SQLServer_Migration`.

## Task 3: Load your session variables

Every command in this guide uses a few shell variables so you never type your own names. Load them in **every new terminal window**.

1. Load the variables.

   ```bash
   source self-paced/scripts/session.sh
   ```

2. Read the line it prints. It shows your folder, suffix, connection and target database.

   ```text
   HOL_DIR=/Users/you/aim-hol/aim-hol-kit  SUFFIX=JSMI  SF_CONN=my-conn  TGT_DB=TASTYBYTESDB_JSMI
   ```

The variables you will use:

- `$HOL_DIR`: the kit folder
- `$SUFFIX`: your four-letter suffix
- `$SF_CONN`: your Snowflake connection name
- `$TGT_DB`: your Snowflake target database, `TASTYBYTESDB_<SUFFIX>`
- `$PROJECT_DIR`: the AIM project folder

> **Always run scripts with `bash script.sh`.** Some organisations block `chmod`, and this way the executable bit does not matter.

## Task 4: Test your Snowflake connection

1. Run the test.

   ```bash
   snow connection test -c "$SF_CONN"
   ```

2. Check the output.
   - `Status` is `OK`
   - `Role` is one that can create databases and warehouses
   - `Warehouse` is set

## Task 5: Run the prerequisites check

1. Run it.

   ```bash
   bash 00_prereqs.sh
   ```

2. Read the end of the output. It should say `0 failed`.
3. If anything fails, the script prints the fix. Install what is missing with [Appendix A](#appendix-a-install-prerequisites), then run it again.

## Verify

- [ ] `source self-paced/scripts/session.sh` printed your own suffix and connection
- [ ] `snow connection test -c "$SF_CONN"` shows `Status OK`
- [ ] `bash 00_prereqs.sh` ends with `0 failed`

## Troubleshooting

- *"Incoming request with IP ... is not allowed to access Snowflake" (K-23).* Your account has a network policy that blocks your current IP, often after changing network or VPN. Switch back, or ask the account admin to allow the IP. `00_prereqs.sh` prints it.
- *Session variables print blank values.* `local.env` is missing or unsaved. Redo Task 2.
- *`scai: command not found` (K-04).* Run `bash 00_prereqs.sh --section tools --fix`.
- *macOS says `smelt` cannot be opened (K-01).* Run `bash 00_prereqs.sh --fix`.
- *Python is too old (K-05).* macOS ships 3.9. See Appendix A, step 3.
- *Your shell exports a different default connection.* That is why every command passes `-c "$SF_CONN"`. Do not skip it.

## Summary

- **You did:** unpacked the lab, set your own names, and confirmed the Mac and Snowflake connection are ready.
- **Next:** [Exercise 1](#exercise-1-source-database)
