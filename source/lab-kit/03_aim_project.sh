#!/usr/bin/env bash
# =============================================================================
# AIM HOL · Step 3 · AIM / SnowConvert AI project bootstrap (scai CLI)
# WHY: the same result as clicking through AIM's "new project" and "add source" screens,
#      but repeatable in seconds, identical for every participant, and with no token-hungry
#      agent round-trips. The AIM app then opens this folder and continues from here.
# =============================================================================
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/hol.env"

usage() { cat <<EOF
Usage: bash 03_aim_project.sh [--stage LIST] [--dry-run] [-h]
  --stage LIST  comma list of stages (default: all = project,source,defaults,profile,test,info)
      project    scai init: project '$PROJECT_NAME' (SqlServer) in $PROJECT_DIR, Snowflake conn '$SF_CONN'
      source     scai connection add-sql-server '$SRC_CONN' -> $SRC_HOST:$SRC_PORT/$SRC_DB as $SRC_USER
                 (password read from env SCAI_SRC_PASSWORD, never passed on the command line)
      defaults   pin project defaults: $SF_CONN / $SF_WH / $SF_ROLE + source $SRC_CONN
      profile    scai profile '$PROFILE_NAME' = source + Snowflake connection (+ database bindings once
                 'convert' has written $BINDINGS_FILE). Set as the default profile, so AIM shows it.
                 Re-run after convert to attach the bindings: --stage profile
      test       scai connection test (source login through the AIM driver)
      info       scai project info + project doctor
      extract    scai code extract: pull DDL of tables/views/functions/procs into source/  (not part of all)
      ssis       copy the SSIS package into the project repo at etl/ssis/ and commit it    (not part of all)
      convert    scai code convert, with the SSIS folder passed via -e (scai needs it on EVERY
                 convert run; there's no saved setting). Re-run 'profile' afterwards for bindings (not part of all)
      clean      delete the local project folder $PROJECT_DIR                         (not part of all; asks to confirm)
  --dry-run     print the scai commands without running them
  --yes         skip the clean confirmation (unattended runs)
Examples:
  bash 03_aim_project.sh                          # create + wire the project (no extraction)
  bash 03_aim_project.sh --stage test             # re-test the source connection
  bash 03_aim_project.sh --stage extract          # start of the migration: pull source code
  bash 03_aim_project.sh --stage ssis,convert,profile   # add SSIS, convert DB code + SSIS, attach bindings
  PROJECT_NAME=Foo PROJECT_DIR=~/foo bash 03_aim_project.sh   # different project
EOF
}
STAGES=all; YES=0
while [[ $# -gt 0 ]]; do case "$1" in
  --stage) STAGES="$2"; shift 2;; --dry-run) DRY=1; shift;; --yes|-y) YES=1; shift;;
  -h|--help) usage; exit 0;; *) echo "Unknown option $1"; usage; exit 2;; esac; done
need FULL_NAME SF_CONN
command -v scai >/dev/null || { echo "scai not on PATH -> bash 00_prereqs.sh --section tools --fix"; exit 1; }

if [[ ",$STAGES," == *",clean,"* ]]; then hdr "clean" "Remove local project folder"
  [[ -d "$PROJECT_DIR/.scai" ]] || { echo "  nothing to clean at $PROJECT_DIR"; exit 0; }
  if [[ $YES -eq 0 ]]; then
    [[ -t 0 ]] || { echo "  ${R}Not interactive: re-run with --yes to confirm clean${N}"; exit 1; }
    read -r -p "  Delete $PROJECT_DIR ? (y/N) " a; [[ "$a" =~ ^[Yy]$ ]] || { echo "  Cancelled."; exit 0; }
  fi
  run rm -rf "$PROJECT_DIR"; exit 0
fi

if in_list "$STAGES" project; then hdr "project" "Create the migration project"
  if [[ -d "$PROJECT_DIR/.scai" ]]; then echo "  already exists: $PROJECT_DIR"
  else run scai init "$PROJECT_DIR" -n "$PROJECT_NAME" -l SqlServer -c "$SF_CONN"; fi
fi
[[ -d "$PROJECT_DIR" || $DRY -eq 1 ]] && cd "$PROJECT_DIR" 2>/dev/null || true

if in_list "$STAGES" source; then hdr "source" "Register the SMELT SQL Server as source '$SRC_CONN'"
  run scai connection add-sql-server -s "$SRC_CONN" --auth standard \
    --server-url "$SRC_HOST" --port "$SRC_PORT" --database "$SRC_DB" --user "$SRC_USER" \
    --password-env SCAI_SRC_PASSWORD --trust-server-certificate true --encrypt true -c "$SF_CONN" --replace
  run scai connection set-default -l SqlServer -s "$SRC_CONN"
fi

if in_list "$STAGES" defaults; then hdr "defaults" "Pin Snowflake + source defaults on the project"
  run scai project defaults set -c "$SF_CONN" -s "$SRC_CONN" --warehouse "$SF_WH" --role "$SF_ROLE"
fi

if in_list "$STAGES" test; then hdr "test" "Log in to the source through the AIM driver"
  run scai connection test -l SqlServer -s "$SRC_CONN" -c "$SF_CONN"
fi

if [[ ",$STAGES," == *",extract,"* ]]; then hdr "extract" "Pull source code into the project (first migration step)"
  run scai code extract -s "$SRC_CONN" -c "$SF_CONN"
fi

if [[ ",$STAGES," == *",ssis,"* ]]; then hdr "ssis" "Add the SSIS package to the project repo ($ETL_DIR/)"
  [[ -f "$SSIS_FILE" ]] || { echo "  ${R}SSIS package not found: $SSIS_FILE${N} (check SMELT_DIR in local.env)"; exit 1; }
  run mkdir -p "$ETL_DIR"
  run cp "$SSIS_FILE" "$ETL_DIR/"
  # the package's destination table isn't in the SMELT DDL; ship a reconstructed CREATE TABLE next to it
  run mkdir -p "$ETL_DIR/ddl"; run cp "$HOL_DIR/etl/DailySalesAgg.sql" "$ETL_DIR/ddl/"
  if [[ $DRY -eq 0 ]]; then
    grep -q "TastyBytesDB_$SUFFIX" "$ETL_DIR/$(basename "$SSIS_FILE")" && echo "  ${G}✓${N} package targets TastyBytesDB_$SUFFIX" \
      || echo "  ${Y}!${N} package does not mention TastyBytesDB_$SUFFIX: was smelt setup run with the same name?"
    if git rev-parse --git-dir >/dev/null 2>&1; then git add "$ETL_DIR" && git commit -qm "Add SSIS package for ETL replatform" && echo "  ${G}✓${N} committed to the project repo" || echo "  (already committed)"; fi
  fi
fi

if [[ ",$STAGES," == *",convert,"* ]]; then hdr "convert" "SnowConvert: database code + SSIS ($ETL_DIR) -> Snowflake SQL + dbt"
  eargs=(); [[ -d "$ETL_DIR" ]] && eargs=(-e "$ETL_DIR") || echo "  ${Y}!${N} no $ETL_DIR folder: converting database code only (run --stage ssis first)"
  run scai code convert ${eargs[@]+"${eargs[@]}"} -c "$SF_CONN"
  echo "  Next: bash 03_aim_project.sh --stage profile   (attach .scai/bindings/database-bindings.yaml before deploy)"
fi

# profile runs AFTER convert so it can attach the bindings file convert writes
if in_list "$STAGES" profile; then hdr "profile" "Personal profile '$PROFILE_NAME' (shown as Profile Name in AIM)"
  bind=(); bdesc="no database bindings yet (written by convert)"
  if [[ -f "$BINDINGS_FILE" ]]; then bind=(--database-bindings "$BINDINGS_FILE"); bdesc="bindings $BINDINGS_FILE"; fi
  echo "  $bdesc"
  # create is not idempotent: drop an existing profile of the same name first
  if [[ $DRY -eq 0 ]] && scai profile list 2>/dev/null | grep -q "│ $PROFILE_NAME "; then run scai profile remove "$PROFILE_NAME"; fi
  run scai profile create "$PROFILE_NAME" --snowflake-connection "$SF_CONN" --source-connection "$SRC_CONN" \
    ${bind[@]+"${bind[@]}"} --description "AIM HOL TastyBytes ($SUFFIX)"
  run scai profile set-default "$PROFILE_NAME"
fi

if in_list "$STAGES" info; then hdr "info" "Project summary and health"
  run scai project info
  run scai profile list
  run scai project doctor
fi
echo; echo "${G}Done.${N} Open $PROJECT_DIR in the AIM app to continue."
