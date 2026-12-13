# Corporate Identity (`corporate/identity`)

Looks up public domain-registration details and the domain's DMARC email policy.

- **Source:** `lib/based_recon/modules/corporate/corporate_identity.rb`
  (`CorporateIdentity`)

## Purpose

Queries RDAP for domain registration data, then reads the domain's `_dmarc`
DNS TXT record. It reports available registration status, DNSSEC, owner or
organization, registry contact details, and the DMARC policy and reporting
addresses.

## Inputs

| Input | Format |
| --- | --- |
| `TARGET` | A domain such as `example.com` or `example.com/path`. An `http://` or `https://` scheme and a leading `www.` are removed. |

In the console the expected input is `target company domain (e.g.
company.com)`. Domains ending in `.br` use `rdap.registro.br`; other domains
use `rdap.org`.

## How to run

- **Visual HUD menu:** launch `ruby bin/basedrecon` and pick
  **Corporate Identity**.
- **Console:** launch `ruby bin/basedrecon --console`, then:

```text
basedrecon > use corporate/identity
basedrecon (corporate/identity) > set target example.com
basedrecon (corporate/identity) > run
```

## Example output

The following values are illustrative; actual fields depend on the RDAP
response and DNS records for the target.

```text
[*] Querying Official RDAP Registry & Cloud Identity for: example.com

[1/2] - OFFICIAL RDAP REGISTRY DATA
[+] Domain Status   : active
[+] DNSSEC Signed?  : No
[+] Legal Owner/Org : Example Organization
[+] Document / ID   : EXAMPLE-1

[2/2] - DMARC POLICY & SECURITY CONTACT EXTRACTION
[+] DMARC Record    : v=DMARC1; p=reject; rua=mailto:dmarc@example.invalid
[+] Policy Status   : REJECT (Strict Anti-Spoofing Active)
[+] SOC / Report To : dmarc@example.invalid
```

If the domain has no `_dmarc` TXT record, the module reports DMARC as missing.
RDAP and DNS errors are printed as lookup notices or errors.

## API keys

None. RDAP and DNS lookups require internet access.

## Notes

- Some registries redact owner or contact details, so those output lines may
  be absent or show a private/redacted value.
- The module displays information returned by public RDAP and DNS sources; it
  does not verify that the registration details are complete or current.
