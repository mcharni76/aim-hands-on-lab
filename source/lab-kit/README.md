# AIM Hands-On Lab · Environment Setup (SQL Server → Snowflake)

Everything you need **before** the migration: prerequisite checks, the SMELT SQL Server source, Snowflake target checks, and the AIM project. The migration itself (assess, convert, deploy, migrate/validate, SSIS → dbt) runs in the Snowflake AIM app.

**Start here:** open `AIM_HOL_Intro.html` in a browser. It's an interactive, offline introduction to the lab environment, the TastyBytes schema, its code objects, the SSIS package, migration hotspots and the setup.

**macOS or Windows:** the lab works on both. The setup is the same; only *how* you run it differs:
- **macOS:** the helper scripts `00`–`05` in this kit do everything (sections *1. Configure* and *2. Run* below).
- **Windows:** follow **`WINDOWS_SETUP.md`**, the same steps as PowerShell commands to copy.

## Prerequisites: have these before the prep call

### 1 · Target Snowflake account
- [ ] **Any non-production Snowflake account** (a free trial works).
- [ ] A **role that can create databases, schemas and warehouses**. In a trial, `ACCOUNTADMIN` is fine. Otherwise: `GRANT CREATE DATABASE, CREATE WAREHOUSE ON ACCOUNT TO ROLE <role>`.
- [ ] A **warehouse** the role can use (`USAGE` + `OPERATE`), set on your connection.
- [ ] **Cortex AI** available: `CORTEX_ENABLED_CROSS_REGION` not `DISABLED` (for example `ANY_REGION`), and access to `claude-opus-5`.
- [ ] The account is **reachable from your network**. If it has a network policy, your current IP (and VPN) must be allowed.
- [ ] A **Snowflake CLI connection** to it (`snow connection add`), ideally key-pair or SSO so there are no MFA prompts.

### 2 · Tools and applications
- [ ] **Snowflake CLI** (`snow`)
- [ ] **Snowflake AIM** application, installed and opened once, plus its **scai** CLI (ships inside the AIM app; it must be on your PATH)
- [ ] **Git**
- [ ] **Python 3.10 or later**
- [ ] **Docker Desktop**, or **Podman 6+** (Podman 5 can't run SQL Server)
- [ ] **Microsoft ODBC Driver 18 for SQL Server** (used by AIM's data migration)

### 3 · Your computer
- [ ] 4 GB+ memory for Docker/Podman, ~5 GB free disk, port **1433** free
- [ ] The **SMELT build for your OS**, unzipped next to this kit folder (see *SMELT* below)

How to install each item depends on your OS: see the notes below.

### macOS notes
- macOS 13 or later. On **Apple Silicon**, install **Rosetta** (SQL Server only ships an x64 image): `softwareupdate --install-rosetta --agree-to-license`
- Installs: `brew install snowflake-cli python` · Git: `xcode-select --install` · ODBC: `brew tap microsoft/mssql-release && HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18`
- Python: macOS ships 3.9, so install a newer one.
- Podman: version 6+ with `[machine] rosetta = true` in `containers.conf`.
- `scai`: `bash 00_prereqs.sh --fix` links it from the AIM app onto your PATH.
- macOS blocks the unsigned `smelt` binary at first run: `bash 00_prereqs.sh --fix` clears the quarantine flag (K-01).
- One-time ODBC fix: the driver needs OpenSSL 3. `bash 05_warmup.sh --stage odbc --fix` repoints Homebrew's link (K-06).
- **Check everything in one go:** `bash 00_prereqs.sh` checks all prerequisites, including your Snowflake role, warehouse, Cortex and network access, and prints the fix for anything missing.

### Windows notes
- Windows 10/11 **x64** with virtualization enabled. Docker Desktop with the **WSL 2** backend. No Rosetta needed.
- Installs: `winget install Git.Git Python.Python.3.12 Docker.DockerDesktop`; Snowflake CLI via its Windows installer or `pip install snowflake-cli`; ODBC Driver 18 via Microsoft's x64 installer.
- `scai`: find `scai.exe` in the AIM app's install folder and add that folder to your PATH.
- Full step-by-step: **`WINDOWS_SETUP.md`**.

## What's in this kit
| Item | What it is |
|---|---|
| `AIM_HOL_Intro.html` | **Start here.** Interactive lab guide (open in a browser, works offline) |
| `00_prereqs.sh` … `05_warmup.sh` | **macOS** setup helpers; run in order with `bash` (see below). All have `--help` |
| `WINDOWS_SETUP.md` | **Windows** setup: the same steps as PowerShell commands |
| `hol.env`, `local.env.example` | Shared settings, and the template for your personal `local.env` (macOS scripts) |
| `ANSWER_SHEET.md` | What to answer in AIM, question by question (same on every OS) |
| `etl/DailySalesAgg.sql` | DDL for the SSIS package's target table (missing from the sample) |
| `KNOWN_ISSUES.md` | Known issues (K-01–K-23) with workarounds, plus a template to log new ones |

### SMELT (shipped separately, one build per OS)
Download the build for your machine and unzip it **next to this kit folder**. The macOS scripts find a `smelt/` or `smelt-tastybytes-*` folder automatically; otherwise set `SMELT_DIR` in `local.env`.

| Your machine | SMELT build | Status |
|---|---|---|
| macOS, Apple Silicon | `smelt-tastybytes-sql2022-darwin-arm64.zip` (v2.0.0-sql2022) | Provided alongside this kit |
| macOS, Intel | `smelt-tastybytes-sql2022-darwin-amd64.zip` | From the SMELT team |
| Windows x64 | `smelt-tastybytes-sql2022-windows-amd64.zip` | From the SMELT team |

```
<workshop>/
├── aim-hol-kit/                    ← this kit
└── smelt-tastybytes-sql2022-<os>/  ← SMELT, unzipped next to it
```

## 1. Configure (macOS; on Windows see `WINDOWS_SETUP.md` step 1)
```bash
cp local.env.example local.env     # then set FULL_NAME="First Last" and SF_CONN="<your connection>"
snow connection list               # find your connection name, or create one: snow connection add
```
`FULL_NAME` sets your suffix: Jane Smith → `JSMI` → database `TastyBytesDB_JSMI`, project `TastyBytes_JSMI_SQLServer_Migration`, source connection `smelt-tastybytes-jsmi`. Shared defaults live in `hol.env`, which you don't need to edit.

## 2. Run (macOS, with `bash`; every script has `--help` and most have `--dry-run`)
| Step | Command | What it does | Stages / flags |
|---|---|---|---|
| 0 | `bash 00_prereqs.sh` | Lists the requirements, then checks config, laptop, runtime, tools, source and Snowflake, and prints a fix for each failure | `--section laptop,runtime,tools,source,snowflake` · `--fix` (link scai, clear quarantine) · `--list` |
| 1 | `bash 01_source.sh` | Provisions SQL Server 2022 + TastyBytes in a container with SMELT, then verifies it | `--stage preflight,setup,aimprep,verify` (default; aimprep enables snapshot isolation for AIM's tests) · `rebuild` · `teardown` (confirm or `--yes`) · `--name` · `--dry-run` |
| 2 | `snow sql -c <conn> -f 02_validate_snowflake.sql` | Optional detailed, read-only target check | - |
| 3 | `bash 03_aim_project.sh` | Creates the AIM project with scai, registers the SQL Server source, sets defaults, tests the connection | `--stage project,source,defaults,profile,test,info` (default) · `extract` · `ssis` · `convert` · `clean` (confirm or `--yes`) · `--dry-run` |
| 4 | `bash 04_usage.sh start` … `stop` | Lab stopwatch per phase + Cortex AI and warehouse credits from ACCOUNT_USAGE | `start` (before opening AIM) · `mark <phase>` · `pause`/`resume` (`--at` to backdate) · `status` · `report` · `stop` |
| 5 | `bash 05_warmup.sh` (**the day before**) | One-time warm-up: ODBC driver + OpenSSL 3 link, snapshot isolation, `scai data doctor`, and the first orchestrator start with a 20-min readiness limit (AIM uses 120 s) | `--stage odbc,source,doctor,orchestrator` · `--fix` · `--ready-timeout N` · `--dry-run` |

Expected results: `0 failed` from step 0; `11 tables / 1 view / 2 routines` from step 1; connection test `Success`, default profile `hol-<suffix>`, and `project doctor` with 0 problems from step 3. In AIM, **Database Bindings: None** is normal until *convert* has run. Then run `bash 03_aim_project.sh --stage profile` to attach `.scai/bindings/database-bindings.yaml`. Then open `tastybytes-sqlserver-to-snowflake/` in AIM, or run `bash 03_aim_project.sh --stage extract`.

**SSIS package:** run `bash 03_aim_project.sh --stage ssis,convert,profile`. It copies `daily_sales_agg.dtsx` into the project repo (`etl/ssis/`), converts the database code and SSIS together (`scai code convert -e etl/ssis`; scai needs the ETL path on every convert run), then attaches the bindings. Don't rely on AIM's Migration extras for this: once it's ticked, it can't be reopened.

## During the workshop
Use **`ANSWER_SHEET.md`**: every question AIM asks, in order, with the answer to pick and why (41 questions from a complete run).

## Default Snowflake connection
AIM, `snow` and `scai` use your **default** connection unless told otherwise. Set it once with `snow connection set-default <your-conn>`. Note: an exported `SNOWFLAKE_DEFAULT_CONNECTION_NAME` overrides it, and `config.toml` and `connections.toml` can each hold a `default_connection_name`. `snow connection set-default` updates both.

## Source at a glance
`localhost,1433` · `TastyBytesDB_<SUFFIX>` · AIM login `demo_user` / `SnowflakeMigrations2026!` (read-only, public lab default, synthetic data). The SSIS package `<smelt>/platforms/sqlserver/etl/daily_sales_agg.dtsx` is a file input for AIM and isn't executed. Its destination `TastyBytes.DailySalesAgg` isn't in the source DDL.

## Known issues and feedback
See **`KNOWN_ISSUES.md`** (K-01–K-23): symptom and workaround for everything we hit in a full run. For anything new, use its template and the blue **Feedback** button in the AIM app.

## Personal files (do not share)
`local.env`, `logs/`, `tastybytes-sqlserver-to-snowflake/` (your project), and `~/.snowflake/scai/connections/sqlserver.toml` (scai stores the source password there, file mode 600). These are listed in `.gitignore`.

## Reset (macOS; on Windows see `WINDOWS_SETUP.md` → Reset)
```bash
bash 01_source.sh --stage rebuild      # reload the data
bash 01_source.sh --stage teardown     # remove the container + volume (asks; --yes to skip)
bash 03_aim_project.sh --stage clean   # delete the local project folder (asks; --yes to skip)
```
