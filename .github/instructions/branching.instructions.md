---
applyTo: "**"
---

# Branch and archive rules

- Branch names: `fix/<issue>`, `feat/<feature>`, or `test/<scope>`.
- Push every branch to `origin` immediately after creation.
- Verify upstream tracking before coding.
- Never use local-only work as the final branch state.
- Do not delete a branch until its commits are merged or explicitly archived.
- Archive completed branches under `archive/<original-name>`.
- Preserve annotated tags for branch tips when useful.
- Merged `main` work must not remain as an active open branch.
