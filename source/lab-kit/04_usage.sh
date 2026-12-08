#!/usr/bin/env bash
# =============================================================================
# AIM HOL · Step 4 · Lab stopwatch + Snowflake consumption report
# WHY: answer "how long did the migration take, and how many credits (Cortex AI + compute)
#      did it cost?" per participant, from Snowflake's own ACCOUNT_USAGE views.
# NOTE: ACCOUNT_USAGE lags by up to ~2-3 hours. Run 'report' again later for final numbers.
# =============================================================================
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/hol.env"
CLOCK="$LOG_DIR/lab_clock.tsv"          # personal: <epoch>\t<iso>\t<event>

usage() { cat <<EOF
Usage: bash 04_usage.sh <command> [args]
  start            start the lab stopwatch (do this right before opening AIM)
  mark <phase>     timestamp a phase, e.g. extract, convert, deploy, data-migration, validation, ssis-dbt
  pause | resume   exclude a break (overnight, lunch) from the durations.
                   Both take --at "YYYY-MM-DD HH:MM" to record a break you forgot
  status           elapsed time overall and per phase
  report           Snowflake credits for your user since 'start': Cortex AI by service/model, warehouse compute,
                   plus account-wide SPCS. Also saves logs/usage_report_<time>.md
  stop             stop the stopwatch and write the final report
  reset            forget the stopwatch (asks to confirm)
Examples:
  bash 04_usage.sh start
  bash 04_usage.sh mark convert
  bash 04_usage.sh report
EOF
}
cmd="${1:-}"; shift || true
need SF_CONN
now() { date +%s; }; iso() { date -u -r "$1" +%Y-%m-%dT%H:%M:%SZ; }
fmt() { local s=$1; printf "%dh %02dm %02ds" $((s/3600)) $((s%3600/60)) $((s%60)); }
started() { [[ -s "$CLOCK" ]] && grep -q $'\tstart$' "$CLOCK"; }
add() { local t="${2:-$(now)}"; printf "%s\t%s\t%s\n" "$t" "$(iso "$t")" "$1" >> "$CLOCK"; sort -n -o "$CLOCK" "$CLOCK"
  echo "  ${G}✓${N} $1 at $(date -r "$t" '+%Y-%m-%d %H:%M:%S')"; }
at_epoch() { date -j -f "%Y-%m-%d %H:%M:%S" "$1:00" +%s 2>/dev/null || { echo "Bad --at value '$1' (use \"YYYY-MM-DD HH:MM\")" >&2; exit 2; }; }
t_start() { awk -F'\t' '$3=="start"{print $1; exit}' "$CLOCK"; }
t_end()   { awk -F'\t' '$3=="stop"{e=$1} END{print e}' "$CLOCK"; }

status() {
  started || { echo "Stopwatch not started: bash 04_usage.sh start"; exit 1; }
  local s e; s=$(t_start); e=$(t_end); [[ -z "$e" ]] && e=$(now)
  awk -F'\t' -v e="$e" -v s="$s" 'BEGIN{n=0;k=0}
    { t[n]=$1; ev[n]=$3; n++ }
    END {
      paused=0; act=0; cur=""; for(i=0;i<n;i++){
        nx=(i+1<n)?t[i+1]:e; d=nx-t[i]
        if(ev[i]=="pause"){paused=1} else if(ev[i]=="resume"){paused=0} else if(ev[i]!="stop"){cur=ev[i]; if(!(cur in seen)){order[++k]=cur; seen[cur]=1}}
        if(ev[i]=="stop") continue
        if(paused){brk+=d} else if(cur!=""){ph[cur]+=d; act+=d}
      }
      printf "\033[1mActive lab time:\033[0m %dh %02dm %02ds   (wall clock %dh %02dm, breaks %dh %02dm)\n", act/3600,(act%3600)/60,act%60, (e-s)/3600,((e-s)%3600)/60, brk/3600,(brk%3600)/60
      for(j=1;j<=k;j++){p=order[j]; printf "  %-18s %3dh %02dm %02ds\n", p, ph[p]/3600,(ph[p]%3600)/60,ph[p]%60}
    }' "$CLOCK"
}

report() {
  started || { echo "Stopwatch not started: bash 04_usage.sh start"; exit 1; }
  local s e S E out; s=$(t_start); e=$(t_end); [[ -z "$e" ]] && e=$(now)
  S=$(iso "$s"); E=$(iso "$e"); out="$LOG_DIR/usage_report_$(date +%Y%m%d_%H%M).md"
  hdr "Snowflake consumption for your user, $S → $E (connection $SF_CONN)"
  local pre="set (t0, t1) = ('$S'::timestamp_tz, '$E'::timestamp_tz);"
  local uid="(select user_id from snowflake.account_usage.users where name = current_user() and deleted_on is null limit 1)"
  local -a T Q
  T+=("1. Cortex / AI credits by service (all AI used by your user, incl. AIM's Cortex calls)")
  Q+=("select service_type, round(sum(credits),4) as credits from snowflake.account_usage.user_ai_usage_history where user_name = current_user() and usage_hour >= date_trunc(hour, \$t0) and usage_hour < \$t1 group by 1 order by 2 desc")
  T+=("2. Cortex AI functions by model")
  Q+=("select coalesce(model_name,'-') as model, function_name, count(*) as calls, round(sum(credits),4) as credits from snowflake.account_usage.cortex_ai_functions_usage_history where user_id = $uid and start_time >= \$t0 and start_time < \$t1 group by 1,2 order by 4 desc")
  T+=("3. Warehouse compute attributed to your queries (deploy, data migration, validation)")
  Q+=("select warehouse_name, count(*) as queries, round(sum(credits_attributed_compute),4) as credits from snowflake.account_usage.query_attribution_history where user_name = current_user() and start_time >= \$t0 and start_time < \$t1 group by 1 order by 3 desc")
  T+=("4. SPCS compute pools, account-wide (only if data-migration workers ran on Snowflake)")
  Q+=("select name, round(sum(credits_used),4) as credits from snowflake.account_usage.metering_history where service_type ilike '%CONTAINER%' and start_time >= date_trunc(hour, \$t0) and start_time < \$t1 group by 1 order by 2 desc")
  T+=("5. TOTAL credits for your user")
  Q+=("select round((select coalesce(sum(credits),0) from snowflake.account_usage.user_ai_usage_history where user_name = current_user() and usage_hour >= date_trunc(hour, \$t0) and usage_hour < \$t1),4) as ai_credits, round((select coalesce(sum(credits_attributed_compute),0) from snowflake.account_usage.query_attribution_history where user_name = current_user() and start_time >= \$t0 and start_time < \$t1),4) as warehouse_credits")
  { echo "# AIM HOL usage report"; echo; echo "- Window: $S → $E ($(fmt $((e-s))))"; echo "- Connection: $SF_CONN"
    echo "- Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ) · ACCOUNT_USAGE lags up to ~1 h"; echo; echo '```'
    status | sed 's/\x1b\[[0-9;]*m//g'
    for i in "${!Q[@]}"; do echo; echo "${T[$i]}"
      snow sql -c "$SF_CONN" -q "$pre ${Q[$i]};" 2>&1 | sed -n '/^select/,$p' | sed '1d' | grep -v '^\s*$' || echo "  (query failed)"
    done; echo '```'; } > "$out"
  sed -n '/^```$/,/^```$/p' "$out" | sed '1d;$d'
  echo; echo "  Saved: $out"
}

case "$cmd" in
  start) if started; then echo "Already started at $(date -r "$(t_start)" '+%Y-%m-%d %H:%M'): use mark/status/report, or reset"; exit 0; fi
         add start; echo "  Next: open AIM. Mark phases with: bash 04_usage.sh mark <phase>";;
  mark)  started || { echo "Start first: bash 04_usage.sh start"; exit 1; }; [[ -n "${1:-}" ]] || { echo "Usage: mark <phase>"; exit 2; }; add "$1";;
  pause|resume) started || { echo "Start first: bash 04_usage.sh start"; exit 1; }
         if [[ "${1:-}" == "--at" ]]; then ts=$(at_epoch "${2:-}") || exit 2; add "$cmd" "$ts"; else add "$cmd"; fi;;
  status) status;;
  report) report;;
  stop)  started || { echo "Not started"; exit 1; }; [[ -n "$(t_end)" ]] || add stop; status; report;;
  reset) [[ -t 0 ]] || { echo "Not interactive: delete $CLOCK manually"; exit 1; }
         read -r -p "  Forget the stopwatch? (y/N) " a; [[ "$a" =~ ^[Yy]$ ]] && rm -f "$CLOCK" && echo "  reset";;
  -h|--help|"") usage;;
  *) echo "Unknown command $cmd"; usage; exit 2;;
esac
