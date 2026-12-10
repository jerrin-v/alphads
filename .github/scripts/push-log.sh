#!/bin/bash
# Rewrites two blocks in README.md:
#   VERSION markers  - the "Current version" table: site version, Build SHA and build time, the DS
#                      version, the GitLab commit, and when this copy was last published
#                      (from backup/BUILD.txt and the last successful "Publish site" run).
#   PUSH-LOG markers - the "Last 3 pushes" table from GitHub's push history for main, with the site
#                      version and Build SHA each push held (from backup/BUILD.txt at that commit).
# Pushes made by this log itself are skipped. Backups from before site versions show "—".
# Needs GH_TOKEN (the workflow passes github.token). Times are shown in UAE time.
set -euo pipefail
R="${GITHUB_REPOSITORY:-jerrin-v/alphads}"
TAB=$(mktemp)
VTAB=$(mktemp)
HIST=$(mktemp)
uae() { TZ=Asia/Dubai date -d "$1" '+%a %d %b %Y, %H:%M:%S'; }
# Fields of a BUILD.txt (on stdin): prints "site<TAB>build<TAB>ds"
fields() {
  python3 -c '
import re, sys
s = sys.stdin.read()
site = re.search(r"\bsite v([0-9][0-9.]*)", s)
build = re.search(r"\bbuild ([0-9a-f]{6,})", s)
ds = re.search(r"\bDS v([0-9][0-9.]*)", s) or re.search(r"website v([0-9][0-9.]*)", s)
print("\t".join(m.group(1) if m else "-" for m in (site, build, ds)))'
}
build_at() {
  gh api "repos/$R/contents/backup/BUILD.txt?ref=$1" -H "Accept: application/vnd.github.raw" 2>/dev/null | fields || true
}

# Current version
IFS=$'\t' read -r csite cbuild cds < <(fields < backup/BUILD.txt) || true
[ "$csite" = "-" ] && csite=""; [ "$cbuild" = "-" ] && cbuild=""; [ "$cds" = "-" ] && cds=""
gsha=$(sed -n '1s/.*@ \([0-9a-f]\{7,\}\).*/\1/p' backup/BUILD.txt)
built=$(sed -n 's/^Built \(.*\) UAE time.*/\1/p' backup/BUILD.txt)
[ -n "$built" ] || built=$(sed -n 's/^Packed \(.*\) UAE time.*/\1/p' backup/BUILD.txt)
pub=$(gh api "repos/$R/actions/runs?branch=main&status=success&per_page=50" \
  --jq '[.workflow_runs[] | select(.name=="Publish site")] | sort_by(.updated_at) | last | if . == null then "" else .updated_at end')
if [ -n "$pub" ]; then pubt=$(uae "$pub"); else pubt="—"; fi
{
  printf '| Site version | Build SHA | Built (UAE time) | DS version | GitLab commit | Published here (UAE time) |\n|---|---|---|---|---|---|\n'
  printf '| **%s** | %s | %s | %s | `%s` | %s |\n' "${csite:-—}" "$( [ -n "$cbuild" ] && printf "\`%s\`" "$cbuild" || printf "—" )" "${built:-—}" "${cds:-—}" "${gsha:-—}" "$pubt"
} > "$VTAB"

# Last 3 pushes
printf '| # | Pushed (UAE time, UTC+4) | Site version | Build SHA | Commit | What changed | Site |\n|---|---|---|---|---|---|---|\n' > "$TAB"
# The commits in main today (sha, author time, subject). GitHub's push log keeps pushes whose commits
# were rewritten later (the history was cut on 15 Nov 2026): such a push links to the commit of today's
# history with the same author time and subject, and a push with no such commit is left out.
gh api "repos/$R/commits?sha=main&per_page=100" \
  --jq '.[] | [.sha, .commit.author.date, (.commit.message | split("\n")[0])] | @tsv' > "$HIST"
n=0
while IFS=$'\t' read -r ts sha; do
  adate=""; msg=""
  IFS=$'\t' read -r adate msg < <(gh api "repos/$R/commits/$sha" \
    --jq '[.commit.author.date, (.commit.message | split("\n")[0])] | @tsv' 2>/dev/null) || true
  case "$msg" in "Update push log"*) continue ;; esac
  cur=$(S="$sha" D="$adate" M="$msg" awk -F'\t' '$1 == ENVIRON["S"] || ($2 == ENVIRON["D"] && $3 == ENVIRON["M"] && ENVIRON["M"] != "") { print $1; exit }' "$HIST")
  [ -n "$cur" ] || continue
  n=$((n+1))
  when=$(uae "$ts")
  site=""; build=""; ds=""
  IFS=$'\t' read -r site build ds < <(build_at "$cur") || true
  [ "$site" = "-" ] && site=""; [ "$build" = "-" ] && build=""
  if [ -n "$build" ]; then build="\`$build\`"; else build="—"; fi
  run=$(gh api "repos/$R/actions/runs?head_sha=$sha&per_page=30" \
    --jq '[.workflow_runs[] | select(.name=="Publish site")] | sort_by(.created_at) | last | if . == null then "" else .status + ":" + (.conclusion // "") end')
  case "$run" in
    "")                  pubs="No site change" ;;
    completed:success)   pubs="✅ Published" ;;
    completed:*)         pubs="❌ Publish ${run#completed:}" ;;
    *)                   pubs="⏳ Publishing" ;;
  esac
  msg=${msg//|/\\|}
  printf '| %s | %s | %s | %s | [`%s`](https://github.com/%s/commit/%s) | %s | %s |\n' \
    "$n" "$when" "${site:-—}" "$build" "${cur:0:7}" "$R" "$cur" "$msg" "$pubs" >> "$TAB"
  [ "$n" -ge 3 ] && break
done < <(gh api "repos/$R/activity?ref=refs/heads/main&activity_type=push&per_page=30" \
  --jq '.[] | select(.actor.login != "github-actions[bot]") | [.timestamp, .after] | @tsv')

python3 - README.md "$TAB" "$VTAB" <<'PY'
import sys, re
p = sys.argv[1]
s = open(p).read()
for name, f in (('PUSH-LOG', sys.argv[2]), ('VERSION', sys.argv[3])):
    t = open(f).read()
    s, k = re.subn(r'(<!-- %s:START -->)\n.*?(<!-- %s:END -->)' % (name, name),
                   lambda m: m.group(1) + '\n' + t.rstrip('\n') + '\n' + m.group(2), s, flags=re.S)
    assert k == 1, name + " markers not found"
open(p, 'w').write(s)
PY
rm -f "$TAB" "$VTAB" "$HIST"
