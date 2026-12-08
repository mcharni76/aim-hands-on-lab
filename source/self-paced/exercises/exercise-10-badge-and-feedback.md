# Exercise 10: Badge Quiz and Feedback

- **Time:** 30 min
- **Tasks:** 3
- **Where you work:** Terminal and the online Google Form

## What this earns you

- **AIM Practitioner:** you score 24 or more of 30 points (80%) on the form. The badge is sent to the email address you enter.
- **AIM Preferred Partner:** awarded to a company that has 2 or more AIM Practitioners.

The form scores itself and shows your result as soon as you submit. There is nothing to email and nobody to wait for.

## The form

Open it in your browser:

**https://docs.google.com/forms/d/e/1FAIpQLSeE8YHvXnrLFoXV2rYpR5EqxDRHf-yw7r8ENB2HpjubPm8n8w/viewform**

It has four parts:

| Part | What you do | Points |
|---|---|---:|
| 1. Your details | Name, email, company, role, Mac type, lab suffix | 0 |
| 2. Knowledge quiz | 20 multiple-choice questions | 20 |
| 3. Technical checks | Run one script and enter 5 values from your own database | 10 |
| 4. Lab feedback | Ratings and comments | 0 |

Do not enter passwords, keys or connection details anywhere in the form.

## Task 1: Run the technical checks

The checks read your own Snowflake database and change nothing.

1. Load your variables.

   ```bash
   cd "$HOL_DIR" && source self-paced/scripts/session.sh
   ```

2. Run the check script.

   ```bash
   snow sql -c "$SF_CONN" -D db="$TGT_DB" -f self-paced/sql/badge_checks.sql --format csv
   ```

3. Read the output. It has one row per check. Keep the **ACTUAL** column of each row.

   | ID | What it checks |
   |---|---|
   | TC-06 | Maximum length of `Country.DisplayName` (the converter fix) |
   | TC-07 | Total rows in the ten source tables (data copy) |
   | TC-08 | Rows in `vw_TopSellingItems` for Tonkotsu Ramen with quantity 4 (view rewrite) |
   | TC-09 | United States revenue (data and joins) |
   | TC-10 | Number of countries that have orders (data and joins) |

4. Compare **ACTUAL** with **EXPECTED**. If any row differs, go back to the exercise that produced it before you submit:
   - TC-06, TC-07: [Exercise 6](#exercise-6-wave-1-deploy-data-validation)
   - TC-08: [Exercise 7](#exercise-7-tests-view-function-procedure)
   - TC-09, TC-10: [Exercise 6](#exercise-6-wave-1-deploy-data-validation) and [Exercise 9](#exercise-9-wrap-up-and-business-scenario-validation)

## Task 2: Submit the form

1. Open the form (link above).
2. Fill in **Part 1: your details**. Use an email address you read, because your badge is sent there.
3. Answer the **20 quiz questions** from what you learned. Do not use the guide or another person.
4. In **Part 3**, enter the 5 values from the ACTUAL column. Enter only the value, with no spaces or units.
5. Complete **Part 4: lab feedback**. Honest answers help us improve the lab, and they do not change your score.
6. Click **Submit**. Your score appears on the next page.
7. Take a screenshot of your score page and keep it.

## Task 3: If you did not reach 24

1. Your score page shows which questions you missed. Find them in this table and repeat that exercise.

   | Quiz questions | Topic | Exercise |
   |---|---|---|
   | 16, 17 | Connections and network access | [Exercise 0](#exercise-0-getting-started) |
   | 1, 2 | SMELT build and Docker | [Exercise 1](#exercise-1-source-database) |
   | 4 | Scripted extract, convert and SSIS | [Exercise 2](#exercise-2-aim-project-extract-convert-ssis) |
   | 3 | Warm-up | [Exercise 3](#exercise-3-warm-up-and-cost-stopwatch) |
   | 5, 6, 18 | Assessment and AIM errors | [Exercise 4](#exercise-4-assessment-in-aim) |
   | 7, 8 | Data strategy | [Exercise 5](#exercise-5-migration-setup-and-data-strategy) |
   | 9, 15 | Deploy and data validation | [Exercise 6](#exercise-6-wave-1-deploy-data-validation) |
   | 10, 11 | View rewrite and tests | [Exercise 7](#exercise-7-tests-view-function-procedure) |
   | 12, 13, 14 | SSIS to dbt | [Exercise 8](#exercise-8-ssis-to-dbt) |
   | 19, 20 | Cost report | [Exercise 9](#exercise-9-wrap-up-and-business-scenario-validation) |

2. Re-run the exercise and its **Verify** checklist.
3. Submit the form again. Your latest submission counts.

## Verify

- [ ] You ran `badge_checks.sql` and every ACTUAL value matched EXPECTED
- [ ] You submitted the form and saw your score
- [ ] You scored 24 or more of 30 points, or you know which exercises to repeat

## Troubleshooting

- *The check script says "does not exist or not authorized".* Your `$TGT_DB` is wrong. Run `source self-paced/scripts/session.sh` again and check the printed value.
- *TC-10 shows a different number.* Your database has extra order data. Re-run [Exercise 6](#exercise-6-wave-1-deploy-data-validation), Task 3, and choose **Replace them (full-replace)**.
- *The form says a value is wrong.* Enter the number exactly as the ACTUAL column shows it, for example `195.36`, with no spaces, quotes or currency symbol.
- *The form asks me to sign in or request access.* Open the form link in a private browser window and tell the lab team.

## Summary

- **You did:** proved your migration with five checks from your own database, answered the quiz and sent your feedback.
- **Next:** that is the end of the lab. Thank you.
