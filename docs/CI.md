# CI for LubaUI

The [CI workflow](../.github/workflows/ci.yml) runs on pushes to `main`
and pull requests targeting `main`. Two Linux jobs run on every change.
**Classify changes** tests the path rules, isolated app trial and
accessibility release checks, then compares the Git trees.
**MCP catalog and package** runs the documentation and examples audit,
server tests and dependency audit.

The three Apple jobs can skip a documentation-only change. The
[allowlist](../Scripts/ci-scope.py) covers the project and package
READMEs, changelog, `llms.txt`, Markdown guides and DocC articles, and
documentation media in `assets/`. A mixed change, unfamiliar path,
empty comparison or missing revision runs the full suite. This includes
changes to test baselines, build scripts, manifests and CI itself.

For a push, the comparison spans the previous tip and the new tip.
For a pull request, it spans the target commit and the proposed merge.
Removing or renaming code into a documentation path still triggers Apple
checks. A new revision of a pull request can cancel the old run. Each
push to `main` keeps its own checks, so a later README update cannot
cancel pending verification of an earlier release commit.

## Verify the decision locally

Run these commands from the repository root. The last compares the
last commit with its parent. Replace the first SHA with the previous tip
to test a multi-commit push.

```bash
python3 Scripts/test-ci-scope.py
python3 Scripts/test-prepare-wirkraum-check.py
python3 Scripts/test-release-accessibility.py
python3 Scripts/ci-scope.py "$(git rev-parse HEAD^)" "$(git rev-parse HEAD)"
```

Only `docs_only=true` skips the SwiftPM, iOS library and Swift 6/public
API jobs. For full verification, use **Actions → CI → Run workflow** on
the desired branch and confirm the SHA before relying on the result.
See the [release procedure](ReleasePlan.md) for physical-device checks.
