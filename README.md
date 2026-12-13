<div align="center">
  <img src="basedrecon_logo.png" alt="BasedRecon Logo" width="420" />

  <h3>Modular OSINT Toolkit & Attack Surface Mapping</h3>

  <p>
    <img src="https://img.shields.io/badge/Ruby-3.x-CC342D?style=flat-square&logo=ruby&logoColor=white" alt="Ruby" />
    <img src="https://img.shields.io/badge/Version-1.0.2-00C853?style=flat-square" alt="Version" />
    <img src="https://img.shields.io/badge/Modules-16%20OSINT%20%2F%20Recon-1F2937?style=flat-square" alt="Modules" />
    <img src="https://img.shields.io/badge/Interface-Visual%20HUD%20%2B%20BSRConsole-00C853?style=flat-square" alt="Interface" />
  </p>

  <p>
    <a href="README.md">🇺🇸 English</a>
    |
    <a href="README.pt-BR.md">🇧🇷 Português (BR)</a>
  </p>
</div>

---

## Overview

**BasedRecon** is a Ruby-based OSINT toolkit for attack surface mapping, built for Red Teamers, threat analysts, and security researchers. Designed around a lightweight CLI architecture, it combines **16 specialized modules** across individual intelligence, corporate reconnaissance, network/infrastructure discovery, web inspection, and local file metadata analysis.

It can be operated via a structured **Visual HUD Menu** (default) or switched on the fly to **BSRConsole**, an interactive Metasploit-style shell. Rather than relying on a single reconnaissance technique, BasedRecon combines multiple intelligence sources, public databases, search engines, DNS records, and technical inspection modules to build a broader picture of its targets.

## Live HTML Reports

The Massive Complete Recon module orchestrates multiple reconnaissance operations and generates a local, interactive HTML report (`127.0.0.1:4444`) with PDF export via the browser's print dialog.

<p align="center">
  <img src="images/report.png" alt="BasedRecon HTML Report" width="100%">
</p>

## Module Showcase
<table align="center">
  <tr>
    <td align="center" width="50%">
      <img src="images/example01.png" alt="Individual OSINT" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example02.png" alt="Corporate Recon" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example03.png" alt="Network Recon" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example04.png" alt="Recon Module" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example05.png" alt="Recon Module" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example06.png" alt="Recon Module" width="100%">
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/example07.png" alt="Recon Module" width="100%">
    </td>
    <td align="center" width="50%">
      <img src="images/example08.png" alt="Recon Module" width="100%">
    </td>
  </tr>
</table>
---

## Installation & Dependencies

### Core Requirements

* **Ruby** `>= 3.0`
* **Bundler** (`gem install bundler`)
* **Linux, macOS, or Windows** environment
* **Internet connection** for the online reconnaissance modules

### Setup

```bash
git clone https://github.com/iblamemateus/basedrecon.git
cd basedrecon
ruby install.rb
```

```text
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
+                                                                      +
+  BasedRecon Install Dependencies                                     +
+  Operational System: Windows                                         +
+  Checking and installing missing dependencies.                       +
+  Recommended Linux distributions:                                    +
+      - Kali Linux                                                    +
+      - Parrot Security OS                                            +
+      - BlackArch Linux                                               +
+      - Ubuntu                                                        +
+                                                                      +
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

[*] Checking Ruby dependencies...
```

### External Dependencies

BasedRecon runs out of the box for most passive OSINT checks, but installing the tools below unlocks metadata extraction and active reconnaissance capabilities:

| Dependency | Purpose |
| :--- | :--- |
| **`exiftool`** | Required by the **File Metadata** module (`forensics/metadata`) to extract EXIF, author, device, and GPS data |
| **`nmap`** | Enables optional active port & service scanning hooks inside **Shodan Host Recon** (`network/shodan`) |
| **`holehe`** | Checks whether an email address is registered on more than 120 websites and online services, without sending notifications to the target email address (`individual/email`) |
| **Notice** | The `install.rb` installation file installs the dependencies by default. However, in the event of any discrepancies, manual installation is required (not mandatory, but recommended). |

Quick install for external tools:

* **Debian / Ubuntu / Kali:** `sudo apt update && sudo apt install -y libimage-exiftool-perl nmap`
* **Arch Linux:** `sudo pacman -S perl-image-exiftool nmap`
* **macOS (Homebrew):** `brew install exiftool nmap`
* **Windows (Winget):** `winget install OliverBetz.ExifTool Insecure.Nmap`

---

## Modules

### 1. Individual & Identity OSINT

Tools for discovering publicly available information associated with individuals and digital identities.

| Module | Description |
| :--- | :--- |
| **Username Recon** | Searches across 70+ major social networks and online platforms to identify profiles associated with a username. On a hit, offers interactive `y/N` pivoting into **GitHub Leaker** and **Email Footprint** to keep digging from the same identity. |
| **Email Footprint** | Maps the domain's mail servers via MX records, checks registered accounts on 120+ sites with `holehe`, surfaces public GitHub commits associated with the address, and checks known data breaches via XposedOrNot, including password-exposure risk levels per breach. |
| **Phone Lookup** | Extracts carrier and regional information, evaluates VoIP/burner indicators, checks public spam databases, and generates targeted Google Dorks. |
| **GitHub Leaker** | Analyzes public GitHub push events to extract commit author identities and email addresses from commit metadata, with `y/N` pivoting into **Email Footprint** when an address surfaces. |

### 2. Corporate & Brand Intelligence

Corporate reconnaissance focused on organizational identity, infrastructure discovery, and publicly available business information.

| Module | Description |
| :--- | :--- |
| **CNPJ Corporate (BR)** | Retrieves Brazilian company registration information, federal status, share capital, and the Quadro de Sócios e Administradores (QSA). |
| **Corporate Identity** | Retrieves official RDAP registration information and analyzes DMARC policies to assess email authentication configurations. |
| **Admin Panel Search** | Searches websites for administrative interfaces using two built-in wordlists: Quick and Complete. |
| **ORG Dorks Generator** | Interactive TTY-based Google Dorks generator with specialized queries for public documents, configuration files, authentication portals, API documentation, directory listings, and more. |
| **CMS & WAF Technology Inspector** | Identifies CMS technologies, WAF/CDN signatures, and missing OWASP-related HTTP security headers, with `y/N` pivoting into **Fast Web Vuln Scanner**. |
| **Massive Complete Recon** | Automated reconnaissance pipeline combining multiple OSINT and infrastructure checks, with a local Puma-powered HTML report server. |

### 3. Network & Infrastructure Reconnaissance

Network discovery and infrastructure intelligence for mapping domains, identifying exposed services, and analyzing network-related information.

| Module | Description |
| :--- | :--- |
| **Domain & Subdomains** | Maps DNS records (A, MX, NS, TXT/SPF) and performs passive subdomain discovery through Certificate Transparency and external discovery sources. When multiple targets surface, you select one across the main domain and the discovered subdomains, then pivot with `y/N` prompts into **CMS & WAF Technology Inspector**, **Fast Web Vuln Scanner**, and **Shodan Host Recon**. |
| **Shodan Host Recon** | Enumerates open ports, identifies services and CPEs, checks vulnerability references through Shodan InternetDB, and provides an optional active Nmap scanning workflow. |
| **IP Geolocation & ASN** | Retrieves IP geolocation information, ISP details, geographical coordinates, and BGP ASN information. |
| **BSSID / MAC Inspector** | Analyzes BSSID/MAC addresses to identify hardware manufacturers through OUI lookup and inspect address properties. |
| **Fast Web Vuln Scanner** | Performs fast CVE lookups and checks for potential CORS misconfigurations and exposure of critical web resources, with `y/N` pivoting into **Shodan Host Recon**. |

### 4. File Metadata Analysis

Local file analysis for extracting information that may not be immediately visible to the user, powered by ExifTool.

| Module | Description |
| :--- | :--- |
| **File Metadata** | Extracts EXIF metadata, author information, software signatures, device details, and embedded GPS coordinates from supported local files. |

### 5. Utilities & Configuration

| Module | Description |
| :--- | :--- |
| **API Key Manager** | Manages optional third-party API credentials, including Shodan API integration. |

---

## Module Documentation

Short per-module docs, covering purpose, inputs, example output, and any API keys
needed, live in [`docs/`](docs/README.md). Covered so far:

- [Username Recon](docs/individual-username.md)
- [IP Geolocation & ASN](docs/network-ip.md)
- [Shodan Host Recon](docs/network-shodan.md)

---

## Usage

### Visual HUD Mode (Default)

```bash
ruby bin/basedrecon
```

> **Tip:** Optional third-party API keys (such as Shodan) can be configured directly via the **API Key Manager** inside the Visual HUD menu.

### CLI Flags

| Flag | Description |
| :--- | :--- |
| *(none)* | Launches the interactive **Visual HUD Menu** |
| `-c`, `--console` | Launches the **Interactive Console (`BSRConsole`)** |
| `-h`, `--help` | Displays usage help and module overview |
| `-v`, `--version` | Prints the current version |

---

## Interactive Console (`BSRConsole`)

For faster workflows and rapid pivoting across modules, BasedRecon includes **BSRConsole**, a lightweight, Metasploit-style interactive shell. Your `TARGET` persists when switching modules, allowing you to chain multiple OSINT checks without re-entering inputs, and you can jump back into the Visual HUD at any time using `run menu`.

<table align="center">
  <tr>
    <td align="center" width="33%">
      <img src="images/console01.png" alt="BSRConsole" width="100%">
    </td>
    <td align="center" width="33%">
      <img src="images/console02.png" alt="BSRConsole" width="100%">
    </td>
    <td align="center" width="33%">
      <img src="images/console03.png" alt="BSRConsole" width="100%">
    </td>
  </tr>
</table>

### Launch

```bash
ruby bin/basedrecon --console
```

### Module Pivoting & Output Clarity

Recon rarely stops at a single module. BSRConsole supports **interactive module chaining**: when a module finishes and a natural next step exists, it asks before moving on. Every pivot is a `y/N` prompt, so nothing runs that you did not approve:

- **Username Recon** pivots into **GitHub Leaker** and **Email Footprint** when a profile or address surfaces.
- **Domain & Subdomains** ends with **target selection** across the main domain and every discovered subdomain, then offers to pivot the selected target into **CMS & WAF Technology Inspector**, **Fast Web Vuln Scanner** (with the target rewritten to a full `https://` URL), and **Shodan Host Recon**.

Output clarity is handled by **`UiFormat`**, the shared formatting layer used across modules. It keeps results readable during long runs with two rules: concise explanatory hints printed under key findings and sections, so a raw value is never left without context, and high-contrast highlighting reserved for critical findings or errors, so what matters stands out the moment it appears.

### Example: Domain Pivoting

```text
basedrecon (network) [target domain (e.g. company.com)]> juice-shop.herokuapp.com

[*] Starting Domain Recon for: juice-shop.herokuapp.com
    ↳ Enumerates core DNS records and passive subdomains before pivoting into web/network modules.

[1/2] - DNS RECORDS
    ↳ Network baseline: shows where the host resolves along with mail and security policies.
[+] IPv4 (A)     : 75.2.17.243, 166.117.24.213, 166.117.220.134, 166.117.223.131
    ↳ Primary IPv4 addresses; multiple IPs often indicate a CDN, load balancer, or Anycast.

[2/2] - SUBDOMAINS
    ↳ Subdomains gathered from passive sources (crt.sh and HackerTarget); useful secondary targets.
[!] No subdomains found (all sources responded).

[?] Pivot options available for juice-shop.herokuapp.com:
    ↳ WebInspector = headers/WAF/CMS | VulnSpider = exposures/CORS/CVEs | ShodanHost = ports/services.
[>] Pivot to WebInspector (juice-shop.herokuapp.com)? [y/N]: y

[*] Pivoting to WebInspector for: juice-shop.herokuapp.com

[*] Inspecting https://juice-shop.herokuapp.com...

[1/3] WAF Detection
[-] No known WAF detected.

[2/3] CMS Detection
[*] Detecting CMS for https://juice-shop.herokuapp.com:
[-] Unknown CMS.

[3/3] OWASP Headers
[*] Checking OWASP Security Headers for https://juice-shop.herokuapp.com:
[-] Strict-Transport-Security : Missing
[-] Content-Security-Policy : Missing
[+] X-Frame-Options : SAMEORIGIN
[+] X-Content-Type-Options : nosniff
[-] Referrer-Policy : Missing
[+] Permissions-Policy : payment=(self)
[!] Info Leak (server) : Heroku

──────────────────────────────────────────────────────────────
[>] Pivot to VulnSpider (https://juice-shop.herokuapp.com)? [y/N]: y

[*] Pivoting to VulnSpider for: https://juice-shop.herokuapp.com

[RAPID VULN MODE] Launching targeted exposure & CVE checks on juice-shop.herokuapp.com...

[1/3] - SOFTWARE FINGERPRINT & CVE LOOKUP
[+] Server Header   : Heroku
[+] X-Powered-By    : Hidden

[2/3] - CRITICAL FILE & ENDPOINT EXPOSURE
[!] [INFO] Security Policy Disclosure  : https://juice-shop.herokuapp.com/.well-known/security.txt

[3/3] - CORS MISCONFIGURATION CHECK
[!] PERMISSIVE CORS    : Access-Control-Allow-Origin is set to wildcard (*)

──────────────────────────────────────────────────────────────
[>] Pivot to ShodanHost (juice-shop.herokuapp.com)? [y/N]: n
--------------------------------------------------
```

### Console Commands

| Command | Description |
| :--- | :--- |
| `modules` | Lists all 16 OSINT & recon modules with index numbers |
| `use <path \| #>` | Loads a module by path (e.g., `individual/github`) or index (e.g., `use 4`) |
| `set TARGET <value>` | Sets the target value (kept across module switches) |
| `options` | Displays the loaded module, current `TARGET`, and expected input format |
| `run` / `exploit` | Executes the active module |
| `run menu` / `menu` | Opens the Visual HUD Menu |
| `back` | Unloads the active module |
| `clear` | Clears the terminal screen |
| `exit` / `quit` | Exits BasedRecon |

---

## Legal Disclaimer

BasedRecon is built strictly for **educational purposes, authorized security assessments, and defensive research**. The developer assumes no responsibility for any misuse, damages, or privacy violations resulting from the use of this tool. You are solely responsible for your own actions and agree to operate within applicable legal boundaries.

---

## Author

<div align="center">
  <br>
  <p>
    <code>Author <b><a href="https://github.com/iblamemateus">Matheus Vasconcelos</a></b> (@iblamemateus)</code><br>
    <code>IG: <b><a href="https://www.instagram.com/teusmann/">@teusmann</a></b></code>
  </p>
  <sub>Beyond the Surface. Into the Intelligence.</sub>
</div>
