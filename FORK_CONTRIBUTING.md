# Contributing to `Tretboot/bloodshot` (Humans & AI Agents Welcome)

> **Upstream note:** This file governs contributions to the **`Tretboot/bloodshot`** fork.
> For upstream `anomalyco/bloodshot` bug reports and feature suggestions, strictly follow the
> upstream [`CONTRIBUTING.md`](CONTRIBUTING.md) (no unsolicited PRs, no patches/diffs in upstream issues).

## Humans and AI Agents Are Both Welcome

We actively welcome **pull requests, bug reports, benchmarks, assets, and code reviews** from
both **human contributors** and **AI coding/review agents**, provided they follow our quality
gates and our [`AI_POLICY.md`](AI_POLICY.md).

### Consent to AI-Assisted Processing & Implementation

By submitting an issue, pull request, review comment, or feature idea to `Tretboot/bloodshot`,
you acknowledge and agree that your contribution may be:

1. **Triaged, reviewed, and verified with AI-assisted tools/agents** alongside human oversight.
2. **Implemented, refactored, tested, or integrated with AI assistance** under the repository's
   open-source license.

### Quality Standards (Same Bar for Humans and AI)

Every PR to `Tretboot/bloodshot` must:

- Keep the repo **100 % pure Blood** (zero `.py` files or inline Python in `src/`, `tools/`, `scripts/`, `.github/workflows/`).
- Pass `./scripts/bloodshot static` and `./scripts/bloodshot lint --check` (0 advice, 0 warnings beyond upstream `unwired_export` cap).
- Pass `./scripts/bloodshot verify <film>` (`CLEAN`) and `./scripts/bloodshot qa --audio` (`PASS`) for film changes.
- Verify C23 changes cleanly under `clang -std=c23 -Wall -Wextra -Werror`.
- Include concrete verification output (and visual Contact-Sheet / Still proofs for film/shader work).
- Disclose AI assistance honestly in the PR description (tool/model + what was verified locally).
