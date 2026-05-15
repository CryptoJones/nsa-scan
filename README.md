# nsa-scan

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

A small reproducible audit of NSA's public GitHub presence
([NationalSecurityAgency](https://github.com/NationalSecurityAgency) +
[nsacyber](https://github.com/nsacyber)) looking for recruiting hooks,
careers links, and other "come work for us" easter eggs embedded in the
agency's open-source projects.

This repo ships:

- `scan.sh` — a clone + grep pipeline that walks a curated subset of the two
  NSA GitHub orgs and reports every match for a set of recruitment-keyword
  patterns.
- `results/` — the output of the last scan (regenerated each run).
- Findings below.

The cloned NSA repositories themselves are gitignored — they live at NSA's
GitHub and `scan.sh` re-clones them on demand. This repo only carries the
scanner and the analysis.

---

## Quick start

```bash
./scan.sh           # clone all targeted repos + run every pattern
./scan.sh --scan    # rerun the scan without re-cloning
./scan.sh --clone   # clone only
```

After a run, `results/SUMMARY.md` is the top-level digest. Each pattern also
gets a flat file at `results/<label>.txt` with every match's file and line.

---

## Findings

### 🥇 The headline: Ghidra's README is recruiting

[`NationalSecurityAgency/ghidra/README.md`](https://github.com/NationalSecurityAgency/ghidra/blob/master/README.md)
— the README of the most-starred reverse-engineering tool on GitHub (68k
stars at scan time) — opens its "About" pitch with this:

> If you are a U.S. citizen interested in projects like this, to develop
> Ghidra and other cybersecurity tools for NSA to help protect our nation
> and its allies, consider applying for a
> **[career with us](https://www.intelligencecareers.gov/nsa)**.

It's not exactly hidden, but it's notable: every developer who pulls Ghidra
to dig into a binary is being soft-pitched on the NSA career page in the
first hundred lines they read. The link itself goes to NSA's official
recruitment portal at `intelligencecareers.gov/nsa`.

### 🥈 The Open Source @ NSA Jekyll banner

In
[`nationalsecurityagency.github.io/_config.yml`](https://github.com/NationalSecurityAgency/nationalsecurityagency.github.io/blob/main/_config.yml):

```yaml
notification_banner: false
notification_message: >-
  NSA is back at OSCON! Stop by our booth for info on ghidra,
  open source, and careers!
```

The banner is **disabled** (`notification_banner: false`), so the line
doesn't currently render on the live `code.nsa.gov` page — but the recruiting
copy is there, committed, ready to be flipped on the next time NSA is at
OSCON. Functionally an easter egg in the "you only see it if you look at
the source" sense.

### 🥉 Tech Transfer email + Cyber Threat Framework

The site's footer surfaces `tech_transfer@nsa.gov` as the public contact for
their Technology Transfer Program, and the `nsacyber.github.io` publication
list (`publications.md`) includes 200+ entries that are recruiting-adjacent
in tone — NSA-authored guidance documents pitched to the security community.
Not easter eggs in the strict sense, but they're how NSA cycles open-source
visitors back to .gov properties.

### What we didn't find

- **No hidden cryptography puzzles** in any of the small NSA repos (no
  unexplained base64 blobs, no ASCII-art messages, no suspicious magic
  numbers).
- **No `apply.nsa.gov` URLs or contact-recruiter forms** embedded in code
  comments.
- **No PGP keys** as recruiting bait (NSA has used these in the past on
  paper hiring materials but not, as far as we found, in GitHub code).
- **No coordinates** to physical drop-locations or anything else borderline
  silly.

The recruiting presence on NSA's GitHub turns out to be deliberate and
above-board: a flagship README points at the careers page, and the org's
landing site is set up to drop a banner during conference seasons. There
isn't a Cicada-3301-style puzzle hiding in `Ghidra/` waiting to be cracked.

### Repos scanned

`NationalSecurityAgency`: nationalsecurityagency.github.io, lemongraph,
enigma-simulator, emissary, qgis-latlontools-plugin, SIMP, fractalrabbit,
DCP (+ a targeted curl into ghidra's top-level docs).

`nsacyber`: nsacyber.github.io, GRASSMARLIN, goSecure,
Event-Forwarding-Guidance, Mitigating-Web-Shells.

Ghidra was not cloned in full (it's > 1 GB); we hit its README and a small
set of named docs directly via HTTPS.

---

## License

Apache License 2.0 — see [LICENSE](LICENSE).

The scanner code is mine; the targets of the scan (NSA's repositories) each
carry their own licenses. This repo redistributes none of that content; it
only describes how to reproduce the scan.

Proudly Made in Nebraska. Go Big Red! 🌽 https://xkcd.com/2347/
