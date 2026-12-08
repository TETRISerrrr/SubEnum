# SubEnum

**Bash Subdomain Enumeration Toolkit**

A lightweight command-line tool written in Bash for subdomain discovery, DNS enumeration, and HTTP/HTTPS probing.

## Features

- Wordlist-based subdomain discovery
- IPv4 and IPv6 resolution
- DNS record enumeration (A, AAAA, CNAME)
- HTTP/HTTPS probing
- HTTP status code detection
- Redirect tracking
- Server IP and content-type detection
- Wildcard DNS detection
- Duplicate removal
- JSON, CSV, and TXT report generation
- Custom wordlist support

## Usage

Basic enumeration:

```bash
./subenum.sh -d example.com
```

Custom wordlist:

```bash
./subenum.sh -d example.com -w wordlists/common.txt
```

Custom output directory:

```bash
./subenum.sh -d example.com -o results
```

Disable HTTP/HTTPS probing:

```bash
./subenum.sh -d example.com --no-http
```

Disable DNS enrichment:

```bash
./subenum.sh -d example.com --no-dns
```

**Note:** DNS resolution is still required for initial subdomain discovery. The `--no-dns` option disables additional DNS record collection.

## Output

| File | Description |
|---|---|
| `subdomains.txt` | Discovered subdomains |
| `dns_results.txt` | DNS records |
| `http_results.txt` | HTTP/HTTPS results |
| `report.json` | JSON report |
| `report.csv` | CSV report |
| `report.txt` | Text report |
