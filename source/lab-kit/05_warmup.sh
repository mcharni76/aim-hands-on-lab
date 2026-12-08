#!/usr/bin/env bash
# =============================================================================
# AIM HOL · Step 5 · Warm-up (run the day before the workshop, after 03_aim_project.sh)
# WHY: the first time AIM's data-migration orchestrator starts on a Snowflake account, it installs
#      its tracking framework in SNOWCONVERT_AI (92 schema updates). AIM starts it with a 120 s
#      readiness limit, which isn't enough: the start fails, leaves a stale lock, and costs ~40 min
#      plus extra AI turns mid-workshop (KNOWN_ISSUES K-11). This script does that one-time work up
#      front with a generous limit, and fixes the laptop issues AIM otherwise stops to ask about.
# One-time per Snowflake ACCOUNT (orchestrator) and per LAPTOP (ODBC/OpenSSL). Safe to re-run.
# =============================================================================
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/hol.env"

usage() { cat <<EOF
Usage: bash 05_warmup.sh [--stage LIST] [--fix] [--ready-timeout SECONDS] [--dry-run] [-h]
  --stage LIST  comma list (default: all = odbc,source,doctor,orchestrator)
      odbc          Microsoft ODBC Driver 18 present, and Homebrew's 'openssl' pointing at OpenSSL 3
                    (the driver doesn't load with OpenSSL 4; AIM stops to ask about this mid-lab)
      source        snapshot isolation ON for $SRC_DB (AIM's procedure tests need it)
      doctor        scai data doctor: source + Snowflake connectivity, grants, worker config (~40 s)
      orchestrator  start AIM's local orchestrator once with a long readiness limit, so the
                    one-time framework setup in SNOWCONVERT_AI completes; then stop it
  --fix                apply the OpenSSL relink if needed (asks first; it changes a Homebrew symlink)
  --ready-timeout N    orchestrator readiness limit in seconds (default 1200; AIM uses 120)
  --dry-run            print the commands without running them
EOF
}
STAGES=all; FIX=0; READY=1200
while [[ $# -gt 0 ]]; do case "$1" in
  --stage) STAGES="$2"; shift 2;; --fix) FIX=1; shift;; --ready-timeout) READY="$2"; shift 2;;
  --dry-run) DRY=1; shift;; -h|--help) usage; exit 0;; *) echo "Unknown option $1"; usage; exit 2;; esac; done
need FULL_NAME SF_CONN
command -v scai >/dev/null || { echo "scai not on PATH -> bash 00_prereqs.sh --section tools --fix"; exit 1; }
[[ -d "$PROJECT_DIR/.scai" ]] || { echo "No AIM project yet -> run bash 03_aim_project.sh first"; exit 1; }
cd "$PROJECT_DIR"
SECONDS=0

if in_list "$STAGES" odbc; then hdr "odbc" "ODBC driver + OpenSSL link (per laptop)"
  odbcinst -q -d 2>/dev/null | grep -qE 'ODBC Driver 1[78] for SQL Server' \
    && echo "  ${G}✓${N} $(odbcinst -q -d | grep -oE 'ODBC Driver 1[78] for SQL Server' | head -1)" \
    || { echo "  ${R}✗ ODBC driver missing${N}: brew tap microsoft/mssql-release && HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18"; exit 1; }
  BREW=$(brew --prefix 2>/dev/null || echo /opt/homebrew)
  link=$(readlink "$BREW/opt/openssl" 2>/dev/null || true)
  if [[ "$link" == *openssl@3* ]]; then echo "  ${G}✓${N} $BREW/opt/openssl -> $link"
  elif [[ -d "$BREW/opt/openssl@3" ]]; then
    echo "  ${Y}!${N} $BREW/opt/openssl -> ${link:-?} (the SQL Server ODBC driver needs OpenSSL 3)"
    if [[ $FIX -eq 1 ]]; then
      if [[ $DRY -eq 0 ]]; then read -r -p "  Repoint $BREW/opt/openssl to openssl@3? (y/N) " a; [[ "$a" =~ ^[Yy]$ ]] || { echo "  skipped"; exit 1; }; fi
      run ln -sfn openssl@3 "$BREW/opt/openssl"
    else echo "      fix: bash 05_warmup.sh --stage odbc --fix   (or: ln -sfn openssl@3 $BREW/opt/openssl)"; fi
  else echo "  ${R}✗ OpenSSL 3 not installed${N}: brew install openssl@3"; exit 1; fi
fi

if in_list "$STAGES" source; then hdr "source" "Database settings AIM needs"
  run bash "$HOL_DIR/01_source.sh" --stage aimprep
fi

if in_list "$STAGES" doctor; then hdr "doctor" "scai data doctor (source + Snowflake + worker config)"
  run scai data doctor -c "$SF_CONN"
fi

if in_list "$STAGES" orchestrator; then hdr "orchestrator" "One-time framework setup in SNOWCONVERT_AI (per Snowflake account)"
  echo "  Starting the local orchestrator with --ready-timeout ${READY}s (AIM uses 120 s). The first time on an"
  echo "  account this applies ~92 framework updates and can take 10-20 min; afterwards it's ready in seconds."
  t0=$SECONDS
  run scai data orchestrator start --local --detach --ready-timeout "$READY" -c "$SF_CONN"
  echo "  ${G}✓${N} orchestrator ready after $((SECONDS-t0)) s. Stopping it again (AIM restarts it when needed)."
  run scai data orchestrator stop --local
fi
echo; echo "${G}Warm-up done in $((SECONDS/60))m $((SECONDS%60))s.${N} The workshop's data-migration steps will start without the first-run delay."
