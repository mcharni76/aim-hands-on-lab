# Source this file from the lab folder:  source ./session.sh   (or  source /path/to/lab/self-paced/scripts/session.sh)
# It reads your personal values from local.env (through hol.env) and exports shell variables used by the lab.
_lab="${HOL_DIR:-}"
if [ -z "$_lab" ]; then
  _here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
  for _c in "$PWD" "$_here/../.." "$_here/.."; do
    [ -f "$_c/hol.env" ] && { _lab="$(cd "$_c" && pwd)"; break; }
  done
fi
if [ -z "$_lab" ]; then echo "Could not find hol.env. cd into the lab folder or set HOL_DIR first."; return 1 2>/dev/null; fi
eval "$(bash -c 'cd "$1" && source ./hol.env >/dev/null 2>&1; printf "export SUFFIX=%q SF_CONN=%q SRC_DB=%q PROJECT_NAME=%q\n" "$SUFFIX" "$SF_CONN" "$SRC_DB" "$PROJECT_NAME"' _ "$_lab")"
export HOL_DIR="$_lab"
export TGT_DB="TASTYBYTESDB_${SUFFIX}"
export PROJECT_DIR="$HOL_DIR/tastybytes-sqlserver-to-snowflake"
echo "HOL_DIR=$HOL_DIR  SUFFIX=$SUFFIX  SF_CONN=$SF_CONN  TGT_DB=$TGT_DB"
