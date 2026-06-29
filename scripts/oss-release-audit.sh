#!/usr/bin/env bash
set -euo pipefail

# Sparrow OSS release audit.
#
# This checks the current working tree / current commit for common public-release
# mistakes: tracked secrets, tracked runtime data, unsafe Docker context patterns,
# and sensitive-looking strings that need human review.
#
# It does NOT prove that the inherited Git history is safe to publish.
# For public release, prefer exporting the current tree into a fresh repo:
#
#   git archive --format=tar HEAD | tar -x -C /tmp/sparrow-public-export

section() {
  echo
  echo "== $1 =="
}

warn() {
  echo "WARN: $*"
}

ok() {
  echo "OK: $*"
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(git -C "${SCRIPT_DIR}/.." rev-parse --show-toplevel)"
cd "${REPO_ROOT}"

dangerous_file_regex='(^|/)(\.env|\.env\..*|.*\.pem|.*\.key|id_rsa.*|.*\.tar\.gz|.*\.sql|.*\.sqlite|.*\.sqlite3|.*\.db|\.DS_Store)$'
sensitive_string_regex='SPARROW_PASSWORD|password|passwd|secret|token|api[_-]?key|private|BEGIN (RSA|OPENSSH|PRIVATE) KEY|id_rsa|ssh-rsa|github_pat|ghp_|/Users/'

section "Sparrow OSS release audit"
echo "Repository: ${REPO_ROOT}"
echo "Branch:     $(git branch --show-current)"
echo "Commit:     $(git rev-parse --short HEAD)"

section "Working tree"
if [[ -n "$(git status --porcelain)" ]]; then
  git status --short
else
  ok "Working tree is clean"
fi

section "Tracked dangerous files"
tracked_dangerous_files="$(
  git ls-files \
    | grep -E "${dangerous_file_regex}" \
    | grep -vE '(^|/)\.env\.example$' \
    || true
)"

if [[ -n "${tracked_dangerous_files}" ]]; then
  echo "${tracked_dangerous_files}"
  warn "Dangerous-looking files are tracked.  Review/remove before public release."
else
  ok "No dangerous-looking tracked files found"
fi

section "Tracked data directory"
tracked_data="$(git ls-files data 2>/dev/null || true)"

if [[ -n "${tracked_data}" ]]; then
  echo "${tracked_data}"
  warn "Files under data/ are tracked.  Runtime data should not be in the OSS release."
else
  ok "No tracked files under data/"
fi

section "Ignored data directory check"
if [[ -d "data" ]]; then
  git status --ignored --short data | head -50 || true
  echo
  echo "If these lines begin with '!!', data/ is ignored as expected."
else
  ok "No local data/ directory present"
fi

section "Untracked dangerous files not ignored by Git"
untracked_dangerous_files="$(
  git ls-files --others --exclude-standard \
    | grep -E "${dangerous_file_regex}" \
    | grep -vE '(^|/)\.env\.example$' \
    || true
)"

if [[ -n "${untracked_dangerous_files}" ]]; then
  echo "${untracked_dangerous_files}"
  warn "These files are untracked and not ignored.  Add ignore rules or remove them."
else
  ok "No untracked dangerous-looking files outside Git ignore rules"
fi

section "Tracked sensitive-looking strings"
git --no-pager grep -nI -E "${sensitive_string_regex}" -- . \
  | grep -v '^scripts/oss-release-audit.sh:' \
  || true

echo
echo "Review the hits above manually."
echo "Expected/acceptable examples include:"
echo "  - .env.example placeholders such as SPARROW_PASSWORD=change-me"
echo "  - documentation warning users not to commit secrets"
echo "  - runtime code that reads secrets from environment variables"

section ".gitignore check"
if [[ -f ".gitignore" ]]; then
  if grep -Eq '(^|/)data/?$|^data/$|^data$' .gitignore; then
    ok "data/ appears to be ignored by .gitignore"
  else
    warn "data/ does not appear to be ignored by .gitignore"
  fi

  if grep -Eq '^\.env$|^\.env\.\*$|^\.env' .gitignore; then
    ok ".env files appear to be ignored by .gitignore"
  else
    warn ".env files do not appear to be ignored by .gitignore"
  fi
else
  warn ".gitignore is missing"
fi

section ".dockerignore check"
if [[ -f ".dockerignore" ]]; then
  ok ".dockerignore exists"

  if grep -Eq '(^|/)data/?$|^data/$|^data$' .dockerignore; then
    ok "data/ appears to be excluded from Docker build context"
  else
    warn "data/ does not appear to be excluded from Docker build context"
  fi

  if grep -Eq '^\.env$|^\.env\.\*$|^\.env' .dockerignore; then
    ok ".env files appear to be excluded from Docker build context"
  else
    warn ".env files do not appear to be excluded from Docker build context"
  fi

  if grep -Eq '^!\.env\.example$|^\.env\.example$' .dockerignore; then
    ok ".env.example is explicitly mentioned in .dockerignore"
  else
    echo "NOTE: .env.example may still be included depending on your .dockerignore patterns."
  fi
else
  warn ".dockerignore is missing.  Add one before public release."
fi

section "Docker Compose rendered config review"

if [[ ! -f ".env" ]]; then
  warn ".env not found; skipping Docker Compose render.  Run cp .env.example .env before build/run testing."
else
compose_cmd=()

if command -v docker-compose >/dev/null 2>&1; then
  compose_cmd=(docker-compose)
elif docker compose version >/dev/null 2>&1; then
  compose_cmd=(docker compose)
fi

if [[ "${#compose_cmd[@]}" -eq 0 ]]; then
  warn "Docker Compose not found; skipping compose render."
else
  rendered_compose="$(mktemp)"
  "${compose_cmd[@]}" config > "${rendered_compose}"

  sanitized_compose="$(mktemp)"
  REPO_ROOT="${REPO_ROOT}" perl -pe 's/\Q$ENV{REPO_ROOT}\E/<repo>/g' "${rendered_compose}" > "${sanitized_compose}"

  grep -nE "${sensitive_string_regex}" "${sanitized_compose}" || true

  rm -f "${rendered_compose}" "${sanitized_compose}"

  echo
  echo "Review the hits above manually."
  echo "A placeholder such as SPARROW_PASSWORD: change-me is acceptable."
  echo "A real password, private domain, local path, or private mount is not acceptable."
fi

fi

section "Fresh archive export check"
export_dir="$(mktemp -d)"
git archive --format=tar HEAD | tar -x -C "${export_dir}"

archive_dangerous_files="$(
  find "${export_dir}" -type f \
    -print \
    | sed "s#^${export_dir}/##" \
    | grep -E "${dangerous_file_regex}" \
    | grep -vE '(^|/)\.env\.example$' \
    || true
)"

if [[ -n "${archive_dangerous_files}" ]]; then
  echo "${archive_dangerous_files}"
  warn "Dangerous-looking files would be included in a git archive export."
else
  ok "git archive export does not include dangerous-looking files"
fi

if [[ -d "${export_dir}/data" ]]; then
  warn "data/ would be included in git archive export"
else
  ok "data/ is not included in git archive export"
fi

rm -rf "${export_dir}"

section "Summary"
echo "Audit complete."
echo
echo "Important:"
echo "  - Review all WARN lines."
echo "  - Review sensitive-looking string hits manually."
echo "  - This audits the current tree, not inherited private Git history."
echo "  - For public GitHub release, use a fresh exported repo/orphan initial commit."
