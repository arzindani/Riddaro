---
applyTo: "**"
---

# Branch and archive rules

- Every development branch must be linked to an issue:
  `fix/<issue>-<short-name>`, `feat/<issue>-<short-name>`,
  `test/<issue>-<short-name>`, or `docs/<issue>-<short-name>`.
- Read the issue first and use its number in the branch name.
- Create or confirm an issue before starting untracked work.
- Create implementation branches through the issue's GitHub Development/linked-branch feature.
- Set the linked issue's planning status to In progress while implementation is active.
- Include `Closes #<issue>` in the PR description and keep issue status visible.
- Push every branch to `origin` immediately after creation.
- Verify upstream tracking before coding.
- After validation passes, create and submit the PR for manual review.
- Do not automatically approve, merge, or close PRs.
- Monitor PR checks and repair script/CI failures in follow-up commits.
- Never use local-only work as the final branch state.
- Never create arbitrary branch names for issue work.
- Do not delete a branch until its commits are merged or explicitly archived.
- Archive completed branches under `archive/<original-name>`.
- Preserve annotated tags for branch tips when useful.
- Merged `main` work must not remain as an active open branch.
