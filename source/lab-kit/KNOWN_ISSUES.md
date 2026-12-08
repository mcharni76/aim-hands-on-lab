# AIM HOL · Known issues and workarounds

Things you may run into during the lab, and what to do. Most apply to both macOS and Windows; OS-specific rows say so. Commands like `bash 0x_*.sh` are the macOS helpers; on Windows use the matching step in `WINDOWS_SETUP.md`. If something isn't listed here, log it with the template at the bottom and tell your facilitator.

| ID | When | Symptom | What to do |
|---|---|---|---|
| K-01 | Setup · macOS | macOS says `smelt` "cannot be opened", or the process is killed | `bash 00_prereqs.sh --fix`, or `xattr -dr com.apple.quarantine <smelt folder>` |
| K-02 | Setup | SQL Server container restarts, or exits with code 139 / `SIGSEGV` | You're on Podman 5. Use Docker Desktop, or Podman 6+ with `[machine] rosetta = true`. Force one with `SMELT_RUNTIME=docker` |
| K-03 | Setup | `smelt setup` warns *"MSSQL_SA_PASSWORD variable is not set"* | Harmless; setup still succeeds. Ignore it |
| K-04 | Setup | `scai: command not found` | `scai` ships inside the AIM app. macOS: `bash 00_prereqs.sh --section tools --fix`. Windows: add the folder containing `scai.exe` to your PATH |
| K-05 | Setup | *Python 3.10+ missing* | macOS ships 3.9: `brew install python`. Windows: `winget install Python.Python.3.12` |
| K-06 | Setup / data migration | ODBC Driver 18 missing | macOS: `brew tap microsoft/mssql-release && HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18`. Windows: Microsoft's x64 installer |
| K-06b | Data migration · macOS | AIM asks to *"repoint Homebrew's openssl link"* | The driver needs OpenSSL 3: `bash 05_warmup.sh --stage odbc --fix` |
| K-07 | Setup | AIM or `snow` uses the wrong Snowflake account | `snow connection set-default <your-conn>`, and check that no `SNOWFLAKE_DEFAULT_CONNECTION_NAME` is exported in your shell |
| K-08 | Reset | `smelt teardown` prints *"Cancelled."* and removes nothing | It needs a typed `y`. macOS: `bash 01_source.sh --stage teardown --yes`. Windows: run `.\smelt.exe teardown` in an interactive PowerShell window and type `y` |
| K-09 | Opening AIM | *Migration extras* is ticked automatically, and the SSIS package isn't in the project | Expected with the scripted flow. `bash 03_aim_project.sh --stage ssis,convert,profile` adds it |
| K-10 | Opening AIM | Header shows *No profile* / *Database Bindings: None* | Normal. Bindings exist only after convert; the header switches to *sandbox* when AIM creates its own profile |
| K-11 | Migration setup | *"The local orchestrator did not become ready … 120 s"* or a **stale lock** question | Run `bash 05_warmup.sh` the day before. If it happens live: choose **Wait for it to expire**; never hand-edit the lock |
| K-12 | Tests | AIM asks to *enable snapshot isolation* | `bash 01_source.sh --stage aimprep`, then tell AIM "done" |
| K-13 | Deploy | `TastyBytes.Country` fails to deploy (`DisplayName` column) | Tell AIM: *"Fix Country: make DisplayName a VARCHAR(9) computed column, redeploy it, then continue."* |
| K-14 | SSIS → dbt | AIM asks where the `CREATE TABLE` for `TastyBytes.DailySalesAgg` is | Paste `<lab>/tastybytes-sqlserver-to-snowflake/etl/ssis/ddl/DailySalesAgg.sql` |
| K-15 | SSIS → dbt | Shared ETL helper `BuildDbtVarsJsonUDF` won't compile on the first deploy | Choose **Diagnose further**. A second deploy succeeds |
| K-16 | SSIS → dbt | After answering the cards, AIM doesn't move on | Type: *"Both cards answered. Save the package and DailySalesAgg to main and close out wave 1."* |
| K-17 | Assessment | The downloaded report's section links give `ERR_FILE_NOT_FOUND` | Open `<project>/assessment/report/index.html` directly, or extract `assessment/assessment-report.zip` |
| K-18 | Any time | Red error *"Could not reach the Cortex Agent API"* | Network or VPN blip. Wait a few seconds and type `continue` |
| K-19 | Any time | AIM waits on a Bash permission prompt and then times out | Choose **Always allow** for Bash, or approve each prompt |
| K-20 | Cost report | `04_usage.sh report` shows no credits for the last hours | Usage data lags (we've seen up to ~5 h). Run the report again the next day |
| K-21 | SSIS → dbt | The package is *accepted without a live run* | Expected: the lab has no SSIS runtime. The data flow is checked against SQL Server instead |
| K-22 | SSIS → dbt | `etl_logs` gets "start" for both the start and the end of a run | Known behaviour of the sample package; AIM keeps it as-is |
| K-23 | Any time | *"Incoming request with IP … is not allowed to access Snowflake"* | The account's network policy blocks your current IP (often after switching VPN or network). Switch back, or ask the account admin to allow your IP. `00_prereqs.sh` shows the blocked IP |

---

## Log a new issue

Copy this block into a new file (or your notes), fill it in, and send it to your facilitator. In the AIM app, also use the blue **Feedback** button.

```markdown
### MIG-NN · <short title> · <High|Medium|Low>
- **Phase:** setup · assessment · migration setup · deploy · data migration · validation · tests · SSIS → dbt
- **Object(s):** e.g. TastyBytes.vw_TopSellingItems
- **What I did:** what you clicked or ran
- **Expected:**
- **Actual:** error text, screenshot, or a log line from ~/.snowflake/scai/logs/
- **Workaround (if any):**
```

Tip: before reporting, re-run the matching setup stage (for example `bash 03_aim_project.sh --stage test`) to rule out a setup problem.
