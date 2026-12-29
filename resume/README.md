# Resume PDF workflow

The **Build Resume PDF** workflow has a **resume_variant** dropdown:

| Choice | Source | PDF and artifact |
|---|---|---|
| `two-page` | `resume/resume.tex` | `resume/resume.pdf` as `resume-two-page-pdf` |
| `one-page` | `resume/resume_1pg.tex` | `resume/resume_1pg.pdf` as `resume-one-page-pdf` |
| `both` | Both sources above | Both PDFs, each in its corresponding artifact above |

It compiles the selected source(s) and uploads each generated PDF as a separate seven-day Actions artifact. The workflow must first be present on the default branch for manual dispatch to be available; then run it from the Actions tab on the branch you want to build.

Leave **commit_pdf** unchecked for an artifact-only run. Check it to enable independent PDF commit jobs after the build and artifact uploads. Review each artifact before approving its job: `resume-two-page-commit` controls only `resume/resume.pdf`, and `resume-one-page-commit` controls only `resume/resume_1pg.pdf`. With `both`, approve or reject each environment job separately; rejecting or skipping one does not prevent the other from running. A single selection runs only its matching gate. GitHub Environment review is per-job approval/rejection, not a PDF selection form.

Each approved job creates a separate PDF-only commit, or skips an unchanged PDF. Both jobs depend only on the build, not each other. They use normal non-force pushes and safely rebase over the other PDF job's commit, retrying a push race once. Any intervening changes outside that other PDF (or any branch-history rewrite) require a new workflow run.

## Required repository setup

The workflow file cannot create environment protection rules. Before using the commit option:

1. In **Settings > Environments**, create `resume-one-page-commit` and `resume-two-page-commit`.
2. Add at least one **Required reviewer** to each environment. Without these configured protection rules, the commit jobs will not pause for approval. The old `resume-pdf-commit` environment is no longer used. Restrict allowed deployment branches if appropriate.
3. Ensure **Actions > General > Workflow permissions** permits the commit job's `contents: write` permission. Branch protection or rulesets must also allow the repository's `GITHUB_TOKEN` to push to the selected branch; otherwise the push will be rejected.

The workflow serializes runs per selected ref, builds from the dispatch SHA, and only attempts direct commits on branch refs. It does not create a pull request.
