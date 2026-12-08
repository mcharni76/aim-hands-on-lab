# AIM Hands-On Lab: partner invitation email templates

Fill the {{placeholders}} before sending. Open items you still need to confirm are listed at the end.

---

## 1. Invitation (main email)

**Subject:** Take the Snowflake AIM Hands-On Lab on your own Mac, earn an AIM badge

Hi {{first_name}},

We are opening the **Snowflake AIM Hands-On Lab** to interested partners, and I would like {{company}} to take part.

**What it is**
You migrate a SQL Server 2022 database to your own Snowflake account with the Snowflake AIM app. You assess, convert, deploy, copy and validate data, test code, and turn an SSIS package into a dbt project. The data is synthetic, so nothing touches production.

**How it works**
- **Self-paced:** you run it on your own Mac, Apple Silicon or Intel, when it suits you. It takes about 4.5 hours.
- **Everything is written down:** one offline guide with every command, every AIM answer and the fixes for the issues we met.
- **Prove it:** a short script reads your own database, and an online form scores 10 questions (5 knowledge, 5 checks from your own Mac and Snowflake) immediately.

**Badges**
- **AIM Practitioner** for each person who scores 8 of 10 (80%) on the form.
- **AIM Preferred Partner** for each company with **2 or more** AIM Practitioners.

**Get the package**
Download: {{download_link}}

It contains the student guide, the lab kit, and the SMELT source for both Mac types. Start with Exercise 0 in the guide. Appendix A lists everything to install, and `bash 00_prereqs.sh` checks your Mac and Snowflake account.

**What you need**
- A Mac with Docker Desktop and the Snowflake AIM app
- A non-production Snowflake account, where you can create databases and warehouses (a trial works)

**Questions? Join the clinic**
We are running a one-hour clinic for interested partners. Bring your questions about the lab, the badges or the setup.
- When: {{webinar_date_time}}
- Join: {{webinar_link}}
You can take the lab before or after the clinic.

**Submit when you finish**
{{form_instruction}}

If it helps, nominate a second person from your team now, so {{company}} can reach the Preferred Partner badge together.

Thank you, and good luck.

{{sender_name}}
{{sender_title}}, Snowflake
{{sender_email}}

---

## 2. Short version (chat or quick note)

Hi {{first_name}}, we have a self-paced Snowflake AIM lab for partners: migrate SQL Server to Snowflake on your own Mac in about 4.5 hours, then take an online quiz to earn the **AIM Practitioner** badge. Two Practitioners at {{company}} earn the **AIM Preferred Partner** badge. Package: {{download_link}}. Clinic for questions: {{webinar_date_time}}, {{webinar_link}}.

---

## 3. Reminder before the clinic (send 1 or 2 days before)

**Subject:** Reminder: AIM lab clinic on {{webinar_date_time}}

Hi {{first_name}},

A reminder that the one-hour AIM lab clinic is on **{{webinar_date_time}}**.

Join: {{webinar_link}}

It helps if you have looked at the guide first. Open `html/aim-self-paced-student-guide.html` and read Exercise 0 and Appendix A. Bring any questions about the setup, the lab or the badges.

If you have not yet downloaded the package: {{download_link}}

{{sender_name}}

---

## 4. Follow-up after the clinic

**Subject:** AIM lab: next steps after the clinic

Hi {{first_name}},

Thank you for joining the clinic. Here is what to do next.

1. Download the package: {{download_link}}
2. Run Appendix A and `bash 00_prereqs.sh` to check your setup.
3. Work through Exercises 0 to 9, then take the form in Exercise 10.
4. Tell us who from {{company}} is taking part, so we can track the Preferred Partner badge.

The answers to the questions we heard in the clinic:
{{clinic_qa_summary}}

{{sender_name}}

---

## 5. Nudge to a partner who started but has not submitted

**Subject:** Finishing the AIM lab: anything blocking you?

Hi {{first_name}},

I noticed you have not yet submitted the AIM lab form. Is anything blocking you? The guide's troubleshooting sections cover the common issues: network access to Snowflake, the Docker setup, and AIM prompts that time out.

If you are stuck, reply with the exercise number and the message you see, and I will help.

{{sender_name}}

---

## Placeholders

| Placeholder | Meaning |
|---|---|
| {{first_name}}, {{company}} | The partner contact and their company |
| {{download_link}} | Where the package ZIP files are stored |
| {{webinar_date_time}}, {{webinar_link}} | Clinic date, time and time zone, and the join link |
| {{form_instruction}} | One line pointing to Exercise 10, which links to the form |
| {{sender_name}}, {{sender_title}}, {{sender_email}} | Your signature |
| {{clinic_qa_summary}} | Short list of questions and answers from the clinic |

## Still to confirm before sending

- **Download link:** where the guide ZIP, lab kit ZIP and the two SMELT ZIPs are hosted. Partners need all four, and the correct SMELT for their Mac.
- **AIM app source:** Appendix A, step 10 does not yet say where partners get the AIM app.
- **Clinic date, time and link.**
- **Badge delivery:** who sends the badge, and the issuing link.
- **Contact address:** which mailbox partners should reply to.
