#!/usr/bin/env bash
# =============================================================================
# AIM HOL · Step 1 · Source database (SMELT → SQL Server 2022 + TastyBytes)
# WHY: AIM needs a live SQL Server to extract code and data from. SMELT gives every
#      participant an isolated, resettable container instead of a shared RDS.
# =============================================================================
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/hol.env"

usage() { cat <<EOF
Usage: bash 01_source.sh [--stage LIST] [--name "First Last"] [--dry-run] [-h]
  --stage LIST  comma list of stages (default: all = preflight,setup,aimprep,verify)
      preflight   Rosetta, Docker daemon, port $SRC_PORT, clear macOS quarantine
      setup       smelt setup --accept-eula (pull image, start container, load DB, enable CLR)
      aimprep     as sa: ALLOW_SNAPSHOT_ISOLATION ON (AIM's tests need it; demo_user can't set it)
      verify      smelt status, expect 11 tables / 1 view / 2 routines
      rebuild     drop and reload the database in the running container   (not part of all)
      teardown    remove the container and data volume                    (not part of all; asks to confirm)
  --name        full name used for the DB suffix (default: FULL_NAME from local.env -> TastyBytesDB_<SUFFIX>)
  --yes         skip the teardown confirmation (unattended runs)
  --dry-run     print the commands without running them
Examples:
  bash 01_source.sh                    # full provision (~5-10 min first run)
  bash 01_source.sh --stage verify     # health check only
  bash 01_source.sh --stage rebuild    # reset the data after experiments
EOF
}
STAGES=all; YES=0
while [[ $# -gt 0 ]]; do case "$1" in
  --stage) STAGES="$2"; shift 2;; --name) FULL_NAME="$2"; shift 2;; --dry-run) DRY=1; shift;; --yes|-y) YES=1; shift;;
  -h|--help) usage; exit 0;; *) echo "Unknown option $1"; usage; exit 2;; esac; done
need FULL_NAME
[[ -n "$SMELT_RUNTIME" ]] || { echo "No usable runtime: start Docker Desktop or install Podman 6+ (bash 00_prereqs.sh --section runtime)"; exit 1; }
echo "Runtime: $SMELT_RUNTIME · database: $SRC_DB"
cd "$SMELT_DIR"

if in_list "$STAGES" preflight; then hdr "preflight" "Laptop checks before pulling ~1 GB"
  if [[ "$(uname -m)" == arm64 ]]; then
    [[ -e /Library/Apple/usr/libexec/oah/RosettaLinux ]] || { echo "Rosetta missing: softwareupdate --install-rosetta --agree-to-license"; exit 1; }; fi
  echo "  $SMELT_RUNTIME OK"
  if lsof -nP -iTCP:$SRC_PORT -sTCP:LISTEN >/dev/null 2>&1 && ! rt ps --format '{{.Names}}' | grep -q "^$CONTAINER$"; then
    echo "Port $SRC_PORT is used by another process"; exit 1; fi
  run xattr -dr com.apple.quarantine "$SMELT_DIR"
fi

if in_list "$STAGES" setup; then hdr "setup" "Accepts the SQL Server 2022 Developer EULA (dev/test only) and names the DB from '$FULL_NAME'"
  if [[ $DRY -eq 1 ]]; then echo "  \$ echo '$FULL_NAME' | ./smelt setup --accept-eula"
  else echo "$FULL_NAME" | ./smelt setup --accept-eula 2>&1 | tee "$LOG_DIR/smelt_setup.log"; fi
fi

if in_list "$STAGES" aimprep || [[ ",$STAGES," == *",rebuild,"* ]]; then hdr "aimprep" "Database settings AIM needs (run as sa)"
  sql="ALTER DATABASE [$SRC_DB] SET ALLOW_SNAPSHOT_ISOLATION ON; SELECT snapshot_isolation_state_desc FROM sys.databases WHERE name='$SRC_DB';"
  if [[ $DRY -eq 1 ]]; then echo "  \$ sqlcmd (in $CONTAINER) -U sa: $sql"
  else
    sapw=$(grep -E '^MSSQL_SA_PASSWORD=' "$SMELT_DIR/.env" | cut -d= -f2-)
    rt exec "$CONTAINER" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$sapw" -C -b -h -1 -W -Q "SET NOCOUNT ON; $sql" | grep -q '^ON$' \
      && echo "  ${G}✓${N} snapshot isolation ON for $SRC_DB" || { echo "  ${R}✗ could not enable snapshot isolation${N}"; exit 1; }
  fi
fi

[[ ",$STAGES," == *",rebuild,"* ]] && { hdr "rebuild" "Drop and reload TastyBytes"; run ./smelt rebuild; }

if in_list "$STAGES" verify; then hdr "verify" "Expect 11 tables, 1 view, 2 routines"
  if [[ $DRY -eq 0 ]]; then
    ./smelt status 2>&1 | tee "$LOG_DIR/smelt_status.log" | sed -n '/Container:/,$p'
    grep -q "tables: 11" "$LOG_DIR/smelt_status.log" && grep -q "views: 1" "$LOG_DIR/smelt_status.log" && grep -q "routines: 2" "$LOG_DIR/smelt_status.log" \
      && echo "  ${G}✓ source ready: $SRC_HOST,$SRC_PORT / $SRC_DB / $SRC_USER${N}" || { echo "  ${R}✗ unexpected object counts${N}"; exit 1; }
  else echo "  \$ ./smelt status"; fi
fi

if [[ ",$STAGES," == *",teardown,"* ]]; then hdr "teardown" "Removes container $CONTAINER and ALL its data"
  # smelt teardown prompts (y/N) and silently cancels when stdin is not a terminal, so confirm here and pass the answer on
  if [[ $YES -eq 0 ]]; then
    [[ -t 0 ]] || { echo "  ${R}Not interactive: re-run with --yes to confirm teardown${N}"; exit 1; }
    read -r -p "  Delete container and data? (y/N) " a; [[ "$a" =~ ^[Yy]$ ]] || { echo "  Cancelled."; exit 0; }
  fi
  if [[ $DRY -eq 1 ]]; then echo "  \$ echo y | ./smelt teardown"; exit 0; fi
  echo y | ./smelt teardown >"$LOG_DIR/smelt_teardown.log" 2>&1 || true
  if rt ps -a --format '{{.Names}}' | grep -q "^$CONTAINER$" || rt volume ls --format '{{.Name}}' | grep -q "^$CONTAINER-data$"; then
    echo "  ${R}✗ teardown incomplete, see $LOG_DIR/smelt_teardown.log${N}"; exit 1; fi
  echo "  ${G}✓ container and volume removed${N}. Recreate with: bash 01_source.sh"
fi
exit 0
