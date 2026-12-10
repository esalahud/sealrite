# ADR-0001: Gated publishing to the public repository

- **Status:** Accepted
- **Date:** 2026-12-09
- **Deciders:** Esa Salahuddin

## Context

SealRite is developed in a private staging repository and published to a public one. Anything pushed to a public Git repository should be treated as permanent: history can be rewritten, but forks, caches and clones may already hold a copy. A leaked secret has to be rotated, and leaked text cannot be recalled.

The risks are:

- a credential or key committed by mistake;
- internal or non-public material published by mistake;
- a personal email address exposed in commit metadata.

No single control is reliable on its own. Local Git hooks can be skipped with `--no-verify`, and server-side scanning only recognises known secret formats.

## Decision

Publishing passes through layered, automated checks. Each layer has a known bypass, and a later layer covers it:

| Layer | Runs | Checks |
|---|---|---|
| Pre-commit hooks | Every commit | gitleaks secret scan, private-key detection, large files, merge markers |
| Release gate (`scripts/check-publish.sh`) | Every push, to both repositories | gitleaks over every commit being pushed; a term denylist over diffs, file names and commit messages; author and committer emails must be GitHub noreply addresses |
| `make publish` | Publishing to the public repository | Lists the exact commits and files going public, re-runs the gate, and requires a typed `yes` |
| GitHub secret scanning and push protection | At GitHub | Known secret formats, independent of the laptop |
| CI re-check (planned) | Every push | Re-runs the gate off the laptop, so skipped local hooks are caught |

The denylist is maintained outside this repository and passed to the gate through an environment variable. If it is missing, the gate fails closed and nothing is pushed.

## Consequences

- Every push takes a few extra seconds, and publishing needs a deliberate confirmation.
- Local hooks can still be bypassed. This is recorded as an open risk in the threat model until the CI re-check is in place.
- The gate's behaviour is tested with planted test values (a fake key, a blocked term, a non-noreply identity), and the outputs are kept as evidence.

## Alternatives considered

- **A single private repository:** no public showcase, which defeats the purpose of the project.
- **Manual review only:** depends on attention on the day; not repeatable or verifiable.
- **Server-side scanning only:** catches known secret formats, but not non-public text or identity details.
