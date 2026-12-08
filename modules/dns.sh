#!/usr/bin/env bash

run_dns() {
    local domain="$1"
    local output="$2"

    local subdomains="$output/subdomains.txt"
    local dns_results="$output/dns_results.txt"

    : > "$dns_results"

    if [[ ! -s "$subdomains" ]]; then
        warning "No subdomains available for DNS enrichment."
        return 0
    fi

    info "Starting DNS enrichment..."

    while IFS= read -r host; do
        [[ -z "$host" ]] && continue

        local a_record
        local aaaa_record
        local cname_record

        a_record=$(dig +time=2 +tries=1 +short "$host" A 2>/dev/null | tr '\n' ',' | sed 's/,$//' || true)

        aaaa_record=$(dig +time=2 +tries=1 +short "$host" AAAA 2>/dev/null | tr '\n' ',' | sed 's/,$//' || true)

        cname_record=$(dig +time=2 +tries=1 +short "$host" CNAME 2>/dev/null | tr '\n' ',' | sed 's/,$//' || true)

        {
            echo "HOST: $host"
            echo "A: ${a_record:-N/A}"
            echo "AAAA: ${aaaa_record:-N/A}"
            echo "CNAME: ${cname_record:-N/A}"
            echo "----------------------------------------"
        } >> "$dns_results"

    done < "$subdomains"

    success "DNS enrichment completed."
    info "DNS report: $dns_results"
}
