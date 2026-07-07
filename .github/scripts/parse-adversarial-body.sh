#!/usr/bin/env bash
# Pure parsing logic for verify-adversarial.yml — extracted so the regexes are
# offline-testable (write a harness at .github/scripts/test-adv-parser.sh — an
# advanced extra not shipped in this starter kit — and run it locally or from the
# ci.yml hygiene job). No gh calls, no GitHub event context: stdin and args only.
#
# Subcommands:
#   counts < body          "P0=N P1=N P2=N P3=N" on stdout.
#                          exit 12: no Adversarial Review section (workflow Step 1)
#                          exit 13: section present but counts unparseable (Step 2)
#                          (semantic codes sit off bash-reserved values — bash
#                          itself exits 2 on a script syntax error, which would
#                          otherwise masquerade as "no section")
#   refs   < body          "ISSUE_REF=<digits|empty>" + "VERSION_REF=<vX.Y.Z|empty>"
#                          (one per line; closes/fixes/resolves keywords accepted)
#   rows   <issue_ref> <version_ref> <backlog_path>
#                          "FOUND=<n> FOUND_ISSUE=<n> FOUND_VERSION=<n> FOUND_HYBRID=<n>"
#
# NOTE: `refs` and `rows` are NO LONGER called by verify-adversarial.yml — its
# BACKLOG-rows cross-check was removed when worker PRs were decoupled from any shared
# backlog file. They are retained for the harness + possible reuse (interactive/release
# row counting). Only `counts` is on the production path now.
#
# All outputs are digits / v-dotted-version tokens by construction (extracted via
# anchored grep), so the workflow can safely `eval` them.
set -euo pipefail

cmd_counts() {
  local BODY ADV_LINE BODY_ADV COUNTS_LINE P0 P1 P2 P3
  BODY=$(cat)

  # Step 1: body MUST contain an Adversarial Review section.
  if ! echo "$BODY" | grep -qiE 'adversarial[[:space:]]*review'; then
    return 12
  fi

  # Scope all counts parsing to the body FROM the Adversarial Review heading
  # onward. Worker PR bodies quote the Issue spec stub ABOVE the review section,
  # and a counts-shaped example line inside that quote would otherwise win the
  # first-match line selection below and conceal the real counts (gate-bypass
  # direction). Prefer a markdown/bold HEADING line ("## Adversarial Review",
  # "**Adversarial Review**") over the first plain mention, so prose ABOVE the
  # section that merely names the check can't drag quoted example counts into scope.
  # The fallback is guaranteed non-empty: the section check above just matched.
  ADV_LINE=$(echo "$BODY" | grep -niE '^[[:space:]]*(#{1,6}|\*\*)[[:space:]]*adversarial[[:space:]]*review' | head -1 | cut -d: -f1 || true)
  if [ -z "$ADV_LINE" ]; then
    ADV_LINE=$(echo "$BODY" | grep -niE 'adversarial[[:space:]]*review' | head -1 | cut -d: -f1)
  fi
  BODY_ADV=$(echo "$BODY" | tail -n +"$ADV_LINE")

  # Step 2: extract claimed counts. Three accepted forms, tried in order:
  #   (1) single-line prose "P0: N  P1: N  P2: N  P3: N"
  #   (2) "| P0 | N |" markdown-table rows
  #   (3) multi-line markers, one Pn per line (bold-bullet "- **P0**: N" or
  #       plain "P0: N") — last-resort fallback for a body that deviated from the
  #       single-line template.
  # For the single-line form we parse the first line containing all four.
  # Line detection bridges markers with `.*` and each count is then extracted
  # per-marker (anchored independently) — a single bridged P0…P1…P2…P3 match
  # with `[^0-9]+` bridges broke on any digit-bearing annotation between markers
  # (e.g. "P2: 4 (3 fixed, 1 deferred)") and FALSE-NEGATIVED the check even
  # though the review ran. Per-marker extraction bridges marker→count with
  # `[^0-9A-Za-z]+` (not `[^0-9]+`): letters end the bridge, so a marker NAME
  # appearing in a range token or annotation ("(P0-P3):", "(1 promoted from P2)")
  # can't donate its neighbor's digits.
  COUNTS_LINE=$(echo "$BODY_ADV" | grep -E 'P0[^0-9]+[0-9]+.*P1[^0-9]+[0-9]+.*P2[^0-9]+[0-9]+.*P3[^0-9]+[0-9]+' | head -1 || true)

  if [ -z "$COUNTS_LINE" ]; then
    # Table-row form. Tolerate aligned-padding tables (`| P0   | 0     |`) as well
    # as single-space form (`| P0 | 0 |`) — both are valid markdown.
    # The count is the first digit run AFTER the marker's closing pipe, anchored
    # with `[0-9]+$` on the -o match. A "first digit anywhere in the match"
    # extraction grabbed the digit inside the marker NAME (P0/P1/P2/P3),
    # fabricating counts as 0/1/2/3 for every table-form body — a table
    # `| P0 | 5 |` parsed as 0 and sailed through the workflow's P0 block-gate.
    P0=$(echo "$BODY_ADV" | grep -oE '\|[[:space:]]*P0[[:space:]]*\|[[:space:]]*[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    P1=$(echo "$BODY_ADV" | grep -oE '\|[[:space:]]*P1[[:space:]]*\|[[:space:]]*[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    P2=$(echo "$BODY_ADV" | grep -oE '\|[[:space:]]*P2[[:space:]]*\|[[:space:]]*[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    P3=$(echo "$BODY_ADV" | grep -oE '\|[[:space:]]*P3[[:space:]]*\|[[:space:]]*[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")

    # Form 3: multi-line markers — one Pn per line, bold-bullet (`- **P0**: 0`)
    # or plain (`P0: 0` on its own line). Only reached when BOTH the single-line
    # prose form AND the table form already failed, so it can never override a
    # correctly-parsed body. Each marker is extracted independently from BODY_ADV
    # (already scoped below the heading, so the quoted-spec-stub bypass guard still
    # holds), reusing the SAME per-marker bridge as the single-line path
    # (`[^0-9A-Za-z]+` — letters END the bridge, so a prose mention like "P0 has 3
    # issues" still refuses to match). head -1 keeps the FIRST count after each
    # marker, so digit-bearing same-line annotations can't leak.
    if [ -z "$P0" ] && [ -z "$P1" ] && [ -z "$P2" ] && [ -z "$P3" ]; then
      P0=$(echo "$BODY_ADV" | grep -oE 'P0[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
      P1=$(echo "$BODY_ADV" | grep -oE 'P1[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
      P2=$(echo "$BODY_ADV" | grep -oE 'P2[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
      P3=$(echo "$BODY_ADV" | grep -oE 'P3[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    fi
  else
    # `|| echo ""` so a line that passes loose detection but defeats the
    # stricter per-marker extraction falls through to the unparseable exit
    # below instead of dying opaquely on set -e.
    P0=$(echo "$COUNTS_LINE" | grep -oE 'P0[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    P1=$(echo "$COUNTS_LINE" | grep -oE 'P1[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    P2=$(echo "$COUNTS_LINE" | grep -oE 'P2[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
    P3=$(echo "$COUNTS_LINE" | grep -oE 'P3[^0-9A-Za-z]+[0-9]+' | head -1 | grep -oE '[0-9]+$' || echo "")
  fi

  if [ -z "${P0:-}" ] || [ -z "${P1:-}" ] || [ -z "${P2:-}" ] || [ -z "${P3:-}" ]; then
    return 13
  fi

  echo "P0=$P0 P1=$P1 P2=$P2 P3=$P3"
}

cmd_refs() {
  local BODY ISSUE_REF VERSION_REF
  BODY=$(cat)
  # All three GitHub closing keywords — gh's closingIssuesReferences API
  # recognizes closes/fixes/resolves but a closes-only regex previously missed
  # "Fixes #N" / "Resolves #N" PR bodies.
  ISSUE_REF=$(echo "$BODY" | grep -oiE '(closes|fixes|resolves)[[:space:]]+#[0-9]+' | head -1 | grep -oE '[0-9]+' || true)
  VERSION_REF=$(echo "$BODY" | grep -oiE 'v[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)
  echo "ISSUE_REF=$ISSUE_REF"
  echo "VERSION_REF=$VERSION_REF"
}

cmd_rows() {
  local ISSUE_REF="$1" VERSION_REF="$2" BACKLOG="$3"
  local FOUND_ISSUE=0 FOUND_VERSION=0 FOUND_HYBRID=0
  # Three canonical tag shapes (any one match suffices):
  #   [Adversarial issue-<N>]            (worker, pilot form)
  #   [Adversarial v{X.Y.Z}]             (release bundle)
  #   [Adversarial v{X.Y.Z} issue-<N>]   (worker, canonical form)
  # NOTE: a hybrid row matches BOTH the hybrid pattern and the version pattern, so
  # FOUND double-counts it. Pre-existing behavior — harmless because the workflow
  # only gates on FOUND > 0.
  if [ -n "$ISSUE_REF" ]; then
    FOUND_ISSUE=$(grep -cE "\[Adversarial issue-${ISSUE_REF}\]" "$BACKLOG" || true)
    FOUND_HYBRID=$(grep -cE "\[Adversarial v[0-9]+\.[0-9]+\.[0-9]+ issue-${ISSUE_REF}\]" "$BACKLOG" || true)
  fi
  if [ -n "$VERSION_REF" ]; then
    FOUND_VERSION=$(grep -cE "\[Adversarial ${VERSION_REF}( issue-[0-9]+)?\]" "$BACKLOG" || true)
  fi
  echo "FOUND=$((FOUND_ISSUE + FOUND_VERSION + FOUND_HYBRID)) FOUND_ISSUE=$FOUND_ISSUE FOUND_VERSION=$FOUND_VERSION FOUND_HYBRID=$FOUND_HYBRID"
}

case "${1:-}" in
  counts) shift; cmd_counts "$@" ;;
  refs)   shift; cmd_refs "$@" ;;
  rows)   shift; cmd_rows "$@" ;;
  *)
    echo "usage: parse-adversarial-body.sh counts|refs < body  ·  rows <issue_ref> <version_ref> <backlog_path>" >&2
    exit 64
    ;;
esac
