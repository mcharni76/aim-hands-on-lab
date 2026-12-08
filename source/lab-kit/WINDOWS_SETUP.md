# AIM HOL · Windows setup (manual steps)

The `.sh` helper scripts in this kit are for macOS. On Windows, follow these steps instead. They do the same thing, as commands you copy into **PowerShell**. Run them from the kit folder.

> **Status:** these steps mirror the macOS scripts, which were tested end to end. The Windows path itself **hasn't been run end to end yet**, and items marked ⚠ depend on the Windows builds of SMELT and AIM. If something differs, tell your facilitator and log it with the template in `KNOWN_ISSUES.md`.

## 0 · Prerequisites (Windows notes)

The common requirements are in `README.md` → *Prerequisites*. Windows-specific notes:

| Need | On Windows |
|---|---|
| Windows | Windows 10/11 **x64**, with virtualization enabled (needed by Docker) |
| Container runtime | **Docker Desktop** with the **WSL 2** backend: `winget install Docker.DockerDesktop`, then start it. Podman 6+ also works. No Rosetta needed: SQL Server runs natively on x64 |
| Git | `winget install Git.Git` |
| Python 3.10+ | `winget install Python.Python.3.12` |
| Snowflake CLI | Snowflake's Windows installer, or `pip install snowflake-cli`. Then `snow connection add` |
| Snowflake AIM app ⚠ | Install the Windows build of the AIM app (ask your facilitator if you don't have it) |
| scai CLI ⚠ | Ships inside the AIM app. Find `scai.exe` in the AIM install folder and add that folder to your PATH. Check with `scai --version` |
| ODBC Driver 18 | Microsoft ODBC Driver 18 for SQL Server, x64 installer from Microsoft |
| SMELT ⚠ | `smelt-tastybytes-sql2022-windows-amd64.zip`, unzipped next to the kit folder (from the SMELT team) |

Quick check:

```powershell
docker version; git --version; python --version; snow --version; scai --version
snow connection test -c <your-conn>
```

## 1 · Your settings

Pick your **suffix**: first letter of your first name + first 3 letters of your last name, upper case (Jane Smith → `JSMI`). Set these in every new PowerShell window:

```powershell
$SUFFIX   = "JSMI"                                   # yours
$SF_CONN  = "<your-conn>"                            # from: snow connection list
$SF_WH    = "COMPUTE_WH"                             # your warehouse
$SF_ROLE  = "ACCOUNTADMIN"                           # your role
$SRC_DB   = "TastyBytesDB_$SUFFIX"
$SRC_CONN = "smelt-tastybytes-$($SUFFIX.ToLower())"
$PROFILE  = "hol-$($SUFFIX.ToLower())"
$PROJECT  = "TastyBytes_${SUFFIX}_SQLServer_Migration"
$KIT      = (Get-Location).Path                      # the kit folder
$SMELT    = "$KIT\..\smelt-tastybytes-sql2022-windows-amd64"
$PROJ_DIR = "$KIT\tastybytes-sqlserver-to-snowflake"
```

## 2 · Source database (= `01_source.sh`)

```powershell
cd $SMELT
.\smelt.exe setup --accept-eula          # ⚠ enter your full name when asked (it sets the suffix)
.\smelt.exe status                       # expect 11 tables / 1 view / 2 routines
```

Enable snapshot isolation (AIM's procedure tests need it). The SA password is in SMELT's `.env` file:

```powershell
$SA = (Select-String -Path "$SMELT\.env" -Pattern '^MSSQL_SA_PASSWORD=').Line.Split('=',2)[1]
docker exec tastybytes-aim-hol /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA -C -Q "ALTER DATABASE [$SRC_DB] SET ALLOW_SNAPSHOT_ISOLATION ON; SELECT snapshot_isolation_state_desc FROM sys.databases WHERE name='$SRC_DB'"
```

Expected: `ON`. If your container has a different name, find it with `docker ps`.

## 3 · AIM project (= `03_aim_project.sh --stage project,source,defaults,test,ssis,convert,profile`)

```powershell
cd $KIT
scai init $PROJ_DIR -n $PROJECT -l SqlServer -c $SF_CONN
cd $PROJ_DIR

# source connection (demo_user is the read-only lab login)
$env:SCAI_SRC_PASSWORD = "SnowflakeMigrations2026!"
scai connection add-sql-server -s $SRC_CONN --auth standard --server-url localhost --port 1433 `
  --database $SRC_DB --user demo_user --password-env SCAI_SRC_PASSWORD `
  --trust-server-certificate true --encrypt true -c $SF_CONN --replace
scai connection set-default -l SqlServer -s $SRC_CONN
scai project defaults set -c $SF_CONN -s $SRC_CONN --warehouse $SF_WH --role $SF_ROLE
scai connection test -l SqlServer -s $SRC_CONN -c $SF_CONN        # expect: Success

# extract the database code
scai code extract -s $SRC_CONN -c $SF_CONN

# add the SSIS package + the missing target-table DDL
New-Item -ItemType Directory -Force etl\ssis\ddl | Out-Null
Copy-Item "$SMELT\platforms\sqlserver\etl\daily_sales_agg.dtsx" etl\ssis\
Copy-Item "$KIT\etl\DailySalesAgg.sql" etl\ssis\ddl\
Select-String -Path etl\ssis\daily_sales_agg.dtsx -Pattern "TastyBytesDB_$SUFFIX" -Quiet   # expect: True
git add etl\ssis; git commit -m "Add SSIS package for ETL replatform"

# convert database code + SSIS together (the -e path is needed on every convert run)
scai code convert -e etl\ssis -c $SF_CONN

# profile with database bindings (the bindings file exists only after convert)
scai profile create $PROFILE --snowflake-connection $SF_CONN --source-connection $SRC_CONN `
  --database-bindings .scai\bindings\database-bindings.yaml --description "AIM HOL TastyBytes ($SUFFIX)"
scai profile set-default $PROFILE
scai project info; scai project doctor                              # expect: 0 problems
```

If `profile create` says the profile exists, run `scai profile remove $PROFILE` first.

## 4 · Warm-up, the day before (= `05_warmup.sh`)

```powershell
cd $PROJ_DIR
scai data doctor -c $SF_CONN                                         # expect: no problems
scai data orchestrator start --local --detach --ready-timeout 1200 -c $SF_CONN
scai data orchestrator stop --local
```

The first start runs the one-time setup in Snowflake. Allow up to 20 minutes. Don't stop it early.

## 5 · Time and cost (= `04_usage.sh`)

Note the time when you open AIM and when you finish. The next day, run this in Snowsight (or with `snow sql -c $SF_CONN -q "..."`) for your Cortex AI credits. Usage data lags a few hours:

```sql
SET t0 = '<start, e.g. 2026-12-10 09:00>'::timestamp_ltz;
SET t1 = CURRENT_TIMESTAMP();
SELECT
  ROUND((SELECT COALESCE(SUM(credits),0) FROM snowflake.account_usage.user_ai_usage_history
         WHERE user_name = CURRENT_USER() AND usage_hour >= DATE_TRUNC(hour, $t0) AND usage_hour < $t1), 4) AS ai_credits,
  ROUND((SELECT COALESCE(SUM(credits_attributed_compute),0) FROM snowflake.account_usage.query_attribution_history
         WHERE user_name = CURRENT_USER() AND start_time >= $t0 AND start_time < $t1), 4) AS warehouse_credits;
```

## Gates before the live session

| Gate | Check |
|---|---|
| 1 · Prerequisites | All the commands in the quick check work |
| 2 · Source | `smelt.exe status`: 11 / 1 / 2, and snapshot isolation `ON` |
| 3 · AIM project | Connection test `Success`, `project doctor` 0 problems |
| 4 · Warm-up | Orchestrator started and stopped cleanly |

Then open AIM, open the folder `tastybytes-sqlserver-to-snowflake`, and follow `ANSWER_SHEET.md`.

## Reset

```powershell
cd $SMELT; .\smelt.exe teardown          # removes the container + data (type y to confirm)
Remove-Item -Recurse -Force $PROJ_DIR    # deletes your local AIM project
```
