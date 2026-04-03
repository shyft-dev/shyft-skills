# Full Ideation Flow Simulation — Dark Mode Toggle

## User Request

> "I want to add a dark mode toggle to our settings page so users can switch between light and dark themes."

---

## Prerequisites Check (Internal)

```
which shyft               → /usr/local/bin/shyft           ✓
.shyft/config.json         → exists, productId: prod-xyz    ✓
shyft status --json        → authenticated: true            ✓
```

All prerequisites pass. Proceeding with ideation.

---

## Agent Message 1 — Announcement + First Question

**Agent:**

I'm using the shyft:ideate skill to refine this idea into requirements.

Great idea — let's flesh this out before we touch any code. I'll walk through a few questions to nail down the business requirements first, one at a time.

**Problem:** What specific problem does the lack of dark mode solve for your users? For example:

- (A) Users experience eye strain when using the app in low-light environments
- (B) Users have explicitly requested dark mode as a feature
- (C) The app looks outdated compared to competitors that offer dark mode
- (D) Some combination of the above — please describe

---

## Simulated User Answer 1

> "A and B — we've gotten a lot of user feedback requesting it, and several users have mentioned eye strain at night."

---

## Agent Message 2 — User Question

**Agent:**

Got it — eye strain in low-light conditions plus direct user demand. That's a strong motivation.

**Users:** Who is the primary user for this feature?

- (A) All users of the application equally
- (B) Power users / heavy daily users who spend extended time in the app
- (C) Users on specific platforms (e.g., mobile-only or desktop-only)
- (D) Other — please describe

---

## Simulated User Answer 2

> "A — all users, but especially B as well. Our power users spend hours in the app and they're the ones complaining most."

---

## Agent Message 3 — Success Criteria Question

**Agent:**

Clear — all users benefit, with power users being the most impacted group.

**Success Criteria:** How will you know this feature is successful? Pick what matters most:

- (A) Reduction in user complaints about eye strain or theme requests
- (B) Adoption rate — a target percentage of users enabling dark mode within X weeks
- (C) Improved session duration or engagement metrics in low-light hours
- (D) Simply having the capability available (table stakes feature)
- (E) Some combination — please describe

---

## Simulated User Answer 3

> "B and D — we want at least 30% of active users to try dark mode within the first month, and it's also just a table-stakes feature we need to have."

---

## Agent Message 4 — Constraints Question

**Agent:**

Good targets — 30% adoption in the first month, plus closing a gap in expected functionality.

**Constraints:** Are there any constraints I should know about?

- (A) Timeline constraint — needs to ship by a specific date
- (B) Must work across all supported browsers / platforms
- (C) Must respect OS-level dark mode preferences
- (D) Must not require changes to our existing component library
- (E) Other constraints — please describe

---

## Simulated User Answer 4

> "B and C — it needs to work across all our supported browsers (Chrome, Firefox, Safari, Edge) and it should respect the user's OS-level preference as the default, but let them override it."

---

## Agent Message 5 — Acceptance Criteria Question

**Agent:**

Understood — cross-browser support and OS preference detection with manual override.

**Acceptance Criteria:** What conditions must be true for this feature to be considered complete? Here are some candidates — tell me which apply and add any I'm missing:

- (A) A toggle exists on the settings page that switches between light and dark themes
- (B) The user's theme preference persists across sessions
- (C) The app defaults to the OS-level theme preference on first visit
- (D) The toggle takes effect immediately without a page reload
- (E) All existing UI components render correctly in both themes
- (F) The theme preference syncs across devices if the user is logged in
- (G) Other — please describe

---

## Simulated User Answer 5

> "A through E are all required. F would be nice but is not needed for the initial release."

---

## Agent Message 6 — Business Requirements Summary

**Agent:**

Here's a summary of the business requirements. Please review and let me know if anything needs revision.

### Business Requirements Summary

**Problem:**
Users experience eye strain when using the application in low-light environments. Multiple users have explicitly requested a dark mode feature. This is a common expectation in modern applications and its absence makes the product feel incomplete.

**Primary Users:**
All application users, with power users (who spend extended hours in the app daily) being the most impacted audience.

**Success Criteria:**
- At least 30% of active users try dark mode within the first month of release
- The feature closes a "table stakes" gap — users expect modern apps to offer theme control

**Constraints:**
- Must work across all supported browsers: Chrome, Firefox, Safari, and Edge
- Must detect and respect the user's OS-level dark/light mode preference as the initial default
- Users must be able to override the OS default with a manual toggle

**Acceptance Criteria:**
1. A visible toggle on the settings page allows switching between light and dark themes
2. The user's theme preference persists across sessions (e.g., via localStorage or user profile)
3. On first visit (no saved preference), the app defaults to the user's OS-level theme setting
4. Toggling the theme takes effect immediately — no page reload required
5. All existing UI components render correctly in both light and dark themes with no visual regressions

Does this accurately capture the business requirements? Any changes or additions?

---

## Simulated User Answer 6

> "Yes, that looks great. Let's proceed."

---

## Agent Message 7 — Transition to Technical Analysis

**Agent:**

Business requirements confirmed. Now let's explore the technical approach.

Let me explore the codebase to understand the current architecture relevant to theming and the settings page.

*[Simulated codebase exploration: The agent examines the project structure, identifies a React-based SPA with a component library, a settings page at `src/pages/Settings.tsx`, CSS modules for styling, and no existing theme infrastructure.]*

Based on my exploration, here's what I found:
- **Framework:** React with TypeScript
- **Styling:** CSS modules, no CSS custom properties (variables) currently in use
- **Settings page:** `src/pages/Settings.tsx` — a straightforward form-based page
- **State management:** React Context used for auth and user preferences
- **No existing theme system** — colors are hardcoded in CSS modules

Would you like an architecture diagram showing the affected components and how they relate to this feature?

---

## Simulated User Answer 7

> "Yes, that would be helpful."

---

## Agent Message 8 — Architecture Diagram + Approaches

**Agent:**

Here's how the feature fits into the current architecture:

```mermaid
graph TD
    A[App Root] --> B[ThemeProvider - NEW]
    B --> C[Settings Page]
    B --> D[All Other Pages]
    C --> E[ThemeToggle Component - NEW]
    B --> F[Theme Context - NEW]
    F --> G[CSS Custom Properties]
    G --> H[Existing Components]
    E --> F
    I[OS prefers-color-scheme] --> F
    J[localStorage] --> F
```

Now, here are **3 approaches** for implementing dark mode. I'll lead with my recommendation.

### Approach 1: CSS Custom Properties + React Context (Recommended)

- **How:** Define all colors as CSS custom properties (variables) on `:root`. Create a `ThemeProvider` context that toggles a `data-theme` attribute on the document root. CSS rules swap variable values based on the attribute.
- **Affected components:** All CSS modules (variable extraction), `App.tsx` (provider wrapper), `Settings.tsx` (toggle UI)
- **Data model changes:** None — preference stored in `localStorage`
- **API changes:** None for initial release (no cross-device sync)
- **New dependencies:** None
- **Risks:** Requires auditing all CSS modules to replace hardcoded colors. Mitigation: can be done incrementally; unstyled components fall back gracefully.
- **Pros:** Zero runtime cost, works with SSR, browser-native, simple mental model
- **Cons:** Upfront effort to extract all color values

### Approach 2: CSS-in-JS Theme Object (e.g., styled-components or Emotion)

- **How:** Introduce a CSS-in-JS library with a theme object that provides color tokens. Components consume theme via props.
- **Affected components:** Every styled component needs migration
- **New dependencies:** `styled-components` or `@emotion/react`
- **Risks:** Major migration effort; fundamentally changes the styling approach; large bundle size increase.
- **Pros:** Type-safe theme tokens, easy to extend
- **Cons:** Requires rewriting all existing CSS modules; significant scope increase; new dependency

### Approach 3: Dual Stylesheet Swap

- **How:** Maintain two complete CSS files (`light.css`, `dark.css`). Swap the active stylesheet link on toggle.
- **Affected components:** Minimal code changes — just the swap logic and toggle UI
- **New dependencies:** None
- **Risks:** Style drift between the two files over time; flash of unstyled content on swap; doubles CSS maintenance burden.
- **Pros:** Simplest code change; no refactoring of existing styles
- **Cons:** Maintenance nightmare; FOUC on toggle; easy for themes to diverge

**My recommendation is Approach 1** — CSS custom properties provide the best balance of maintainability, performance, and incremental adoption. Which approach would you like to go with?

---

## Simulated User Answer 8

> "Approach 1 sounds right. Let's go with CSS custom properties and React Context."

---

## Agent Message 9 — Technical Requirements Summary

**Agent:**

Great choice. Here's the technical requirements summary for the chosen approach.

### Technical Requirements Summary

**Architecture:**
- New `ThemeProvider` component wrapping the app root, managing theme state via React Context
- New `ThemeToggle` component on the settings page (a switch/toggle control)
- New `ThemeContext` providing `theme` value and `setTheme` function to all descendants
- `data-theme="light|dark"` attribute set on `<html>` element to drive CSS variable swaps

**Data Model:**
- No database schema changes for initial release
- Theme preference stored in `localStorage` under a `theme-preference` key
- Three possible values: `"light"`, `"dark"`, `"system"` (default)

**API Surface:**
- No new API endpoints for initial release
- Future consideration: `PATCH /api/user/preferences` for cross-device sync

**Dependencies:**
- No new libraries required
- Uses native `window.matchMedia('(prefers-color-scheme: dark)')` for OS detection

**Security:**
- No auth changes
- `localStorage` value must be validated (only accept `"light"`, `"dark"`, `"system"`) to prevent injection via devtools
- No sensitive data involved

**Testing Strategy:**
- Unit tests for `ThemeProvider` context logic (default resolution, toggle, persistence)
- Unit tests for `ThemeToggle` component (renders, fires toggle)
- Integration test: toggling updates `data-theme` attribute and CSS variables apply
- Integration test: OS preference detection sets correct default
- Visual regression tests (or manual QA checklist) for all major components in both themes
- Cross-browser smoke test in Chrome, Firefox, Safari, Edge

Does this technical summary look accurate and complete?

---

## Simulated User Answer 9

> "Yes, that covers everything. Looks good."

---

## API Sync (Simulated)

```bash
shyft features create --product prod-xyz --title "Dark Mode Toggle" --intent "Add a dark mode toggle to the settings page allowing users to switch between light and dark themes, with OS preference detection and cross-browser support" --json
# → { "id": "feat-abc123", "title": "Dark Mode Toggle", "status": "ideation" }

shyft context set --feature feat-abc123
# → { "featureId": "feat-abc123" }
```

---

## Spec Document Written

File: `.shyft/specs/2026-04-02-dark-mode-toggle-spec.md`

```markdown
# Dark Mode Toggle Specification
**Feature ID:** feat-abc123
**Date:** 2026-04-02
**Status:** Draft

## Business Requirements

### Problem
Users experience eye strain when using the application in low-light environments. Multiple users have explicitly requested a dark mode feature through feedback channels. The absence of theme control makes the product feel incomplete relative to modern application standards.

### Primary Users
All application users benefit, with power users (who spend extended daily hours in the app) being the most impacted group.

### Success Criteria
- At least 30% of active users try dark mode within the first month of release
- Closes a "table stakes" gap — theme control is an expected feature in modern applications

### Constraints
- Must work across all supported browsers: Chrome, Firefox, Safari, Edge
- Must detect and respect the OS-level dark/light mode preference as the initial default
- Users must be able to override the OS preference via a manual toggle

## Acceptance Criteria
1. A visible toggle on the settings page allows switching between light and dark themes
2. The user's theme preference persists across browser sessions
3. On first visit with no saved preference, the app defaults to the OS-level theme setting
4. Toggling the theme takes effect immediately without a page reload
5. All existing UI components render correctly in both light and dark themes with no visual regressions

## Technical Approach

### Architecture
- New `ThemeProvider` component wrapping the app root, managing theme state via React Context
- New `ThemeToggle` component added to the settings page
- New `ThemeContext` providing `theme` value and `setTheme` function to descendant components
- `data-theme="light|dark"` attribute set on the `<html>` element to drive CSS variable resolution

### Data Model
- No database schema changes for initial release
- Theme preference stored in `localStorage` under a `theme-preference` key
- Three values: `"light"`, `"dark"`, `"system"` (default)

### API Surface
- No new API endpoints for initial release
- Future consideration: `PATCH /api/user/preferences` for cross-device sync

### Dependencies
- No new libraries
- Uses native `window.matchMedia('(prefers-color-scheme: dark)')` for OS preference detection

### Security
- No auth changes required
- `localStorage` value validated to only accept `"light"`, `"dark"`, or `"system"`
- No sensitive data involved

### Testing Strategy
- Unit tests for `ThemeProvider` context logic (default resolution, toggle, persistence)
- Unit tests for `ThemeToggle` component (renders correctly, fires toggle callback)
- Integration test: toggling updates `data-theme` attribute and CSS variables apply correctly
- Integration test: OS preference detection sets correct initial theme
- Visual regression tests or manual QA checklist for all major components in both themes
- Cross-browser smoke test across Chrome, Firefox, Safari, and Edge

## Architecture Decision
**Chosen approach:** CSS Custom Properties + React Context

**Rationale:** This approach provides zero-runtime-cost theme switching using browser-native CSS custom properties, requires no new dependencies, and can be adopted incrementally across existing CSS modules. It avoids the migration overhead of CSS-in-JS solutions (Approach 2) and the maintenance burden of dual stylesheets (Approach 3). The combination of a React Context provider with a `data-theme` attribute on the document root gives a clean separation between theme state management and visual styling.

**Alternatives considered:**
- CSS-in-JS theme object: Rejected due to requiring full migration of existing CSS modules and introducing a new dependency
- Dual stylesheet swap: Rejected due to maintenance burden, risk of style drift, and flash of unstyled content
```

---

## Spec Review Loop — Iteration 1

*[Simulated: spec-reviewer subagent is dispatched to review the spec document]*

### Spec Review — Dark Mode Toggle

**Business Requirements: PASS**
- Problem, users, success criteria, and constraints are clearly defined and specific.

**Acceptance Criteria: FAIL**
- Criterion 2 says "persists across browser sessions" but does not specify the mechanism or what happens when localStorage is cleared. Suggested fix: Add a note that clearing browser data resets to system default.
- Missing criterion for the `"system"` option behavior: what happens when OS preference changes while the app is open? Should it live-update?

**Technical Approach: PASS**
- Approach is clearly justified with alternatives documented and trade-offs explained.

**Scope: PASS**
- Scope is well-defined. Cross-device sync is explicitly deferred to a future release.

**Security: PASS**
- Input validation on localStorage value is addressed. No sensitive data concerns.

**Missing Elements: FAIL**
- No mention of what happens during the transition/animation when toggling themes. Should there be a smooth transition or instant swap?
- No mention of accessibility considerations (e.g., ensuring contrast ratios meet WCAG AA in both themes).
- No mention of how existing hardcoded colors will be inventoried and migrated to CSS variables.

**Overall: FAIL** — Two categories have specific gaps that should be addressed.

---

## Spec Revision

The agent revises the spec to address the review findings:

**Changes made:**
1. Added acceptance criterion 6: "When set to 'system', the theme live-updates if the OS preference changes while the app is open"
2. Added acceptance criterion 7: "Both themes meet WCAG AA contrast ratio requirements (4.5:1 for normal text, 3:1 for large text)"
3. Added a note to criterion 2: "If browser storage is cleared, the preference resets to 'system' (OS default)"
4. Added to Technical Approach: "Theme transitions use a CSS transition on `background-color` and `color` properties (200ms ease) for a smooth visual switch"
5. Added to Technical Approach: "A color audit of all existing CSS modules will be performed to inventory hardcoded color values and map them to CSS custom properties"

---

## Spec Review Loop — Iteration 2

*[Simulated: spec-reviewer subagent re-reviews the revised spec]*

### Spec Review — Dark Mode Toggle (Iteration 2)

**Business Requirements: PASS**
**Acceptance Criteria: PASS** — All criteria are now testable and edge cases addressed.
**Technical Approach: PASS** — Transition behavior and migration strategy documented.
**Scope: PASS**
**Security: PASS**
**Missing Elements: PASS** — Accessibility and migration planning addressed.

**Overall: PASS**

---

## Agent Message 10 — Present Spec for User Approval

**Agent:**

The spec has been reviewed by the spec reviewer and all checks pass. Here's the final spec for your approval:

*[Presents the revised spec document with all the additions listed above]*

The key additions from the review process were:
- Live-updating theme when OS preference changes (for "system" mode)
- WCAG AA contrast ratio requirements for both themes
- Graceful fallback when browser storage is cleared
- Smooth CSS transition on theme toggle (200ms ease)
- Color audit step for migrating existing hardcoded values to CSS variables

Do you approve this spec?

---

## Simulated User Answer 10

> "Approved. Looks thorough."

---

## Agent Message 11 — Post-Approval (CRITICAL STEP)

**Agent:**

Spec approved. Feature created in Shyft.

**Would you like to start building this feature now?**

- If yes, I'll invoke `/shyft:build` to begin implementation
- If no, you can run `/shyft:build` whenever you're ready

---

## Simulated User Answer 11 — Option A (Yes)

> "Yes, let's start building."

**Agent response:** *Invokes `/shyft:build` skill to begin implementation.*

## Simulated User Answer 11 — Option B (No)

> "Not right now, I'll get to it later."

**Agent response:** No problem. When you're ready, just run `/shyft:build` to start implementation. The spec and feature context are saved and ready to go.

---

## Flow Summary

| Step | Skill Phase | What Happened |
|------|-------------|---------------|
| 1 | Prerequisites | Verified shyft CLI, config, and auth |
| 2 | Stage 1: Business Reqs | Asked 5 questions one at a time (Problem, Users, Success, Constraints, Acceptance) |
| 3 | Stage 1: Confirmation | Presented summary, user confirmed |
| 4 | Stage 2: Technical Analysis | Explored codebase, offered architecture diagram, presented 3 approaches |
| 5 | Stage 2: Approach Selection | User chose Approach 1 (CSS Custom Properties + React Context) |
| 6 | Stage 2: Tech Summary | Presented structured technical summary, user confirmed |
| 7 | API Sync | Created feature in Shyft, set context |
| 8 | Spec Document | Wrote spec to `.shyft/specs/2026-04-02-dark-mode-toggle-spec.md` |
| 9 | Spec Review Loop | Iteration 1: FAIL (missing edge cases, accessibility). Revised spec. Iteration 2: PASS |
| 10 | User Approval | Presented reviewed spec, user approved |
| 11 | Post-Approval Gate | Said "Spec approved. Feature created in Shyft." Then asked "Would you like to start building this feature now?" |
| 12 | Handoff | If yes: invoke `/shyft:build`. If no: tell user to run `/shyft:build` when ready. |

### Key Skill Behaviors Demonstrated

1. **One question per message** — never bundled multiple questions
2. **Multiple choice preferred** — offered lettered options for each question
3. **No technical discussion during Stage 1** — purely business-focused
4. **Seamless transition to Stage 2** — announced "Business requirements confirmed" then moved to technical analysis
5. **Architecture diagram offered** — per ideate-technical skill instructions
6. **2-3 approaches with trade-offs** — led with recommendation
7. **Spec document produced** — in the correct format and file path
8. **Spec review loop** — dispatched spec-reviewer subagent, addressed failures, re-reviewed until pass
9. **Hard gate enforced** — did not proceed until spec was user-approved
10. **Post-approval message** — exact wording "Spec approved. Feature created in Shyft." followed by the build prompt
11. **Build handoff** — asked user if they want to start building; if yes, invokes `/shyft:build`; if no, tells them to run it when ready
