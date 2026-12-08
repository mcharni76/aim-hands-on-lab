# AIM Hands-On Lab: SQL Server to Snowflake on your Mac

A self-paced lab. You migrate a synthetic SQL Server 2022 database (TastyBytes) to **your own Snowflake account** with the **Snowflake AIM** app, from your own Mac. When you finish, an online quiz scores you and earns an **AIM Practitioner** badge.

- **Time:** about 4.5 hours (an estimate)
- **You need:** a Mac (Apple Silicon or Intel), Docker Desktop, the Snowflake AIM app, and a non-production Snowflake account
- **Data:** synthetic, 185 rows, safe to share

## What you will learn

- What AIM does, and how its phases fit together
- How to build a disposable SQL Server source on your Mac
- How scripts convert code before the AI agent starts, at 0 AI credits
- How to assess a source, deploy, copy data and validate 185 rows
- How to test a view, a function and a procedure against the original behaviour
- How to turn an SSIS package into a dbt project
- How to prove the result with queries and a cost report

## Badges

| Badge | For | How you earn it |
|---|---|---|
| **AIM Practitioner** | An individual | Score 8 of 10 points (80%) on the online form |
| **AIM Preferred Partner** | A company | The company has 2 or more AIM Practitioners |

## Step 1: Download the package

All files are in the [latest release](../../releases/latest). You need **three** files: the guide, the kit, and the SMELT zip that matches your Mac.

| File | What it is | Needed? |
|---|---|---|
| `aim-hol-self-paced-mac.zip` | The lab guide (one offline HTML file) and helper scripts | Yes |
| `aim-hol-kit.zip` | Setup scripts, AIM answer sheet, known issues | Yes |
| `smelt-tastybytes-sql2022-darwin-arm64.zip` | SQL Server source for **Apple Silicon** | If your Mac is Apple Silicon |
| `smelt-tastybytes-sql2022-darwin-amd64.zip` | SQL Server source for **Intel** | If your Mac is Intel |
| `AIM-HOL-Partner-Package.zip` | All of the above in one 16 MB file | Optional shortcut |
| `SHA256SUMS.txt` | Checksums to verify the downloads | Optional |

Check which Mac you have.

```bash
uname -m
```

- `arm64` means Apple Silicon. Download the `darwin-arm64` SMELT zip.
- `x86_64` means Intel. Download the `darwin-amd64` SMELT zip.

Download to `~/Downloads`. From Terminal, for example for an Apple Silicon Mac:

```bash
cd ~/Downloads
```

```bash
curl -L -O https://github.com/mcharni76/aim-hands-on-lab/releases/download/v1.0.0/aim-hol-kit.zip
```

```bash
curl -L -O https://github.com/mcharni76/aim-hands-on-lab/releases/download/v1.0.0/aim-hol-self-paced-mac.zip
```

```bash
curl -L -O https://github.com/mcharni76/aim-hands-on-lab/releases/download/v1.0.0/smelt-tastybytes-sql2022-darwin-arm64.zip
```

For an Intel Mac, replace the last file name with `smelt-tastybytes-sql2022-darwin-amd64.zip`.

## Step 2: Unpack in the right place

Everything goes in one working folder, `~/aim-hol`. **SMELT goes next to the kit, not inside it.**

```text
~/aim-hol/
  aim-hol-kit/                                  <- from aim-hol-kit.zip (you work here)
    self-paced/                                 <- from aim-hol-self-paced-mac.zip
  smelt-tastybytes-sql2022-darwin-<arch>/       <- from the SMELT zip for your Mac
```

1. Create the working folder and unzip the kit.

   ```bash
   mkdir -p ~/aim-hol && unzip -q ~/Downloads/aim-hol-kit.zip -d ~/aim-hol
   ```

2. Unzip the guide **inside** the kit folder.

   ```bash
   unzip -q ~/Downloads/aim-hol-self-paced-mac.zip -d ~/aim-hol/aim-hol-kit
   ```

3. Unzip SMELT **next to** the kit. Use **one** of these.

   Apple Silicon:

   ```bash
   unzip -q ~/Downloads/smelt-tastybytes-sql2022-darwin-arm64.zip -d ~/aim-hol
   ```

   Intel:

   ```bash
   unzip -q ~/Downloads/smelt-tastybytes-sql2022-darwin-amd64.zip -d ~/aim-hol
   ```

4. Check the layout.

   ```bash
   ls ~/aim-hol ~/aim-hol/aim-hol-kit
   ```

   You should see `aim-hol-kit` and one `smelt-tastybytes-...` folder in the first list, and `00_prereqs.sh`, `ANSWER_SHEET.md` and `self-paced` in the second.

## Step 3: Launch the guide

Open the guide in your browser. It is one offline file with a sidebar and a Copy button on every command.

```bash
open ~/aim-hol/aim-hol-kit/self-paced/html/aim-self-paced-student-guide.html
```

Start with **Exercise 0**. It introduces AIM, sets your names and checks your Mac. If anything is missing, **Appendix A** lists every install, step by step.

## Step 4: Work the lab

| Exercise | Focus | Time |
|---|---|---:|
| 0. Getting started | AIM intro, your names, prerequisites check | 20 min |
| 1. Source database | SMELT and Docker Desktop | 30 min |
| 2. AIM project | Extract, convert and register SSIS | 25 min |
| 3. Warm-up and stopwatch | Orchestrator and usage tracking | 15 min |
| 4. Assessment | Full assessment and waves | 30 min |
| 5. Migration setup | ETL and data strategy | 25 min |
| 6. Wave 1 | Deploy, copy and validate 185 rows | 40 min |
| 7. Tests | View, function and procedure | 30 min |
| 8. SSIS to dbt | Stabilize and deploy dbt | 30 min |
| 9. Wrap-up | Business validation and cost report | 30 min |
| 10. Badge quiz and feedback | Online form, scored instantly | 30 min |
| Appendix A | Install every prerequisite on a Mac | once |

Every exercise ends with a **Verify** checklist. Do not continue until it is all ticked.

## Step 5: Earn your badge

Exercise 10 links the online form. It scores 5 knowledge questions and 5 checks that you read from your own Mac and Snowflake database. Your score appears when you submit.

## What you need before you start

- A Mac, Apple Silicon or Intel
- Docker Desktop
- The Snowflake AIM app, a free download: [Download Snowflake AIM](https://www.snowflake.com/en/migrate-to-the-cloud/modernization/) (the lab was written against version 2.55.0-Pr, and newer versions may word questions differently)
- Snowflake CLI, Python 3.10+, Git, and the Microsoft ODBC Driver 18
- A **non-production** Snowflake account where you can create databases and warehouses (a trial works)
- A Snowflake network policy that allows your current IP

Appendix A installs all of this, and `bash 00_prereqs.sh` checks it.

## What is in this repository

```text
.
  README.md                       this file
  package/
    START-HERE.md                 the same unpack steps, shipped inside the package
    SHA256SUMS.txt                checksums of the downloadable files
  source/
    lab-kit/                      scripts, answer sheet, known issues (source of aim-hol-kit.zip)
    self-paced/                   the guide: exercises, images, SQL, scripts, built HTML
  delivery/
    AIM_HOL_Self_Paced_Delivery_Deck.html     slides that explain the delivery model
    AIM_HOL_Partner_Invitation_Emails.md      invitation and follow-up email templates
```

The ZIP files are in the [Releases](../../releases) section, not in the repository history.

## Rebuild the guide (maintainers)

The HTML guide is built from the Markdown in `source/self-paced/exercises/` and the images in `source/self-paced/images/`.

```bash
python3 source/self-paced/_build/build_student_guide.py
```

Open the result at `source/self-paced/html/aim-self-paced-student-guide.html`.

## Notes

- **Data:** the TastyBytes data is synthetic. The SQL Server login `demo_user` in the kit is a public lab default, not a real credential.
- **Estimates:** the 4.5-hour time and the AI credit numbers in the guide are reference values from the author's run. Yours will differ.
- **Support:** use the clinic webinar, or open an issue in this repository.
- **License:** no license has been chosen yet. Until one is added, the usual copyright rules apply and you should ask before reusing the material.
