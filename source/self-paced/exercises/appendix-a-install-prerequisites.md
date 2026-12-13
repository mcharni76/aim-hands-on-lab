# Appendix A: Install Prerequisites

- **Time:** 45 to 90 min, once
- **Audience:** a Mac that has none of the lab tools yet
- **Rule:** do the steps in order. After each step, run its **Check** command. Do not continue until the check passes.

> Your Mac may already have some of these. Run `bash 00_prereqs.sh` first (Exercise 0, Task 5). It tells you exactly which steps below you still need.

## What you need

- A Mac running a recent macOS. Both kinds of Mac are supported:
  - **Apple Silicon** (M1 or later): use the `darwin-arm64` SMELT build. Do step 7 (Rosetta).
  - **Intel**: use the `darwin-amd64` SMELT build. Skip step 7 (Rosetta). Homebrew lives in `/usr/local` instead of `/opt/homebrew`.
- To see which you have, run `uname -m`. `arm64` means Apple Silicon and `x86_64` means Intel.
- At least 4 GB of memory to give Docker, about 5 GB of free disk, and port 1433 free.
- A Snowflake account you may create databases and warehouses in. A free trial works.
- Administrator rights on your Mac.

## Step 1: Command line developer tools and Git

1. Install the tools. A window opens. Click **Install**.

   ```bash
   xcode-select --install
   ```

2. **Check:**

   ```bash
   git --version
   ```

## Step 2: Homebrew

1. Install Homebrew, the package manager used for every later step.

   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. Add Homebrew to your `PATH`, as the installer's "Next steps" tell you. Use the command for your Mac.

   Apple Silicon:

   ```bash
   echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile && eval "$(/opt/homebrew/bin/brew shellenv)"
   ```

   Intel:

   ```bash
   echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile && eval "$(/usr/local/bin/brew shellenv)"
   ```

3. **Check:**

   ```bash
   brew --version
   ```

## Step 3: Python 3.10 or later

macOS ships an older Python (3.9). The lab scripts need 3.10+.

1. Install it.

   ```bash
   brew install python
   ```

2. **Check:** it prints 3.10 or higher.

   ```bash
   python3 --version
   ```

## Step 4: Snowflake CLI

1. Install it.

   ```bash
   brew install snowflake-cli
   ```

2. **Check:**

   ```bash
   snow --version
   ```

## Step 5: A Snowflake connection

The lab uses one named connection. Key-pair or SSO sign-in avoids repeated MFA prompts.

1. Create the connection. Answer the prompts: account identifier, user, and an authenticator.

   ```bash
   snow connection add
   ```

   - Choose a short name, for example `hol`. You will put it in `local.env` as `SF_CONN` in Exercise 0.
   - Set the role to one that can create databases and warehouses (`ACCOUNTADMIN` is fine in a trial).
   - Set a warehouse, for example `COMPUTE_WH`.

2. **Check:**

   ```bash
   snow connection test -c <connection-name>
   ```

   - Replace `<connection-name>` with the name you chose. `Status` must be `OK`.

### Account settings the lab needs

Run these as a user with the right role. You only need to change what is missing.

1. Your role needs `CREATE DATABASE` and `CREATE WAREHOUSE` (skip if you use `ACCOUNTADMIN`).

   ```sql
   GRANT CREATE DATABASE, CREATE WAREHOUSE ON ACCOUNT TO ROLE <your_role>;
   ```

2. Cortex AI must be reachable from your region. Check the setting.

   ```sql
   SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION' IN ACCOUNT;
   ```

3. If the value is `DISABLED`, an administrator can enable it.

   ```sql
   ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION';
   ```

4. Make sure your network policy allows your current IP. If you see *"Incoming request with IP ... is not allowed"* (K-23), switch network or VPN, or ask the account admin to allow your IP.

## Step 6: Make your connection the default

1. Set it.

   ```bash
   snow connection set-default <connection-name>
   ```

2. Make sure no environment variable overrides it.

   ```bash
   echo "${SNOWFLAKE_DEFAULT_CONNECTION_NAME:-not set}"
   ```

   - If it prints a name, unset it for this window with `unset SNOWFLAKE_DEFAULT_CONNECTION_NAME`.
   - Every lab command also passes `-c "$SF_CONN"` (which you will set in Exercise 0), so the lab works either way.

## Step 7: Rosetta (Apple Silicon only)

**Intel Mac: skip this step.**

SQL Server 2022 ships only as an x64 image. Rosetta lets it run on an Apple Silicon Mac.

1. Install it.

   ```bash
   softwareupdate --install-rosetta --agree-to-license
   ```

2. **Check:** it prints `i386` on Apple Silicon.

   ```bash
   arch -x86_64 uname -m
   ```

## Step 8: Docker Desktop

Use **Docker Desktop**. Podman 5 crashes SQL Server (K-02). Podman 6 or later works if you set `rosetta = true`.

1. Install it.

   ```bash
   brew install --cask docker
   ```

2. Open it once and accept the terms.

   ```bash
   open -a Docker
   ```

3. In Docker Desktop, open **Settings, Resources** and give it at least 4 GB of memory. The author used 11 GB.
4. Wait until Docker Desktop says it is running. **Check:**

   ```bash
   docker info --format '{{.ServerVersion}}'
   ```

## Step 9: SQL Server ODBC driver and OpenSSL 3

AIM's data copy reads SQL Server through the Microsoft ODBC Driver 18. The driver needs **OpenSSL 3**.

1. Add Microsoft's Homebrew tap.

   ```bash
   brew tap microsoft/mssql-release
   ```

2. Install the driver. This accepts Microsoft's licence terms.

   ```bash
   HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18
   ```

3. Install OpenSSL 3.

   ```bash
   brew install openssl@3
   ```

4. Point Homebrew's generic `openssl` link at version 3.

   ```bash
   ln -sfn openssl@3 "$(brew --prefix)/opt/openssl"
   ```

5. **Check:** the link must show `openssl@3`.

   ```bash
   ls -la "$(brew --prefix)/opt/openssl"
   ```

> The lab script `05_warmup.sh --stage odbc --fix` does step 4 for you.

## Step 10: Snowflake AIM app

1. Open the Snowflake AIM page and click **Download for free**:

   ```bash
   open "https://www.snowflake.com/en/migrate-to-the-cloud/modernization/"
   ```

   The lab was written against version 2.55.0-Pr. The page may offer a newer version, and newer versions can word their questions differently. Pick the equivalent **(recommended)** option unless the guide says otherwise.
2. Open the downloaded installer and follow it. If it is a disk image, drag the app into `/Applications`.
3. Open the app once and sign in, so it creates its settings.
4. **Check:**

   ```bash
   ls -d /Applications/Snowflake*AIM*.app
   ```

   It should list the AIM app. The exact app name can differ between versions.

## Step 11: The `scai` command

`scai` is the command-line tool inside the AIM app. The lab scripts call it, so it must be on your `PATH`.

1. Let the lab script link it. Run it from your unpacked `aim-hol-kit` folder (the one that contains `00_prereqs.sh`; see Step 12 below if you have not unpacked it yet).

   ```bash
   bash 00_prereqs.sh --section tools --fix
   ```

2. **Check:**

   ```bash
   scai --version
   ```

   - If `scai` is not found, make sure `~/.local/bin` is on your `PATH`:

   ```bash
   echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zprofile && source ~/.zprofile
   ```

## Step 12: Lab files and SMELT

1. Put the kit and SMELT side by side, as shown in Exercise 0, Task 1. Use the SMELT build that matches your Mac: `darwin-arm64` for Apple Silicon, `darwin-amd64` for Intel.
2. If macOS blocks the `smelt` program the first time, clear the quarantine flag (K-01):

   ```bash
   bash 00_prereqs.sh --fix
   ```

## Step 13: Final check

1. Run the full check.

   ```bash
   bash 00_prereqs.sh
   ```

2. It should end with `0 failed`. If something fails, the script prints the fix. Apply it and run the check again.

## Quick reference: all installs

```bash
xcode-select --install
brew install python snowflake-cli openssl@3
brew install --cask docker
brew tap microsoft/mssql-release
HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18
softwareupdate --install-rosetta --agree-to-license
```

## Uninstall and reset

- Remove the lab SQL Server and its data:

  ```bash
  bash 01_source.sh --stage teardown --yes
  ```

- Delete the local AIM project folder:

  ```bash
  bash 03_aim_project.sh --stage clean --yes
  ```

- Drop the Snowflake target database (this deletes your migrated data), using the command in Exercise 9, Task 3.
