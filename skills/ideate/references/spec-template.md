# Spec Document Template

Save to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` where `<slug>` is a lowercase-hyphenated short name derived from the feature title.

```markdown
# <Feature Name> Specification
**Feature ID:** <featureId> *(platform mode)* | *N/A — local only* *(local mode)*
**Date:** YYYY-MM-DD
**Status:** Draft | Reviewed | Approved
**Related features:** <comma-separated list of sibling feature IDs (platform mode) or spec paths (local mode) created in the same multi-feature session; leave blank for single-feature sessions>

## Business Requirements
[problem, users, scope — consolidated from the conversation]

## Technical Approach
[chosen approach with rationale, including key architecture decisions and trade-offs vs. alternatives considered]

## Acceptance Criteria
[consolidated list of testable conditions]
```
