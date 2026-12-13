# CNPJ Corporate (BR) (`corporate/cnpj`)

Looks up a Brazilian company's public registration record by CNPJ.

- **Source:** `lib/based_recon/modules/corporate/cnpj_recon.rb`
  (`CNPJRecon`)

## Purpose

Queries BrasilAPI's CNPJ endpoint and prints the registered company name,
registration status, opening date, share capital, main activity, contact and
address fields, and partner/director (QSA) records when they are present.

## Inputs

| Input | Format |
| --- | --- |
| `TARGET` | A Brazilian CNPJ with 14 digits, with or without punctuation. For example, `11.222.333/0001-81`. Non-digit characters are removed before the length check. |

In the console the expected input is shown as `target CNPJ`. A value with
other than 14 digits is rejected before the request.

## How to run

- **Visual HUD menu:** launch `ruby bin/basedrecon` and pick
  **CNPJ Corporate (BR)**.
- **Console:** launch `ruby bin/basedrecon --console`, then:

```text
basedrecon > use corporate/cnpj
basedrecon (corporate/cnpj) > set target 11.222.333/0001-81
basedrecon (corporate/cnpj) > run
```

## Example output

The values below are illustrative and are not a live company lookup. The QSA
section appears only when the API response includes partner/director records.

```text
[*] Querying corporate records for CNPJ: 11222333000181...

[1/3] - CORPORATE OVERVIEW
[+] Legal Name     : Example Company Ltda.
[+] Trade Name     : Example
[+] Status         : Active (Since 2020-01-01)
[+] Opening Date   : 2020-01-01
[+] Share Capital  : R$ 10000.0
[+] Main Activity  : Example business activity

[2/3] - CONTACT & LOCATION
[+] Phone          : 11999999999
[+] Email          : contact@example.invalid
[+] Address        : Example Street, 1 - Centro
[+] City / State   : Example City - SP (CEP: 00000-000)

[3/3] - PARTNERS & DIRECTORS (QSA)
 -> Example Partner (Partner)
```

An HTTP 404 is reported as `CNPJ not found in federal database.` Other request
or parsing errors are printed as an HTTP or connection error.

## API keys

None. The module requests `https://brasilapi.com.br/api/cnpj/v1/<cnpj>` and
requires internet access.

## Notes

- The module checks that the normalized value contains 14 digits; the remote
  API determines whether a matching registration exists.
- Returned fields depend on the public registry record. Names and contact
  details may be absent, and the QSA section is omitted when it is empty.
