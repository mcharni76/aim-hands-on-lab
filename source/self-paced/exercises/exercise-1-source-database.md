# Exercise 1: Source Database with SMELT

- **Time:** 30 min
- **Tasks:** 3
- **Where you work:** Terminal and Docker Desktop

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "Before we touch the migration, I need a source I can break and rebuild without calling anyone." (Head of Data)

| Before | After |
|---|---|
| No safe SQL Server to practise on | A disposable SQL Server 2022 with TastyBytes loaded in minutes |

## What You'll Build

A SQL Server 2022 container loaded with the TastyBytes database by **SMELT**, the lab's source-environment tool.

![A disposable SQL Server on your Mac](images/04-source-database.png)

```mermaid
graph LR
  Z[smelt zip] --> S[SMELT] --> D[Docker container tastybytes-aim-hol]
  D --> DB[(TastyBytesDB_SUFFIX)]
  style D fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Check your starting point

1. Load your variables (new terminal windows need this every time).

   ```bash
   cd ~/aim-hol/aim-hol-kit && source self-paced/scripts/session.sh
   ```

2. Check Docker Desktop is running.

   ```bash
   docker info --format '{{.ServerVersion}}'
   ```

   You should see a version number. If you get an error, open Docker Desktop and wait until it says it is running.

3. Check the SMELT folder was found.

   ```bash
   ls -d "$HOL_DIR"/../smelt* "$HOL_DIR"/smelt* 2>/dev/null
   ```

## Task 2: Provision the source

1. Preview what will happen. This changes nothing.

   ```bash
   bash 01_source.sh --dry-run
   ```

2. Run it for real.

   ```bash
   bash 01_source.sh
   ```

What the stages do:

- `preflight`: checks Docker is running and port 1433 is free
- `setup`: starts SQL Server 2022 and loads TastyBytes. SQL Server runs as an x64 image: through Rosetta on Apple Silicon, natively on Intel
- `aimprep`: enables **snapshot isolation**, which AIM's procedure tests need in Exercise 7
- `verify`: counts the objects

**Expected:** `11 tables / 1 view / 2 routines`.

## Task 3: Look at what you have

1. Confirm the container is healthy.

   ```bash
   docker ps --format '{{.Names}} {{.Status}}'
   ```

   You should see `tastybytes-aim-hol Up ... (healthy)`.

2. Open the interactive intro page. Read the **Environment**, **Schema**, **Code** and **SSIS** pages.

   ```bash
   open "$HOL_DIR/AIM_HOL_Intro.html"
   ```

3. Learn the objects AIM will work on:
   - **Tables in `TastyBytes`:** Country, City, FoodTruck, Menu, MenuItem, Customer, OrderHeader, OrderDetail, Inventory, EmployeeShift
   - **Audit table:** `etl_results.etl_logs`
   - **View:** `TastyBytes.vw_TopSellingItems`, which uses `TOP 1 PERCENT` and must be rewritten
   - **Function:** `fn_FormatCustomerName`
   - **Procedure:** `sp_UpdateInventory`
   - **SSIS package:** `daily_sales_agg.dtsx`, which loads `TastyBytes.DailySalesAgg`

## Verify

- [ ] `01_source.sh` finished with `11 tables / 1 view / 2 routines`
- [ ] The container is `healthy`
- [ ] You can name four things AIM must fix or rewrite: the view, the `Country` column, the SSIS package and its missing target table

## Troubleshooting

- *Container restarts or exits with code 139 (K-02).* You are on Podman 5, where SQL Server crashes. Use Docker Desktop.
- *"MSSQL_SA_PASSWORD variable is not set" (K-03).* Harmless. Ignore it.
- *Port 1433 is busy.* Stop whatever uses it, or remove the lab container and run again (next bullet).
- *Start over.* Reload the data with the first command, or remove everything with the second. Teardown needs `--yes` because without a terminal it silently cancels and still exits 0 (K-08). Check with `docker ps` afterwards.

   ```bash
   bash 01_source.sh --stage rebuild
   ```

   ```bash
   bash 01_source.sh --stage teardown --yes
   ```

## Summary

- **You built:** a disposable SQL Server 2022 source with 185 rows.
- **Next:** [Exercise 2](#exercise-2-aim-project-extract-convert-ssis)
