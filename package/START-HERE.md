# AIM Hands-On Lab: Start Here

Migrate a SQL Server 2022 database to Snowflake on your own Mac with the Snowflake AIM app. Self-paced, about 4.5 hours, and you earn an AIM badge at the end.

## What is in this package

| Folder | File | What it is | Do you need it? |
|---|---|---|---|
| `1-student-guide` | `aim-hol-self-paced-mac.zip` | The step-by-step lab guide (one offline HTML file) and helper scripts | Yes |
| `2-lab-kit` | `aim-hol-kit.zip` | Setup scripts, AIM answer sheet and known issues | Yes |
| `3-smelt` | `smelt-tastybytes-sql2022-darwin-arm64.zip` | SQL Server source for **Apple Silicon** Macs | Only if your Mac is Apple Silicon |
| `3-smelt` | `smelt-tastybytes-sql2022-darwin-amd64.zip` | SQL Server source for **Intel** Macs | Only if your Mac is Intel |

Pick **one** SMELT zip. To find out which Mac you have, run this in Terminal:

```bash
uname -m
```

- `arm64` means Apple Silicon. Use the `darwin-arm64` zip.
- `x86_64` means Intel. Use the `darwin-amd64` zip.

## Where everything goes

Create one working folder, `~/aim-hol`, and unzip everything into it. **SMELT goes next to the kit, not inside it.**

```text
~/aim-hol/
  aim-hol-kit/                                  <- from 2-lab-kit/aim-hol-kit.zip
    self-paced/                                 <- from 1-student-guide/aim-hol-self-paced-mac.zip
  smelt-tastybytes-sql2022-darwin-<arch>/       <- from 3-smelt (one zip only)
```

## Unpack in four commands

Run these from the folder where you saved the package. Use **one** of the two SMELT commands.

1. Create the working folder and unzip the kit.

   ```bash
   mkdir -p ~/aim-hol && unzip -q 2-lab-kit/aim-hol-kit.zip -d ~/aim-hol
   ```

2. Unzip the guide **inside** the kit folder.

   ```bash
   unzip -q 1-student-guide/aim-hol-self-paced-mac.zip -d ~/aim-hol/aim-hol-kit
   ```

3. Unzip SMELT **next to** the kit. Apple Silicon:

   ```bash
   unzip -q 3-smelt/smelt-tastybytes-sql2022-darwin-arm64.zip -d ~/aim-hol
   ```

   Intel:

   ```bash
   unzip -q 3-smelt/smelt-tastybytes-sql2022-darwin-amd64.zip -d ~/aim-hol
   ```

4. Open the guide in your browser.

   ```bash
   open ~/aim-hol/aim-hol-kit/self-paced/html/aim-self-paced-student-guide.html
   ```

Then follow **Exercise 0** in the guide. **Appendix A** lists everything you need to install, and the guide checks your Mac and Snowflake account before the lab starts.

## What you need

- A Mac, Apple Silicon or Intel
- A non-production Snowflake account where you can create databases and warehouses (a trial works)
- Docker Desktop and the Snowflake AIM app. AIM is a free download: https://www.snowflake.com/en/migrate-to-the-cloud/modernization/ (click Download for free). Appendix A explains how to install both

## Earn your badge

When you finish, open the online form linked in Exercise 10. It scores 5 knowledge questions and 5 checks from your own Mac and Snowflake database. 8 of 10 points earns the **AIM Practitioner** badge. A company with 2 or more Practitioners earns **AIM Preferred Partner**.

## Questions

Join the one-hour clinic: {{webinar_date_time}}, {{webinar_link}}. Or reply to the email that sent you this package.

## Verify your download (optional)

`SHA256SUMS.txt` lists a checksum for every file. To check, run this in the package folder:

```bash
shasum -a 256 -c SHA256SUMS.txt
```
