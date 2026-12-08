#!/usr/bin/env bash

run_discovery() {
    local domain="$1"
    local wordlist="$2"
    local output="$3"

    local results="$output/subdomains.txt"

    local total=0
    local current=0
    local found=0

    : > "$results"

    total=$(awk '!/^[[:space:]]*(#|$)/ {n++} END {print n+0}' "$wordlist")

    info "Starting subdomain discovery..."
    info "Wordlist entries: $total"

    local wildcard_label="subenum-check-${RANDOM}-${RANDOM}"
    local wildcard_a wildcard_aaaa

    wildcard_a=$(dig +short "${wildcard_label}.${domain}" A 2>/dev/null || true)
    wildcard_aaaa=$(dig +short "${wildcard_label}.${domain}" AAAA 2>/dev/null || true)

    if [[ -n "$wildcard_a" || -n "$wildcard_aaaa" ]]; then
        warning "Wildcard DNS detected. Results may contain false positives."
    fi

    while IFS= read -r subdomain || [[ -n "$subdomain" ]]; do
        [[ "$subdomain" =~ ^[[:space:]]*(#|$) ]] && continue

        subdomain="${subdomain//[[:space:]]/}"

        if [[ ! "$subdomain" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$ ]]; then
            warning "Skipping invalid wordlist entry: $subdomain"
            continue
        fi

        local target="${subdomain,,}.${domain,,}"

        local a_records
        local aaaa_records

        a_records=$(dig +time=1 +tries=1 +short "$target" A 2>/dev/null || true)
        aaaa_records=$(dig +time=1 +tries=1 +short "$target" AAAA 2>/dev/null || true)

        current=$((current + 1))

        if [[ -n "$a_records" || -n "$aaaa_records" ]]; then
            echo "$target" >> "$results"
            found=$((found + 1))
            success "$target"
        fi

        if [[ "$SHOW_PROGRESS" == true ]]; then
            printf "\r${CYAN}[*] Progress: %d/%d | Found: %d${RESET}" \
                "$current" "$total" "$found"
        fi

    done < "$wordlist"

    echo

    sort -u "$results" -o "$results"

    success "Discovery completed. Found: $found"
    info "Results: $results"
}
