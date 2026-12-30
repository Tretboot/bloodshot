# AI Collaboration & Transparency Policy (`Tretboot/bloodshot`)

1. **Open to AI-assisted contributions & reviews:** PRs, issues, and reviews created or assisted by
   AI agents are welcome as long as a responsible contributor stands behind the submission and
   all automated CI gates (`static`, `lint --check`, `verify`, `qa`) pass.
2. **AI processing consent:** Maintainers actively use AI agents to triage issues, review PRs,
   write tests, and implement fixes/features in this repository. Submitting feedback or code
   implies consent to AI-assisted processing and implementation under the repository license.
3. **Evidence over prose:** Review comments and PR summaries should cite exact `file:line`
   locations, reproducible commands, and measured numbers rather than generic praise.
4. **No unverified drive-by slop:** PRs that fail basic compile/lint gates, dump untested code,
   or include unattributed copyrighted assets will be closed without review.
5. **Respect upstream boundaries:** Never forward AI-generated patches or diffs to upstream
   `anomalyco/bloodshot` issues (upstream writes its own fixes from scratch).
