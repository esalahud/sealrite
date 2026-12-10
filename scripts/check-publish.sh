#!/usr/bin/env bash
# © 2026 Esa Salahuddin. All rights reserved. See LICENSE.md.
# Release gate: blocks a push if any commit being pushed contains a secret,
# a denylisted term, or an author/committer email that is not a GitHub noreply address.
set -euo pipefail

deny="${SEALRITE_DENYLIST:-}"
if [[ -z "$deny" || ! -f "$deny" ]]; then
  echo "release-gate: SEALRITE_DENYLIST not set or file missing. Refusing to push." >&2
  exit 1
fi

# Commit range: argument, else the range pre-commit gives us, else full history.
range="${1:-}"
if [[ -z "$range" ]]; then
  from="${PRE_COMMIT_FROM_REF:-}"; to="${PRE_COMMIT_TO_REF:-HEAD}"
  if [[ -n "$from" ]] && git cat-file -e "${from}^{commit}" 2>/dev/null; then
    range="${from}..${to}"
  else
    range="$to"            # new branch or first push: check all history
  fi
fi
echo "release-gate: checking ${range}"
fail=0

# 1) Secrets in every commit of the range
if ! gitleaks git --redact --no-banner --log-opts="${range}" .; then
  echo "BLOCK: gitleaks found a secret." >&2; fail=1
fi

# 2) Denylisted terms in diffs, file names and commit messages
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
git log -p --format='%B' "${range}" > "$tmp"
git log --name-only --format= "${range}" >> "$tmp"
while IFS= read -r line; do
  [[ -z "$line" || "$line" == \#* ]] && continue
  level="${line%% *}"; term="${line#* }"
  if grep -qiF -- "$term" "$tmp"; then
    if [[ "$level" == "BLOCK" ]]; then
      echo "BLOCK: denylisted term found: ${term}" >&2; fail=1
    else
      echo "WARN:  review wording: ${term}" >&2
    fi
  fi
done < "$deny"

# 3) Only GitHub noreply identities
bad="$(git log --format='%ae%n%ce' "${range}" | sort -u | grep -v '@users.noreply.github.com$' || true)"
if [[ -n "$bad" ]]; then
  echo "BLOCK: commits use a non-noreply email:" >&2; echo "$bad" >&2; fail=1
fi

if [[ $fail -ne 0 ]]; then echo "release-gate: FAILED" >&2; exit 1; fi
echo "release-gate: passed"
