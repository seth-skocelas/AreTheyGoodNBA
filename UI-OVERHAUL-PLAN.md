# AreTheyGoodNBA — UI Overhaul Plan

Goal: overhaul the UI while preserving **all current functionality** (league/season selection,
team/player selection, the Yes/No/Inconclusive model verdict, season-vs-career and
regular/postseason segments, player & team stats screens, the player-compare loop, CSV export
hook, App Info screen).

## Current-state audit (what we're working with)

- **Architecture:** UIKit + one `Main.storyboard` (9 scenes, 9 VCs). No table views; the whole
  app is `UIPickerView`-driven. Navigation is a chain of full-screen modal presentations with
  `dismiss(animated:)` back-buttons.
- **Flow:** `MainVC` (league + season pickers) → `SelectVC` (team + player pickers) →
  `PlayerModelVC` / `TeamModelVC` (verdict: Yes / No / ¯\\\_(ツ)_/¯ + 3 model lines) →
  `PlayerStatsVC` / `TeamStatsVC` (~20 labels in stack views) → compare loop back through
  `MainVC` → `ComparePlayerModelVC` / `ComparePlayerStatsVC`.
- **Styling:** hardcoded dark theme — white text, black surfaces, one blue accent
  (0, 122, 255), HelveticaNeue 14 pt labels. No dark/light adaptation, no systematic Dynamic
  Type. Storyboard `appearance="dark"` with hardcoded sRGB colors.
- **Feedback states:** `LoadingOverlay` = 80×80 black box + white spinner; errors are bare
  `UIAlertController`s.
- **Branding:** legacy icon set (iOS 7-era slots), plain launch screen.
- **Dependencies:** Alamofire 4.5 (2017), SVGKit 2.x (team logos). Neither is UI-critical.
- **Build config:** `IPHONEOS_DEPLOYMENT_TARGET` is inconsistent (11.0 in one configuration,
  17.6 in the other). Classic `project.pbxproj` — **no** Xcode 16 synchronized root group, so
  every new file must be registered in `project.pbxproj` (PBXBuildFile + PBXFileReference +
  group + Sources phase).

## Options

### Option A — Modernize in place (UIKit + storyboard)
Keep the storyboard architecture and every flow exactly as-is; introduce a design system,
rebuild each screen's layout, replace pickers with modern controls, adaptive colors, modern
loading/error states, new icon and launch screen.

- **Effort:** ~3–4 working sessions, shippable part-by-part.
- **Risk:** low — outlets/seugues stay; each screen is independently verifiable.
- **Impact:** high visual change, same UX skeleton. Users keep the familiar flow, it just looks
  current.

### Option B — Hybrid: SwiftUI screens inside the UIKit shell
Rebuild each screen's contents as SwiftUI hosted in `UIHostingController`, keep the storyboard
shell, models and services. Unlocks Swift Charts for the stats screens and smoother animation.

- **Effort:** medium–high (view code is rewritten, state wiring redone per screen).
- **Risk:** medium — the compare loop and modal chain must be re-proven screen by screen.
- **Impact:** highest ceiling (charts, modern controls, animation), but the flow itself still
  needs the Option-A decisions (pickers → lists, etc.).

### Option C — Full SwiftUI rewrite
Replace the entire UI layer with SwiftUI; keep `Model/` and `Services/` untouched.

- **Effort:** highest. **Risk:** highest — the dismiss-chain navigation is unusual and parity
  verification is heavy. **Impact:** same ceiling as B.
- **Verdict:** not recommended given the "maintain all functionality" constraint.

### Advice
**Do Option A now.** It is the only option that is reversible screen-by-screen and it forces the
real UX decisions (pickers are the weakest part of this app) without rewriting working logic.
Treat Option B as a later, per-screen upgrade — the stats screens are the natural first
SwiftUI/Charts candidates once the design system exists. Option C only if you ever want to drop
storyboards entirely.

## Parts (actionable checklist)

### Part 0 — Baseline & guardrails
- [ ] Branch `ui-overhaul` off `ios27-modernization`.
- [ ] Capture **before** screenshots on iPhone 18 Pro sim, light AND dark
      (`xcrun simctl ui <udid> appearance dark`, relaunch, `simctl io screenshot`) for
      regression comparison after every part.
- [ ] Unify `IPHONEOS_DEPLOYMENT_TARGET` to one value (17.6) in `project.pbxproj`.

### Part 1 — Design system (new files, register in pbxproj)
- [ ] `Theme.swift`: semantic colors with light+dark variants — `appBackground`,
      `cardSurface`, `accent` (pick: keep blue, or NBA-orange for identity), `textPrimary`,
      `textSecondary`; typography scale (large title / headline / body / caption).
- [ ] `CardView.swift`: reusable card container (`secondarySystemBackground`, corner radius 16,
      hairline separator) — used by every stats/info block.
- [ ] Single `UINavigationBarAppearance` configured in `AppDelegate` (no per-screen chrome).

### Part 2 — Shell & feedback states
- [ ] Replace the full-screen-modal dismiss chain with a `UINavigationController` stack
      (push/pop), keeping the same screens and data hand-off; keep swipe-back.
- [ ] Modern `LoadingOverlay`: full-screen dim + medium spinner + "Analyzing…" label, or
      skeleton placeholders on the verdict screens.
- [ ] Designed error/empty views (icon + message + retry) replacing bare alerts in `SelectVC`.

### Part 3 — Home (`MainVC`)
- [ ] League picker → two-option segmented control (NBA / WNBA).
- [ ] Season picker (31 static rows) → "Season: 2026-27 ▾" button presenting a sheet list with
      a checkmark on the current pick; keep the `WebService.SELECTED_SEASON` / `selectedSeason`
      side effects of `didSelectRow` identical.
- [ ] Hero title card; App Info becomes an info bar-button.

### Part 4 — Select (`SelectVC`)
- [ ] Replace the two stacked `UIPickerView`s with ONE `UITableView`, two sections:
      **Team** (logo via SVGKit + team name; optional W-L from the already-fetched standings)
      and **Roster** (headshot + name + position/jersey).
- [ ] Selection handlers mirror `didSelectRow` exactly: team row sets `selectedTeam`, calls
      `getTeamRoster()`, `teamGroup.notify` → `reloadData()`; player row sets `selectedPlayer`.
      Pre-selection (`teams[0]`/`roster[0]`) shows as a checkmark.
- [ ] Keep unchanged: `adjustTeamListBySeason` reshaping, empty-roster alert, compare-mode
      logic (team button hidden → `ComparePlayerModelVC`), Analyze segues + loading overlay.
- [ ] Search is optional later (only worth it if a list grows past ~30 rows).

### Part 5 — Verdict screens (`PlayerModelVC`, `TeamModelVC`, `ComparePlayerModelVC`)
- [ ] Big verdict card with semantic color (Yes = green, No = red, Inconclusive = neutral) and
      the shrug glyph kept.
- [ ] Model lines as a numbered list card; segment (season/Career) stays a segmented control
      but restyled; headshot gets a circular treatment.

### Part 6 — Stats screens (`PlayerStatsVC`, `TeamStatsVC`, `ComparePlayerStatsVC`)
- [ ] Group the ~20 labels into themed cards: Shooting / Counting / Advanced (+ Franchise for
      team career). Scroll view per screen.
- [ ] Compare screens: side-by-side cards with per-stat winner highlighting.
- [ ] (Optional, Option B territory) Swift Charts bar rows for key stats.

### Part 7 — Branding & accessibility polish
- [ ] New app icon (modern flat mark) + branded launch screen.
- [ ] Dynamic Type pass (`preferredFont(forTextStyle:)` + `adjustsFontForContentSizeCategory`),
      accessibility labels on verdict and stat values.
- [ ] Verify in BOTH appearances; fix any hardcoded-color leftovers (grep for
      `colorSpace="custom"` in the storyboard — currently ~30 hits).

### Part 8 — Verification gates (after every part)
- [ ] `xcodebuild build` green (grep log for `BUILD SUCCEEDED` before trusting any screenshot).
- [ ] Sim screenshots light + dark, compared against Part 0 baseline.
- [ ] Smoke the full flow: home → select → verdict → stats → compare → compare-stats → start
      over. All outlets/seugues still resolve (no `awakeFromNib` connection crashes).
- [ ] **Present the screenshots to the user at the end of every phase** (user-mandated), with a
      plain statement of what is and isn't visibly different yet.
