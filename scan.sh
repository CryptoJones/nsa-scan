#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Aaron K. Clark
#
# nsa-scan — clone a curated subset of NSA's public GitHub repositories,
# then grep them for recruitment / careers strings.
#
# Output goes to ./results/ as one file per pattern.
#
# Usage:
#   ./scan.sh           # clone + scan
#   ./scan.sh --scan    # scan only (assumes clones already exist)
#   ./scan.sh --clone   # clone only

set -euo pipefail

REPOS_MAIN=(
    nationalsecurityagency.github.io
    lemongraph
    enigma-simulator
    emissary
    qgis-latlontools-plugin
    SIMP
    fractalrabbit
    DCP
)

REPOS_CYBER=(
    nsacyber.github.io
    GRASSMARLIN
    goSecure
    Event-Forwarding-Guidance
    Mitigating-Web-Shells
)

# Patterns worth looking at. Each tuple is "label|regex".
PATTERNS=(
    "intelligencecareers|intelligencecareers\\.gov"
    "nsa-careers-url|nsa\\.gov/careers|nsa\\.gov.+career"
    "careers-word|\\b(careers?)\\b"
    "recruit-word|\\b(recruit|recruiter|recruiting|recruitment)\\b"
    "hiring-word|\\bhiring\\b"
    "join-us|\\b(join (us|the team|our team|the IC|NSA|nsa))\\b"
    "apply-near-nsa|apply.*nsa|nsa.*apply"
    "cryptanalyst|cryptanalys"
    "sigint|sigint|signals intelligence"
)

clone_one() {
    local owner="$1" name="$2"
    if [[ ! -d "$name" ]]; then
        git clone --depth 1 --quiet "https://github.com/$owner/$name.git" || {
            echo "  ! clone failed for $owner/$name"
            return 1
        }
    fi
}

do_clone() {
    echo "[+] Cloning NSA org repos..."
    for r in "${REPOS_MAIN[@]}"; do
        printf "  %-40s " "NationalSecurityAgency/$r"
        clone_one NationalSecurityAgency "$r" && echo "ok"
    done
    echo "[+] Cloning nsacyber org repos..."
    for r in "${REPOS_CYBER[@]}"; do
        printf "  %-40s " "nsacyber/$r"
        clone_one nsacyber "$r" && echo "ok"
    done
}

do_scan() {
    mkdir -p results
    : > results/SUMMARY.md
    {
        echo "# Scan results"
        echo
        echo "Generated: $(date -u +%FT%TZ)"
        echo
    } > results/SUMMARY.md

    for tuple in "${PATTERNS[@]}"; do
        local label="${tuple%%|*}"
        local pattern="${tuple#*|}"
        local out="results/${label}.txt"

        echo "[+] scanning pattern: $label (/$pattern/)"
        grep -rIniE \
            --exclude-dir=.git --exclude-dir=node_modules \
            --exclude='*.min.js' --exclude='*.min.css' --exclude='*.css' \
            --exclude='LICENSE' --exclude='LICENSE.*' \
            "$pattern" . 2>/dev/null | grep -v "^./results/" > "$out" || true

        local count
        count=$(wc -l < "$out")
        {
            echo "## \`$label\` — \`$pattern\`"
            echo
            echo "${count} matching lines."
            echo
            if [[ "$count" -gt 0 ]]; then
                echo '```'
                head -20 "$out"
                echo '```'
            fi
            echo
        } >> results/SUMMARY.md
    done

    echo
    echo "[+] Summary written to results/SUMMARY.md"
}

case "${1:-all}" in
    --clone)  do_clone ;;
    --scan)   do_scan ;;
    all|"")   do_clone; do_scan ;;
    *)        echo "Usage: $0 [--clone|--scan]"; exit 1 ;;
esac
