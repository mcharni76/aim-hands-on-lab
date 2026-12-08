#!/usr/bin/env bash
# =============================================================================
# AIM HOL · Step 0 · Prerequisites walkthrough
# WHY: a lab fails most often on the laptop (Rosetta, Docker, Podman 5, quarantine).
#      This prints what is needed FIRST, then checks each item and tells you how to fix it.
# =============================================================================
set -uo pipefail
source "$(cd "$(dirname "$0")" && pwd)/hol.env"

usage() { cat <<EOF
Usage: bash 00_prereqs.sh [--section LIST] [--fix] [--list] [-h]
  --section LIST  comma list of: laptop,runtime,tools,source,snowflake   (default: all)
  --fix           apply safe fixes only: link scai onto PATH, clear macOS quarantine on SMELT
  --list          only print the requirements, check nothing
Examples:
  bash 00_prereqs.sh                       # full walkthrough
  bash 00_prereqs.sh --section tools --fix # install scai if missing
  bash 00_prereqs.sh --section snowflake   # only check the target account
EOF
}
SECTIONS=all; FIX=0; LIST=0
while [[ $# -gt 0 ]]; do case "$1" in
  --section) SECTIONS="$2"; shift 2;; --fix) FIX=1; shift;; --list) LIST=1; shift;;
  -h|--help) usage; exit 0;; *) echo "Unknown option $1"; usage; exit 2;; esac; done

PASS=0; FAIL=0; WARN=0
ok()   { echo "  ${G}✓${N} $1"; PASS=$((PASS+1)); }
bad()  { echo "  ${R}✗${N} $1"; [[ -n "${2:-}" ]] && echo "      fix: $2"; FAIL=$((FAIL+1)); }
warn() { echo "  ${Y}!${N} $1"; [[ -n "${2:-}" ]] && echo "      note: $2"; WARN=$((WARN+1)); }

cat <<EOF
${B}AIM Hands-On Lab · what you need before starting${N}
  laptop     Apple Silicon or Intel Mac, macOS 13+, Rosetta (Apple Silicon only), ~5 GB free disk
  runtime    Docker Desktop OR Podman 6+ (with rosetta = true), 4 GB+ memory, port $SRC_PORT free
  tools      Git, Python 3.10+, Snowflake CLI, Snowflake AIM app, scai CLI (bundled with AIM),
             Microsoft ODBC Driver 18 for SQL Server (AIM data migration)
  source     SMELT (downloaded separately, unzipped here), SSIS .dtsx, container with TastyBytesDB_<SUFFIX> loaded
  snowflake  Non-production account (a free trial works) reachable from your network; your connection
             in connections.toml with a warehouse; a role that can create databases, schemas and
             warehouses (ACCOUNTADMIN in a trial); Cortex cross-region enabled; access to claude-opus-5
  config     local.env with FULL_NAME and SF_CONN  (cp local.env.example local.env)
EOF
[[ $LIST -eq 1 ]] && exit 0

hdr "[config]"
[[ -f "$HOL_DIR/local.env" ]] && ok "local.env found" || warn "local.env missing" "cp local.env.example local.env, then edit it"
[[ -n "$FULL_NAME" ]] && ok "Participant: $FULL_NAME -> database $SRC_DB" || bad "FULL_NAME not set" "set FULL_NAME in local.env"
[[ -n "$SF_CONN" ]] && ok "Snowflake connection: $SF_CONN" || bad "SF_CONN not set" "set SF_CONN in local.env (snow connection list)"

if in_list "$SECTIONS" laptop; then hdr "[laptop]"
  arch=$(uname -m); ok "CPU: $arch"
  v=$(sw_vers -productVersion); [[ ${v%%.*} -ge 13 ]] && ok "macOS $v" || bad "macOS $v (< 13)" "Upgrade macOS"
  if [[ "$arch" == "arm64" ]]; then
    [[ -e /Library/Apple/usr/libexec/oah/RosettaLinux ]] && ok "Rosetta installed" || bad "Rosetta missing" "softwareupdate --install-rosetta --agree-to-license"
  fi
  free=$(df -g ~ | awk 'NR==2{print $4}'); [[ $free -ge 5 ]] && ok "Disk free: ${free} GB" || bad "Disk free: ${free} GB (< 5)"
fi

if in_list "$SECTIONS" runtime; then hdr "[runtime] Docker Desktop or Podman 6+, one is enough"
  dv=$(docker version --format '{{.Server.Version}}' 2>/dev/null) && echo "  · Docker daemon running ($dv)" || echo "  · Docker: not installed or not running"
  pv=$(podman --version 2>/dev/null | awk '{print $3}')
  if [[ -z "$pv" ]]; then echo "  · Podman: not installed"
  elif podman_ok; then echo "  · Podman $pv with Rosetta: usable"
  elif [[ ${pv%%.*} -lt 6 ]]; then echo "  · Podman $pv: too old for SQL Server (needs 6+)"
  else echo "  · Podman $pv: needs '[machine] rosetta = true' in ~/.config/containers/containers.conf"; fi
  if [[ -n "$SMELT_RUNTIME" ]]; then
    ok "Runtime selected: $SMELT_RUNTIME"
    if [[ "$SMELT_RUNTIME" == docker ]]; then mem=$(( $(docker info --format '{{.MemTotal}}') / 1073741824 ))
      [[ $mem -ge 4 ]] && ok "Docker memory: ${mem} GB" || bad "Docker memory: ${mem} GB (< 4)" "Docker Desktop > Settings > Resources"; fi
  else bad "No usable container runtime" "Start Docker Desktop (open -a Docker), or install Podman 6+ (brew install podman; smelt setup enables Rosetta)"; fi
  if lsof -nP -iTCP:$SRC_PORT -sTCP:LISTEN >/dev/null 2>&1; then
    rt ps --format '{{.Names}}' 2>/dev/null | grep -q "^$CONTAINER$" && ok "Port $SRC_PORT held by $CONTAINER" || bad "Port $SRC_PORT used by another process"
  else ok "Port $SRC_PORT free"; fi
fi

if in_list "$SECTIONS" tools; then hdr "[tools]"
  command -v git >/dev/null && ok "$(git --version | cut -d' ' -f1-3)" || bad "git missing" "xcode-select --install"
  python3 -c 'import sys;sys.exit(sys.version_info<(3,10))' 2>/dev/null && ok "Python $(python3 -V | cut -d' ' -f2)" || bad "Python 3.10+ missing" "brew install python"
  command -v snow >/dev/null && ok "Snowflake CLI $(snow --version 2>/dev/null | awk '{print $NF}')" || bad "Snowflake CLI missing" "brew install snowflake-cli"
  # AIM's data migration (Direct read) pulls rows through Microsoft's ODBC driver on this machine
  if odbcinst -q -d 2>/dev/null | grep -qE 'ODBC Driver 1[78] for SQL Server'; then ok "$(odbcinst -q -d | grep -oE 'ODBC Driver 1[78] for SQL Server' | head -1) (AIM data migration)"
  else bad "Microsoft ODBC Driver 17/18 for SQL Server missing (needed by AIM data migration: Direct read)" "brew tap microsoft/mssql-release && HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18"; fi
  [[ -d "$AIM_APP" ]] && ok "Snowflake AIM app $(defaults read "$AIM_APP/Contents/Info" CFBundleShortVersionString 2>/dev/null)" \
    || bad "Snowflake AIM app not installed" "Download 'Snowflake AIM for database migration' and install"
  if command -v scai >/dev/null; then
    ok "scai CLI $(scai --version 2>/dev/null | awk -F'│' '/Application/{gsub(/ /,"",$3);print $3}') -> $(command -v scai)"
  elif [[ -x "$SCAI_BUNDLED" && $FIX -eq 1 ]]; then
    mkdir -p ~/.local/bin && ln -sf "$SCAI_BUNDLED" ~/.local/bin/scai && ok "scai linked to ~/.local/bin/scai (make sure ~/.local/bin is on PATH)"
  elif [[ -x "$SCAI_BUNDLED" ]]; then bad "scai not on PATH (it ships inside the AIM app)" "bash 00_prereqs.sh --section tools --fix"
  else bad "scai missing" "Install and launch AIM once; it ships scai"; fi
fi

if in_list "$SECTIONS" source; then hdr "[source]"
  if [[ -x "$SMELT_DIR/smelt" ]]; then
    ok "SMELT binary at $SMELT_DIR/smelt"
    if xattr "$SMELT_DIR/smelt" 2>/dev/null | grep -q quarantine; then
      if [[ $FIX -eq 1 ]]; then xattr -dr com.apple.quarantine "$SMELT_DIR" && ok "Quarantine flag cleared"
      else bad "macOS quarantine flag set" "bash 00_prereqs.sh --section source --fix"; fi
    else ok "No quarantine flag"; fi
    [[ -f "$SSIS_FILE" ]] && ok "SSIS package $(basename "$SSIS_FILE") present" || bad "SSIS package missing"
    if rt ps --format '{{.Names}}' 2>/dev/null | grep -q "^$CONTAINER$"; then
      si=$(rt exec "$CONTAINER" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$(grep -E '^MSSQL_SA_PASSWORD=' "$SMELT_DIR/.env" | cut -d= -f2-)" -C -h -1 -W -Q "SET NOCOUNT ON; SELECT snapshot_isolation_state_desc FROM sys.databases WHERE name='$SRC_DB'" 2>/dev/null | head -1)
      [[ "$si" == "ON" ]] && ok "Snapshot isolation ON (needed by AIM tests)" || bad "Snapshot isolation is ${si:-unknown} for $SRC_DB" "bash 01_source.sh --stage aimprep"
      st=$(cd "$SMELT_DIR" && ./smelt status 2>&1)
      grep -q 'tables: 11' <<<"$st" && grep -q 'routines: 2' <<<"$st" && ok "Container up, $SRC_DB loaded (11 tables / 1 view / 2 routines)" \
        || bad "Container up but database incomplete" "bash 01_source.sh --stage rebuild"
    else warn "SMELT container not running yet" "bash 01_source.sh"; fi
  else bad "SMELT not found (looked in ./smelt, ./smelt-tastybytes-*, ../smelt, ../smelt-tastybytes-*)" \
      "Download the SMELT build for your OS (macOS Apple Silicon: smelt-tastybytes-sql2022-darwin-arm64.zip), unzip it into this lab folder, or set SMELT_DIR in local.env"; fi
fi

if in_list "$SECTIONS" snowflake; then hdr "[snowflake] ${SF_CONN:-<SF_CONN not set>}"
  if [[ -z "$SF_CONN" ]]; then bad "SF_CONN not set" "set SF_CONN in local.env"
  elif out=$(snow sql -c "$SF_CONN" --format json -q "select current_account() a, current_role() r, current_warehouse() w, is_role_in_session('ACCOUNTADMIN') aa, is_role_in_session('SYSADMIN') sa" 2>&1) && [[ "$out" == \[* ]]; then
    read -r acct role wh adm <<<"$(python3 -c 'import json,sys;d=json.load(sys.stdin)[0];print(d["A"],d["R"],d["W"] or "-",int(bool(d["AA"] or d["SA"])))' <<<"$out")"
    ok "Connected: $acct / $role"
    [[ "$wh" != "-" ]] && ok "Warehouse: $wh" || bad "No warehouse on this connection" "add warehouse = \"<name>\" to the connection, or GRANT USAGE, OPERATE ON WAREHOUSE <wh> TO ROLE $role"
    # Role must be able to create databases (AIM also creates schemas inside them) and warehouses
    if [[ "$adm" == 1 ]]; then ok "Role can create databases, schemas and warehouses ($role)"
    else
      g=$(snow sql -c "$SF_CONN" --format json -q "show grants to role identifier('$role')" 2>/dev/null | python3 -c 'import json,sys;print(" ".join(sorted({r["privilege"] for r in json.load(sys.stdin) if r["granted_on"]=="ACCOUNT"})))' 2>/dev/null)
      if [[ "$g" == *"CREATE DATABASE"* && "$g" == *"CREATE WAREHOUSE"* ]]; then ok "Role $role has CREATE DATABASE + CREATE WAREHOUSE"
      else warn "Role $role: CREATE DATABASE / CREATE WAREHOUSE not granted directly" "fine if inherited; otherwise use ACCOUNTADMIN (trial) or GRANT CREATE DATABASE, CREATE WAREHOUSE ON ACCOUNT TO ROLE $role"; fi
    fi
    x=$(snow sql -c "$SF_CONN" --format json -q "show parameters like 'CORTEX_ENABLED_CROSS_REGION' in account" 2>/dev/null | python3 -c 'import json,sys;print(json.load(sys.stdin)[0]["value"])' 2>/dev/null)
    [[ -n "$x" && "$x" != "DISABLED" ]] && ok "Cortex cross-region: $x" || bad "Cortex cross-region disabled" "ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION='ANY_REGION'"
    snow sql -c "$SF_CONN" --format json -q "select snowflake.cortex.complete('claude-opus-5','Reply OK') r" 2>/dev/null | grep -q OK \
      && ok "claude-opus-5 reachable" || bad "claude-opus-5 not reachable" "Grant CORTEX_USER / check cross-region"
  elif grep -q 'is not allowed to access Snowflake' <<<"$out"; then
    bad "Snowflake network policy blocks this machine's IP ($(grep -oE '[0-9]+(\.[0-9]+){3}' <<<"$out" | head -1))" "switch VPN/network back, or ask the account admin to allow this IP in the network policy"
  else bad "Cannot connect with '$SF_CONN'" "snow connection test -c $SF_CONN"; fi
fi

echo; echo "${B}Result:${N} ${G}$PASS passed${N}, ${Y}$WARN warnings${N}, ${R}$FAIL failed${N}"
[[ $FAIL -eq 0 ]] && echo "Next -> bash 01_source.sh   (then bash 03_aim_project.sh)" || echo "Fix the ✗ items (many with --fix) and re-run."
exit $FAIL
