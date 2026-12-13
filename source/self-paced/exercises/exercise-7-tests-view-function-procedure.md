# Exercise 7: Tests for the View, Function and Procedure

- **Time:** 30 min
- **Tasks:** 4
- **Where you work:** Snowflake AIM app and Terminal

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "A converted procedure that compiles is not a procedure that behaves." (QA lead)

| Before | After |
|---|---|
| Hand-written regression scripts | AIM generates tests and runs them against SQL Server, so the Snowflake result is compared with the original behaviour |

## What You'll Build

Tests for `vw_TopSellingItems`, `fn_FormatCustomerName` and `sp_UpdateInventory`, with the view rewritten.

![Tests compare behaviour, not just syntax](images/10-tests.png)

```mermaid
graph LR
  V[View: TOP 1 PERCENT rewritten] --> T1[rows match source]
  F[fn_FormatCustomerName] --> T2[14/14 tests]
  P[sp_UpdateInventory] --> T3[21/21 tests in a snapshot]
  style T2 fill:#29B5E8,stroke:#11567F,color:#fff
  style T3 fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Choose the objects

1. Mark the phase.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh && bash 04_usage.sh mark tests
   ```

2. Answer AIM:

| AIM asks | You answer | Why |
|---|---|---|
| Which objects next? | **View, function, procedure** | `TOP 1 PERCENT` is rewritten here |
| Procedure tests update `Inventory` in SQL Server: how to handle? | **Check isolation first** | Tests run inside a snapshot and are undone |
| Snapshot isolation is off: how to proceed? | **Enable it, then test** | You should **not** see this, because `01_source.sh` already enabled it |
| Test schemas database? | **TASTYBYTESDB_`<SUFFIX>`** (recommended) | Needs CREATE SCHEMA/TABLE/FUNCTION/PROCEDURE |

3. If you do see the snapshot question (K-12), run this, then tell AIM `done`:

   ```bash
   bash 01_source.sh --stage aimprep
   ```

## Task 2: Understand the view rewrite

SQL Server's `TOP 1 PERCENT` has no Snowflake equivalent, so AIM rewrites it. Query the result.

1. Run the view.

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -q "SELECT * FROM <% db %>.TASTYBYTES.VW_TOPSELLINGITEMS"
   ```

**Expected** (synthetic data, so the same for everyone):

| MENUITEMID | ITEMNAME | TOTALQUANTITYSOLD | TOTALREVENUE | RANKINGBASIS |
|---|---|---|---|---|
| 7 | Tonkotsu Ramen | 4 | 59.96 | By Quantity |
| 7 | Tonkotsu Ramen | 4 | 59.96 | By Revenue |

AIM compares this with the SQL Server view and reports that the rows match.

## Task 3: Read the test results

**Expected:**

| Object | Tests | Result |
|---|---|---|
| `vw_TopSellingItems` | row comparison | Rows match the source |
| `fn_FormatCustomerName` | 14 | 14/14 passed |
| `sp_UpdateInventory` | 21 | 21/21 passed |

The tests run against SQL Server, where the original behaviour lives, and against the converted code in Snowflake.

## Task 4: Record the phase

1. Mark it done.

   ```bash
   bash 04_usage.sh mark tests-done
   ```

## Verify

- [ ] The view returns Tonkotsu Ramen with quantity 4
- [ ] The function passed 14/14 and the procedure 21/21
- [ ] `Inventory` in SQL Server is unchanged after the procedure tests (the snapshot was undone)

## Troubleshooting

- *AIM asks to enable snapshot isolation (K-12).* Run `bash 01_source.sh --stage aimprep`, then say `done`.
- *A test fails.* Ask AIM to explain the difference before you accept a fix. Re-check the setup:

   ```bash
   bash 03_aim_project.sh --stage test
   ```

## Reference metrics

- About 2.53 AI credits for tests in the author's run.

## Summary

- **You built:** proof that the view, function and procedure behave like the originals.
- **Next:** [Exercise 8](#exercise-8-ssis-to-dbt)
