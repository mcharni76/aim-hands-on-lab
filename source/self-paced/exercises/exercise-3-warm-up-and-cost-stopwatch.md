# Exercise 3: Warm-up and Cost Stopwatch

- **Time:** 15 min
- **Tasks:** 3
- **Where you work:** Terminal

## Business Value

> **Why this matters to TastyBytes (simulated quote):** "If I cannot tell my boss what the migration cost and how long it took, it did not happen." (Programme manager)

| Before | After |
|---|---|
| The first AIM start fails on a 120 s limit and cost is a guess | The orchestrator is pre-warmed and a lab clock plus credit report give real numbers |

## What You'll Build

A warmed-up local data orchestrator and a stopwatch that records time per phase.

![Warm up once, then time every phase](images/06-warmup-stopwatch.png)

```mermaid
graph LR
  W[05_warmup.sh] --> O[orchestrator ready]
  T[04_usage.sh start] --> M[mark phases] --> R[report]
  style O fill:#29B5E8,stroke:#11567F,color:#fff
```

## Task 1: Warm up

The first orchestrator start applies 92 framework migrations into the `SNOWCONVERT_AI` metadata database. AIM allows only 120 seconds, so a cold start fails and leaves a stale lock (K-11). Do it now with a 20-minute limit.

1. Load your variables.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh
   ```

2. Preview.

   ```bash
   bash 05_warmup.sh --dry-run
   ```

3. Run it, letting it fix what it can.

   ```bash
   bash 05_warmup.sh --fix
   ```

What it does:

- `odbc`: checks the SQL Server ODBC driver and repoints Homebrew's `openssl` link to OpenSSL 3 (the driver does not load with OpenSSL 4)
- `source`: checks snapshot isolation on the source
- `doctor`: runs `scai data doctor`
- `orchestrator`: starts the orchestrator and waits for it

**Expected** (author's run): orchestrator ready in about 56 seconds.

## Task 2: Start the lab clock

1. Start it. Do this before you open AIM.

   ```bash
   bash 04_usage.sh start
   ```

2. Check it.

   ```bash
   bash 04_usage.sh status
   ```

3. Use these during the lab:
   - `bash 04_usage.sh mark <phase>` at the start of each phase, for example `mark assessment`
   - `bash 04_usage.sh pause` and `resume` for breaks, so a lunch break is not counted as work

## Task 3: Know what you will measure

The report reads these views in `SNOWFLAKE.ACCOUNT_USAGE`:

- `USER_AI_USAGE_HISTORY`: AI credits per hour and service type
- `CORTEX_AI_FUNCTIONS_USAGE_HISTORY`: Cortex function usage
- `QUERY_ATTRIBUTION_HISTORY`: warehouse credits per query
- `METERING_HISTORY`: warehouse credits per hour

Usage data lags. The author saw up to about 5 hours, although the documentation says 1 hour (K-20). Run the final report the next day.

## Verify

- [ ] `05_warmup.sh` ends with the orchestrator ready
- [ ] `04_usage.sh status` shows a running clock
- [ ] The OpenSSL link points to version 3:

```bash
ls -la "$(brew --prefix)/opt/openssl"
```

## Troubleshooting

- *Warm-up times out.* Raise the limit:

   ```bash
   bash 05_warmup.sh --ready-timeout 1800
   ```

- *`scai data doctor` fails on ODBC.* Run the ODBC stage with `--fix`. If the driver is missing, see Appendix A, step 9.

   ```bash
   bash 05_warmup.sh --stage odbc --fix
   ```

- *You skipped the warm-up and AIM shows a stale-lock question.* Choose **Wait for it to expire**. Never edit the lock by hand.

## Summary

- **You built:** a warm orchestrator and a running stopwatch.
- **Next:** [Exercise 4](#exercise-4-assessment-in-aim)
