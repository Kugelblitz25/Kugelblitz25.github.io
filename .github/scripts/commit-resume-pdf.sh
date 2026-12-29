#!/usr/bin/env bash
set -euo pipefail

if [[ "$GITHUB_REF" != refs/heads/* ]]; then
  echo "::error::PDF commits are only supported for branch refs."
  exit 1
fi

case "$RESUME_VARIANT:$PDF_PATH" in
  two-page:resume/resume.pdf|both:resume/resume.pdf)
    other_pdf=resume/resume_1pg.pdf
    ;;
  one-page:resume/resume_1pg.pdf|both:resume/resume_1pg.pdf)
    other_pdf=resume/resume.pdf
    ;;
  *)
    echo "::error::Resume selection does not match the PDF path."
    exit 1
    ;;
esac

check_revision() {
  local revision="$1"
  if ! git merge-base --is-ancestor "$EVENT_SHA" "$revision"; then
    echo "::error::The selected branch history changed; rerun the workflow."
    return 1
  fi
  local changed_paths
  changed_paths=$(git log --format= --name-only "$EVENT_SHA..$revision")
  while IFS= read -r changed_path; do
    [[ -z "$changed_path" ]] && continue
    # The other independently approved PDF may advance the branch during this run.
    if [[ "$RESUME_VARIANT" != both || "$changed_path" != "$other_pdf" ]]; then
      echo "::error::The selected branch changed after dispatch; rerun the workflow."
      return 1
    fi
  done <<< "$changed_paths"
}

git fetch origin "$GITHUB_REF"
check_revision HEAD
check_revision FETCH_HEAD
test -s "$PDF_PATH"
git add -- "$PDF_PATH"
if git diff --cached --quiet; then
  echo "Generated PDF matches the tracked file; no commit is needed."
  exit 0
fi

if [[ "$(git diff --cached --name-only)" != "$PDF_PATH" ]]; then
  echo "::error::Refusing to commit paths other than $PDF_PATH."
  exit 1
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git commit -m "Update $PDF_PATH"
git rebase FETCH_HEAD
if ! git push origin "HEAD:$GITHUB_REF"; then
  # Retry once if the other PDF job won the non-force push race.
  git fetch origin "$GITHUB_REF"
  check_revision FETCH_HEAD
  git rebase FETCH_HEAD
  git push origin "HEAD:$GITHUB_REF"
fi
