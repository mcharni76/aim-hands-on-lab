# Exercise 9: Wrap-up and Business Scenario Validation

- **Time:** 30 min
- **Tasks:** 3
- **Where you work:** Terminal

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "Show me five questions the business asks, answered from Snowflake." (CFO)

| Before | After |
|---|---|
| A migration "done" because a tool said so | Business questions answered from the migrated data, plus a cost report |

## What You'll Build

Proof that the whole chain works, and your own time and cost numbers.

![Five business questions, answered from Snowflake](images/12-business-validation.png)

```mermaid
graph LR
  Q[5 business questions] --> S[(Your target database)] --> A[Answers match the source]
  C[04_usage.sh report] --> M[Time + credits]
  style S fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Stop the clock

1. Stop the lab clock.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh && bash 04_usage.sh stop
   ```

## Business Scenario Validation

Run the five scenarios one at a time (below), or all together:

```bash
snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/validation.sql
```

All queries are read-only. The data is synthetic, so your results should match the **Expected** values exactly.

### Scenario 1: The data engineer asks "Did every row arrive?"

- **Touches:** Exercises 1, 5 and 6

```bash
snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/rowcounts.sql
```

**Expected:** a total of `185`.

### Scenario 2: The DBA asks "Was the converter bug fixed?"

- **Touches:** Exercises 2 and 6

```bash
snow sql -c "$SF_CONN" -D db="$TGT_DB" -q "SELECT data_type, character_maximum_length FROM <% db %>.INFORMATION_SCHEMA.COLUMNS WHERE table_schema='TASTYBYTES' AND table_name='COUNTRY' AND column_name='DISPLAYNAME'"
```

**Expected:** `TEXT` and `9`, not `CHAR(1)`.

### Scenario 3: The analyst asks "What sells best?"

- **Touches:** Exercises 2 and 7. The view was rewritten because `TOP 1 PERCENT` does not exist in Snowflake.

```bash
snow sql -c "$SF_CONN" -D db="$TGT_DB" -q "SELECT * FROM <% db %>.TASTYBYTES.VW_TOPSELLINGITEMS"
```

**Expected:** Tonkotsu Ramen, quantity 4, revenue 59.96, shown once by quantity and once by revenue.

### Scenario 4: The CFO asks "What is revenue by country?"

- **Touches:** Exercises 1, 5 and 6, through five joined tables

```bash
snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/revenue_by_country.sql
```

**Expected:**

| COUNTRYNAME | ORDERS | REVENUE |
|---|---|---|
| United States | 10 | 195.36 |
| Japan | 4 | 102.93 |
| Canada | 3 | 97.93 |
| United Kingdom | 2 | 42.97 |
| Brazil | 2 | 37.97 |
| Germany | 2 | 31.97 |
| Mexico | 1 | 7.99 |

Optional second proof: run the same join in SQL Server and compare.

### Scenario 5: The ETL owner asks "Is the nightly load safe to switch on?"

- **Touches:** Exercise 8

```bash
snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/etl_state.sql
```

**Expected:**

- `DAILYSALESAGG` has `0` rows, unless you ran the graph once
- four tasks, all `suspended`
- The package is *accepted*, not *verified*, so switching it on is a decision for the ETL owner

## Task 2: Cost report

1. Print your report.

   ```bash
   bash 04_usage.sh report
   ```

2. Run it again **the next day**, because usage data lags by up to about 5 hours (K-20).
3. Compare with the author's run:

| Phase | AI credits (author's run) |
|---|---:|
| Assessment | 4.29 |
| Migration setup | 5.32 |
| Deploy, data, validation | 4.11 |
| Tests | 2.53 |
| SSIS and close-out | 8.60 |
| **Total** | **24.85** |

- The scripted extract and convert used 0 AI credits.
- Active time in the author's first full run was about 7h44m, of which the AIM agent worked about 1.6 to 2.5 hours. A self-paced run that avoids the dead ends should be shorter.
- Treat your numbers as yours. Credits depend on your account, model and the questions you ask.

## Task 3: Clean up (optional, after Exercise 10)

> **Wait until after Exercise 10:** Exercise 10 runs technical badge checks against both the SQL Server container and your Snowflake target database. Complete [Exercise 10](#exercise-10-badge-and-feedback) first, then return here if you want to clean up.

1. Remove the SQL Server container and its data.

   ```bash
   bash 01_source.sh --stage teardown --yes
   ```

2. Confirm it is gone.

   ```bash
   docker ps
   ```

3. Drop the Snowflake target only if you no longer need it. This deletes your migrated data:

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -q "DROP DATABASE IF EXISTS <% db %>"
   ```

## Verify

- [ ] Scenarios 1 to 5 returned the expected results
- [ ] `04_usage.sh report` printed a time and credit table
- [ ] You can say in one sentence what AIM did for assessment, conversion, data, tests and SSIS

## Troubleshooting

- *"Incoming request with IP ... is not allowed" (K-23).* Switch network or VPN back.
- *The report shows no credits for the last hours (K-20).* Run it again tomorrow.

## Summary

- **You built:** a migrated and tested TastyBytes database in Snowflake, proven with business queries and a cost report.
- **Business impact:** the same path works for a real SQL Server, with real volumes and a real SSIS runtime to compare against.
- **Next:** [Exercise 10](#exercise-10-badge-and-feedback), then the [AIM badge form](https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform).
- **Where else:** log anything new with the template at the bottom of `KNOWN_ISSUES.md`, then try the flow on one of your own databases.
