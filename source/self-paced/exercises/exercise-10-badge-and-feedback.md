# Exercise 10: Badge Form and Feedback

- **Time:** 20 min
- **Tasks:** 3
- **Where you work:** Terminal and the online badge form

> **Open the badge form:** [Take the AIM badge form](https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform)
>
> Link to copy: `https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform`

## What this earns you

- **AIM Practitioner:** you score 8 or more of 10 points (80%). The badge is sent to the email address you enter.
- **AIM Preferred Partner:** awarded to a company that has 2 or more AIM Practitioners.

The form scores itself and shows your result as soon as you submit. There is nothing to email.

## What the form asks

| Part | What you do | Points |
|---|---|---:|
| 1. Your details | Name, email, company, role, Mac type | 0 |
| 2. Knowledge | 5 multiple-choice questions | 5 |
| 3. Technical checks | 1 check on your Mac and 4 checks on your Snowflake database | 5 |
| 4. Lab feedback | Ratings and comments | 0 |

Do not enter passwords, keys or connection details anywhere in the form.

## Task 1: Run the technical checks

You will answer questions 6 to 10 from the output of these commands. They only read data.

1. Load your variables.

   ```bash
   cd "${HOL_DIR:-$HOME/aim-hol/aim-hol-kit}" && source self-paced/scripts/session.sh
   ```

2. **Local check (question 6).** Check your SQL Server source on your Mac.

   ```bash
   bash 01_source.sh --stage verify
   ```

   Find the line `tables:` under `Objects in TastyBytesDB_...`. The number after it is your answer to question 6.

3. **Snowflake checks (questions 7 to 10).** Run the check script against your own database.

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/badge_checks.sql --format csv
   ```

4. Keep the **ACTUAL** column of each row.

   | Question | Row | What it checks |
   |---:|---|---|
   | 6 | `tables:` line | Tables in your local SQL Server source |
   | 7 | TC-06 | Maximum length of `Country.DisplayName` (the converter fix) |
   | 8 | TC-07 | Total rows in the ten source tables (data copy) |
   | 9 | TC-08 | Rows in `vw_TopSellingItems` for Tonkotsu Ramen with quantity 4 (view rewrite) |
   | 10 | TC-09 | United States revenue (data and joins) |

5. Compare **ACTUAL** with **EXPECTED**. If a value differs, go back to the exercise that produced it before you submit:
   - Question 6: [Exercise 1](#exercise-1-source-database)
   - Questions 7 and 8: [Exercise 6](#exercise-6-wave-1-deploy-data-validation)
   - Question 9: [Exercise 7](#exercise-7-tests-view-function-procedure)
   - Question 10: [Exercise 6](#exercise-6-wave-1-deploy-data-validation)

## Task 2: Submit the form

1. Open the form: [Take the AIM badge form](https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform).
2. Fill in **Part 1: your details**. Use an email address you read, because your badge is sent there.
3. Answer the **5 knowledge questions** from what you learned. Do not use the guide or another person.
4. In **Part 3**, enter the 5 values from Task 1. Enter only the value, with no spaces or units.
5. Complete **Part 4: lab feedback**. Honest answers help us improve the lab, and they do not change your score.
6. Click **Submit**. Your score appears on the next page.
7. Take a screenshot of your score page and keep it.

## Task 3: If you did not reach 8

1. Your score page shows which questions you missed. Find them in this table and repeat that exercise.

   | Question | Topic | Exercise |
   |---:|---|---|
   | 1 | Scripted extract, convert and SSIS | [Exercise 2](#exercise-2-aim-project-extract-convert-ssis) |
   | 2 | Warm-up | [Exercise 3](#exercise-3-warm-up-and-cost-stopwatch) |
   | 3 | The `Country` converter fix | [Exercise 6](#exercise-6-wave-1-deploy-data-validation) |
   | 4 | Procedure tests and snapshots | [Exercise 7](#exercise-7-tests-view-function-procedure) |
   | 5 | Accept without a live run | [Exercise 8](#exercise-8-ssis-to-dbt) |
   | 6 | Local SQL Server source | [Exercise 1](#exercise-1-source-database) |
   | 7, 8, 10 | Deploy and data validation | [Exercise 6](#exercise-6-wave-1-deploy-data-validation) |
   | 9 | View rewrite | [Exercise 7](#exercise-7-tests-view-function-procedure) |

2. Re-run the exercise and its **Verify** checklist.
3. Submit the form again. Your latest submission counts.

## Verify

- [ ] You ran `bash 01_source.sh --stage verify` and `badge_checks.sql`, and every ACTUAL value matched EXPECTED
- [ ] You submitted the form and saw your score
- [ ] You scored 8 or more of 10, or you know which exercises to repeat

## Troubleshooting

- *The check script says "does not exist or not authorized".* Your `$TGT_DB` is wrong. Run `source self-paced/scripts/session.sh` again and check the printed value.
- *`01_source.sh --stage verify` says the container is not running.* Start Docker Desktop, then run `bash 01_source.sh` again (Exercise 1).
- *The form says a value is wrong.* Enter the number exactly as shown, for example `195.36`, with no spaces, quotes or currency symbol.
- *The form asks me to sign in or request access.* Open the form link in a private browser window and tell the lab team.

## Summary

- **You did:** proved your migration with five checks from your own Mac and database, answered five questions and sent your feedback.
- **Next:** that is the end of the lab. Thank you.
