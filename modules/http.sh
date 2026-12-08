#!/usr/bin/env bash

run_http() {
    local output="$1"
    local subdomains="$output/subdomains.txt"
    local results="$output/http_results.txt"

    : > "$results"

    if [[ ! -s "$subdomains" ]]; then
        warning "No subdomains available for HTTP probing."
        return 0
    fi

    info "Starting HTTP/HTTPS probing..."

    local total=0
    local found=0

    total=$(wc -l < "$subdomains")

    while IFS= read -r host; do
        [[ -z "$host" ]] && continue

        for scheme in https http; do
            local url="${scheme}://${host}"
            local response

            response=$(curl \
                --silent \
                --show-error \
                --location \
                --max-redirs 5 \
                --connect-timeout "$DEFAULT_TIMEOUT" \
                --max-time 10 \
                --user-agent "$USER_AGENT" \
                --output /dev/null \
                --write-out '%{http_code}|%{url_effective}|%{remote_ip}|%{content_type}' \
                "$url" 2>/dev/null) || true

            [[ -z "$response" ]] && continue

            IFS='|' read -r status final_url ip content_type <<< "$response"

            [[ "$status" == "000" || -z "$status" ]] && continue

            {
                echo "URL: $url"
                echo "STATUS: $status"
                echo "FINAL_URL: $final_url"
                echo "IP: ${ip:-N/A}"
                echo "CONTENT_TYPE: ${content_type:-N/A}"
                echo "----------------------------------------"
            } >> "$results"

            ((found+=1))

            success "$url [$status]"
        done

    done < "$subdomains"

    success "HTTP probing completed. Responses: $found"
    info "HTTP report: $results"
}
