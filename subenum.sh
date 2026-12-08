#!/usr/bin/env bash

set -Eeuo pipefail

VERSION="1.0.0"
PROJECT="SubEnum"

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$BASE_DIR/config/config.conf"
source "$BASE_DIR/modules/discovery.sh"
source "$BASE_DIR/modules/dns.sh"
source "$BASE_DIR/modules/http.sh"
source "$BASE_DIR/modules/export.sh"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
GRAY='\033[0;90m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { echo -e "${BLUE}[*]${RESET} $*"; }
success() { echo -e "${GREEN}[+]${RESET} $*"; }
warning() { echo -e "${YELLOW}[!]${RESET} $*"; }
error()   { echo -e "${RED}[-]${RESET} $*" >&2; }

banner() {
    clear
    echo -e "${RED}${BOLD}"
    cat <<'BANNER'
   _____       ____
  / ___/__  __/ __ \__  _____
  \__ \/ / / / / / / / / / _ \
 ___/ / /_/ / /_/ / /_/ /  __/
/____/\__,_/_____/\__,_/\___/
BANNER
    echo -e "${RESET}"
    echo -e "${GRAY}  Subdomain Enumeration Toolkit${RESET}"
    echo -e "${GRAY}  Version: ${VERSION}${RESET}"
    echo
}

usage() {
    cat <<'HELP'
Usage:
  ./subenum.sh -d example.com [options]

Options:
  -d, --domain DOMAIN    Target domain
  -w, --wordlist FILE    Custom wordlist
  -o, --output DIR       Output directory
      --no-http          Disable HTTP probing
      --no-dns           Disable DNS record enrichment
  -h, --help             Show help
  -v, --version          Show version

Examples:
  ./subenum.sh -d example.com
  ./subenum.sh -d example.com -w wordlists/common.txt
  ./subenum.sh -d example.com -o output
HELP
}

check_dependencies() {
    local missing=()

    for cmd in curl dig jq; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done

    if ((${#missing[@]})); then
        error "Missing dependencies: ${missing[*]}"
        info "Install: sudo apt install curl dnsutils jq"
        exit 1
    fi
}

validate_domain() {
    local domain="$1"

    if [[ ! "$domain" =~ ^([a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}$ ]]; then
        error "Invalid domain: $domain"
        exit 1
    fi
}

main() {
    local domain=""
    local wordlist="$BASE_DIR/wordlists/common.txt"
    local output="$BASE_DIR/output"
    local use_http=true
    local use_dns=true

    while (($#)); do
        case "$1" in
            -d|--domain)
                [[ $# -ge 2 ]] || { error "Missing domain"; exit 1; }
                domain="$2"
                shift 2
                ;;
            -w|--wordlist)
                [[ $# -ge 2 ]] || { error "Missing wordlist"; exit 1; }
                wordlist="$2"
                shift 2
                ;;
            -o|--output)
                [[ $# -ge 2 ]] || { error "Missing output directory"; exit 1; }
                output="$2"
                shift 2
                ;;
            --no-http)
                use_http=false
                shift
                ;;
            --no-dns)
                use_dns=false
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            -v|--version)
                echo "$PROJECT $VERSION"
                exit 0
                ;;
            *)
                error "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
    done

    [[ -n "$domain" ]] || {
        error "Target domain is required."
        usage
        exit 1
    }

    validate_domain "$domain"
    check_dependencies

    [[ -f "$wordlist" ]] || {
        error "Wordlist not found: $wordlist"
        exit 1
    }

    banner
    mkdir -p "$output"

    info "Target: $domain"
    info "Wordlist: $wordlist"
    info "Output: $output"

    # Stage 1: Subdomain discovery
    run_discovery "$domain" "$wordlist" "$output"

    # Stage 2: DNS enrichment
    if [[ "$use_dns" == true ]]; then
        run_dns "$domain" "$output"
    fi

    # Stage 3: HTTP probing
    if [[ "$use_http" == true ]]; then
        run_http "$output"
    fi

    # Stage 4: Report generation
    run_export "$domain" "$output"

    success "Enumeration completed."
}

main "$@"
