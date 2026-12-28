# Resume PDF workflow

The **Build Resume PDF** workflow has a **resume_variant** dropdown:

| Choice | Source | PDF and artifact |
|---|---|---|
| `two-page` | `resume/resume.tex` | `resume/resume.pdf` as `resume-two-page-pdf` |
| `one-page` | `resume/resume_1pg.tex` | `resume/resume_1pg.pdf` as `resume-one-page-pdf` |

It compiles only the selected source and uploads only its generated PDF as a seven-day Actions artifact. The workflow must first be present on the default branch for manual dispatch to be available; then run it from the Actions tab on the branch you want to build.

Leave **commit_pdf** unchecked for an artifact-only run. To request a commit of the selected variant, check it; after the build and artifact upload, the `resume-pdf-commit` environment pauses the commit job for its required reviewer approval. Approval is the final confirmation. The job updates only the matching tracked PDF, skips an unchanged PDF, refuses to commit if the branch moved since dispatch, and uses a normal non-force push.

## Required repository setup

The workflow file cannot create environment protection rules. Before using the commit option:

1. In **Settings > Environments**, create an environment named `resume-pdf-commit`.
2. Add at least one **Required reviewer** to that environment. Without this protection rule, the commit job will not pause for approval. Restrict allowed deployment branches if appropriate.
3. Ensure **Actions > General > Workflow permissions** permits the commit job's `contents: write` permission. Branch protection or rulesets must also allow the repository's `GITHUB_TOKEN` to push to the selected branch; otherwise the push will be rejected.

The workflow serializes runs per selected ref, builds from the dispatch SHA, and only attempts direct commits on branch refs. It does not create a pull request.
