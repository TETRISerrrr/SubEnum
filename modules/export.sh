#!/usr/bin/env bash

run_export() {
    local domain="$1"
    local output="$2"

    local subdomains="$output/subdomains.txt"
    local dns_report="$output/dns_results.txt"
    local http_report="$output/http_results.txt"

    local json="$output/report.json"
    local csv="$output/report.csv"
    local txt="$output/report.txt"

    local scan_date
    scan_date=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    local count=0
    local subdomains_json

    count=$(awk 'END {print NR}' "$subdomains")

    info "Generating reports..."

    # JSON EXPORT
    subdomains_json=$(jq -Rsc \
        'split("\n") | map(select(length > 0))' "$subdomains")

    jq -n \
        --arg domain "$domain" \
        --arg date "$scan_date" \
        --argjson count "$count" \
        --argjson subdomains "$subdomains_json" \
        --arg dns "$(cat "$dns_report" 2>/dev/null || true)" \
        --arg http "$(cat "$http_report" 2>/dev/null || true)" \
        '{
            tool: "SubEnum",
            version: "1.0.0",
            target: $domain,
            scan_date: $date,
            statistics: {
                discovered_subdomains: $count
            },
            subdomains: $subdomains,
            dns_report: $dns,
            http_report: $http
        }' > "$json"

    # CSV EXPORT - PURE BASH
    {
        printf 'subdomain\n'

        while IFS= read -r host; do
            [[ -z "$host" ]] && continue

            host="${host//\"/\"\"}"

            printf '"%s"\n' "$host"
        done < "$subdomains"

    } > "$csv"

    # TXT EXPORT
    {
        echo "========================================"
        echo "             SubEnum Report"
        echo "========================================"
        echo
        echo "Target: $domain"
        echo "Scan date: $scan_date"
        echo "Discovered subdomains: $count"
        echo
        echo "========================================"
        echo "             SUBDOMAINS"
        echo "========================================"

        cat "$subdomains"

        echo
        echo "========================================"
        echo "             DNS RESULTS"
        echo "========================================"

        cat "$dns_report" 2>/dev/null || true

        echo
        echo "========================================"
        echo "             HTTP RESULTS"
        echo "========================================"

        cat "$http_report" 2>/dev/null || true

        echo
        echo "========================================"
        echo "             END OF REPORT"
        echo "========================================"

    } > "$txt"

    success "Reports generated:"
    info "JSON: $json"
    info "CSV:  $csv"
    info "TXT:  $txt"
}
