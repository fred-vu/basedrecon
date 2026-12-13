# Username Recon (`individual/username`)

Searches for a username across 74 social networks and online platforms,
lists the profile URLs where it appears, and offers interactive (`y/N`)
pivoting to `Github` when a GitHub profile is detected.

- **Source:** `lib/based_recon/modules/individual/username_finder.rb`
  (`UsernameFinder`)

## Purpose

Find out where a username is registered. The module requests the profile
page for the username on each site—following up to 4 redirects—and reports
the sites that respond with a valid profile page rather than an error or
"not found" response.

## Inputs

| Input | Format |
| --- | --- |
| `TARGET` | A username, for example `iblamemateus` (leading `@` is stripped automatically) |

In the console the expected input is shown as `target username`. No other
input is needed.

## How to run

- **Visual HUD menu:** launch `ruby bin/basedrecon` and pick
  **Username Recon**.
- **Console:** launch `ruby bin/basedrecon --console`, then:

```text
basedrecon > use individual/username
basedrecon (individual/username) > set target iblamemateus
basedrecon (individual/username) > run
[*] Searching for 'iblamemateus' in 74 sites...

[+] Reddit         : [https://www.reddit.com/user/iblamemateus/](https://www.reddit.com/user/iblamemateus/)
[+] GitHub         : [https://github.com/iblamemateus](https://github.com/iblamemateus)
[+] Spotify        : [https://open.spotify.com/user/iblamemateus](https://open.spotify.com/user/iblamemateus)
[+] Instagram      : [https://www.instagram.com/iblamemateus](https://www.instagram.com/iblamemateus)

[*] Search completed! Found 4 profiles.
[>] GitHub profile detected ([https://github.com/iblamemateus](https://github.com/iblamemateus)). Pivot to Github module for iblamemateus? [y/N]: y

[*] Pivoting to Github for: iblamemateus

[*] Gathering GitHub OSINT intelligence for: iblamemateus

[1/6] - PROFILE & IDENTITY
[+] Login / ID   : iblamemateus (336999508)
[+] Name         : Mateus Vasconcelos
[+] Bio          : backend & software engineering enthusiast with a curiosity for offensive security.
[+] Company      : N/A
[+] Location     : Santa Catarina, Brazil
[+] Public Email : Not public
[+] Blog / URL   : N/A
[+] Followers    : 2 | Following: 3 | Public Repos: 2
[+] Created / Upd: 2026-10-02T15:31:09Z -> 2026-12-11T02:45:36Z
[*] Profile URL  : [https://github.com/iblamemateus](https://github.com/iblamemateus)

[2/6] - PUBLIC ORGANIZATIONS
[-] No public organizations found.

[3/6] - TOP PUBLIC REPOSITORIES
[+] Top Languages: Ruby (1), HTML (1)
- iblamemateus/basedrecon (Ruby | ★18)
    [https://github.com/iblamemateus/basedrecon](https://github.com/iblamemateus/basedrecon)
- iblamemateus/Noto (HTML | ★2)
    [https://github.com/iblamemateus/Noto](https://github.com/iblamemateus/Noto)

[4/6] - PUBLIC GISTS
[-] No public gists found.

[5/6] - PUBLIC SSH KEYS
[-] No public SSH keys exposed.

[6/6] - COMMIT & EVENT EMAILS
[-] No non-noreply emails found in recent public events.
```