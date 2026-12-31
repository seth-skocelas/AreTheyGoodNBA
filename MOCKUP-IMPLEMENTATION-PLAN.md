# Mockup Implementation Plan — AreTheyGood UI Overhaul

Branch: `mockup-implementation` (based on `origin/master` @ `ceabd47`)
Reference: `AreTheyGood redesign.pdf` (7 mockup pages, rendered at `/tmp/mockup-pages/page-1..7.png`)
Constraint: **every current feature and flow is preserved.** The mockups change presentation, not behavior. Where a mockup and the current flow disagree, the disagreement is called out explicitly in the part.

## Resolved decisions (user, 2026-12-27)

1. Compare picker: **follow the mockup** — consolidate p5 into one screen (Part 7).
2. Theme: **keep the mockup colors** — dark-only, token palette below.
3. Imagery: **player headshots and team logos are used**; initials avatars are the FALLBACK only when picture data doesn't load (`ClassTypeImage.ImageSet == false` or empty `UIImage`).
4. Anything the mockups omit (e.g. full 30-season list, plus/minus row, team screens): **maintain current functionality**.
5. Deployment-target inconsistency: **fixed in Part 0**.

## Mockup → screen map

| Mockup | Screen | Current VC | Current entry/exit |
|---|---|---|---|
| p1 | Home: league + season select | `MainVC` (root) | App launch; also re-presented as compare home |
| p2 | Player select (roster) | `SelectVC` | `toSelect` from MainVC |
| p3 | Player verdict | `PlayerModelVC` | `toPlayerModel` from SelectVC |
| p4 | Player stats | `PlayerStatsVC` | `toPlayerStats` from PlayerModelVC |
| p5 | Compare picker | `MainVC` (compare mode) **consolidated** | `toSelectFromModel` / `toSelectFromStats` |
| p6 | Compare verdict | `ComparePlayerModelVC` | `toComparePlayerModel` from SelectVC |
| p7 | Compare stats side-by-side | `ComparePlayerStatsVC` | `toComparePlayerStats` from ComparePlayerModelVC |
| — (not mocked) | Team verdict | `TeamModelVC` | `toTeamModel` from SelectVC |
| — (not mocked) | Team stats | `TeamStatsVC` | `toTeamStats` from TeamModelVC |
| — (not mocked) | App info | `AppInfoVC` | `toAppInfo` from MainVC |

Navigation architecture stays as-is: all screens are modal-presented (`prepare(for:)` sets `.fullScreen`), back = `dismiss`. The mockups' "‹ Season / ‹ Home / ‹ Verdict / ‹ Back" top-left links replace the existing dismiss buttons as styled text buttons. Do **not** convert to a navigation stack in this overhaul.

Screenshot subjects (user, 2026-12-27): Cooper Flagg (Dallas) and Rafael Castro (Atlanta). Headless picks: `-pickteam-DAL -pick-cooper`; Castro is the default roster[0] pick.

## Design tokens (extracted from mockups)

| Token | Value | Use |
|---|---|---|
| `bg` | `#0D1424` | app background (all screens) |
| `surface` | `#1B2433` | cards, list containers, segment tracks, search field |
| `surfaceRaised` | `#2A3A57` | dropdown buttons, secondary controls |
| `accent` | `#E88A4E` | orange: CTAs, verdict card, checkmarks, winner column |
| `accentOn` | `#0D1424` | text on orange/white surfaces |
| `link` | `#5B9BD5` | back links, "App info", "Change team", "Cancel", loser column |
| `slate` | `#3A4A6B` | secondary buttons, avatar fill |
| `textPrimary` | white | names, values, titles |
| `textSecondary` | `#8A94A6` | helper text, stat labels, sub-lines |
| radius | 16–20 cards, pill toggles | |
| type | system black/heavy for display, bold for buttons/labels, regular for body | |

The app becomes dark-only: enforce `UIUserInterfaceStyle = dark` (Info.plist) so the palette is fixed.

---

## Part 0 — Baseline & guardrails

1. Confirm branch: `git branch --show-current` == `mockup-implementation`.
2. Build baseline (Pods present → must use `-workspace`):
   `xcodebuild -workspace AreTheyGoodNBA.xcworkspace -scheme AreTheyGoodNBA -sdk iphonesimulator -destination 'id=F79DEDEC' -derivedDataPath build build`
   Grep the log for `BUILD SUCCEEDED` (pipe swallows exit status). Install on iPhone 18 Pro sim, capture baseline screenshots of all 9 screens into `baseline/` (gitignored).
3. Unify `IPHONEOS_DEPLOYMENT_TARGET`: pbxproj currently carries 11.0 (×2) and 17.6 (×2). Determine which level (project vs target) holds which; set both to the same value. Recommend keeping the effective target-level value so no device support is dropped; the design system must then avoid APIs newer than that (guard anything newer).
4. pbxproj is **classic** (no `PBXFileSystemSynchronizedRootGroup`): every new file in Parts 1–2 must be registered in `project.pbxproj` (PBXBuildFile, PBXFileReference, group children, Sources phase) per the `xcode-classic-project-files` skill.
5. Flow inventory (the parity checklist — diff against this after every part):
   - MainVC: league pick sets `WebService.SELECTED_LEAGUE`/`currentLeague` and resets season array + `SELECTED_SEASON`; season pick sets `selectedSeason`; `toSelect` passes season; compare mode: title "Compare <name> to:", league locked (alpha 0.5, interaction off), start button becomes "Back" → dismiss.
   - SelectVC: `createLeague()` → `leagueGroup.notify` → `adjustTeamListBySeason` → `loadTeamStandings` → auto-select `teams[0]` + `getTeamRoster()` → `teamGroup.notify` → auto-select `roster[0]`; team pick refetches roster + auto-selects row 0; player pick sets `selectedPlayer`/`currentPlayerIndex`; Analyze team: disable buttons, overlay, `getAllStats()` + `setClassTypeImage()`, `teamGroup.notify` → `toTeamModel`; Analyze player: same with `playerGroup.notify` → `toPlayerModel` (or `toComparePlayerModel` in compare mode); empty teams/roster → UIAlertController; season button → dismiss.
   - PlayerModelVC: `playerGroup.notify` → info, image, `createModel`, `PlayerModelResponse`, segment titles (`<season>`/`Career`), `displayResult`; segmentChanged rebuilds model + re-displays; Check stats → `toPlayerStats` with `PlayerStatsTuple`; Compare → `toSelectFromModel` (MainVC, `comparePlayer = currentPlayer`); Home → dismiss.
   - PlayerStatsVC: title by duration; `playerGroup.notify` → info/stats/image; segment (Regular/Playoffs) → `setPlayerStats`; empty stats → errorLabel, hide stack; Back → dismiss; Compare → `toSelectFromStats`.
   - ComparePlayerModelVC: `playerGroup.notify` → info, images, both models, `CompareModelResponse`, `displayResult`, different-position alert; segmentChanged; Check stats → `toComparePlayerStats`; Start over → `toStartFromCompareModel` (MainVC, `comparePlayer = nil`, NBA); Home → dismiss.
   - ComparePlayerStatsVC: titles; `playerGroup.notify` → info/stats/images; segment → `setPlayerStats`; per-side error labels; Back → dismiss; Start over → `toStartFromCompareStats` (MainVC, nil/NBA).
   - TeamModelVC / TeamStatsVC / AppInfoVC: as in source; back → dismiss.
6. Segue audit: 11 `kind="show"` + 1 `kind="showDetail"` (`toStartFromCompareStats`). Fix the showDetail → `show` when that scene is touched (Part 7). Every `performSegue(withIdentifier:)` must have a matching storyboard identifier — re-run the grep diff after any segue rename.

## Part 1 — Design system (foundation, no visible change yet)

New files (all registered in pbxproj):
- `Theme.swift`: the token table above as `UIColor`/`UIFont` statics; display/title/body/caption fonts via `UIFontMetrics` with `adjustsFontForContentSizeCategory` support; spacing + radius constants.
- `CardView.swift`: rounded `surface` container, optional title + hairline, content stack.
- `PillSegmentControl.swift`: rounded `surface` track, white pill on selected segment (`accentOn` text), unselected = transparent/white text. Used for league, season/career, regular/playoffs. Must insert all segments before setting titles.
- `AvatarView.swift`: circle, `slate` fill; shows the entity's picture (`ClassTypeImage.Image`) when it loaded, initials (bold white, first+last) ONLY as fallback (`ImageSet == false` or empty `UIImage`); optional ring color (`accent` / `link`). Same component backs team logos (SVG image, initials/abbr fallback).
- `BackLinkButton.swift`: top-left "‹ Label" `link`-colored button with a closure action.
- `ActionButtons.swift`: `PrimaryButton` (full-width `accent`, `accentOn` bold text) and `SecondaryButton` (`slate` fill, white text); `BottomActionBar` pinning them to safe-area bottom with the scroll view's bottom anchored to the bar's top.
- `StatRow.swift`: caption label + right-aligned value, both content-size adjusted; exposed as ONE VoiceOver element whose label stays in sync on set.
- `CheckRow.swift` / roster list row: avatar + name + optional orange checkmark trailing.

Gate: grep for usages — nothing on screen changes yet; say so plainly.

## Part 2 — Shell & feedback states

- `LoadingOverlay`: keep the singleton API (`showOverlay(view:)`/`hideOverlayView()`), swap internals to full-view dim + medium spinner + label on `bg`.
- `ErrorStateView`: icon + message + retry closure, `install(in:)`; replaces the bare UIAlertController error paths in SelectVC (keep the alerts' exact copy: "Unable to Load Teams/Players…").
- Enforce dark appearance (Info.plist `UIUserInterfaceStyle` = dark).
- Restyle AppInfoVC to the theme (it is reachable from Home; keep `returnPressed` dismiss).

## Part 3 — Home (MainVC, mockup p1 + compare variant)

- Replace both `UIPickerView`s: league `PillSegmentControl` (NBA/WNBA) + "Season" label + scrollable `CardView` list of seasons from `seasonSelectArray`/`seasonWNBASelectArray` (keep ALL 30 seasons — the mockup's 5 rows are illustrative), selected row gets orange check.
- Row selection must mirror `didSelectRow` exactly: league row sets `SELECTED_LEAGUE`/`currentLeague`/resets season; season row sets `SELECTED_SEASON`/`selectedSeason`.
- Headline "Are they good?" + helper "Pick a league and season to get a straight answer."; "App info" top-right `link` button → `toAppInfo`.
- Bottom `PrimaryButton` "Choose a player." → `selectPressed` (passes `selectedSeason`).
- Compare mode (p5 variant, see Part 7): title "Compare <name> to:", league locked, "Back" → dismiss.
- Scene build: empty the MainVC scene's subviews in the storyboard (nesting-aware), keep its `<segue>` elements, bg → `bg`; build hierarchy in `viewDidLoad`. If IB error -1 on unarchive, keep the scene full and strip subviews at runtime.

## Part 4 — Player select (SelectVC, mockup p2)

- Title "<season> players" (from `selectedSeason`). "‹ Season" `BackLinkButton` → dismiss (replaces `seasonPressed`).
- Team row: bold team name + "Change team ⌄" `link` button → sheet list of `league.teams` with checkmark (30 teams → sheet, not wheel). Team pick mirrors `didSelectRow` tag-1 side effects: set `selectedTeam`, `getTeamRoster()`, `teamGroup.notify` → auto-select roster[0], reload list.
- "Search players" field filters the roster list (new UI affordance; filtering only, no behavior change).
- Roster list: `AvatarView` initials + name + orange check on `selectedPlayer`; row pick mirrors tag-2 side effects (`currentPlayerIndex`, `selectedPlayer`).
- Bottom bar: `SecondaryButton` "Analyze team" + `PrimaryButton` "Analyze player" — wire to the EXISTING `analyzeTeamPressed`/`analyzePlayerPressed` (overlay + fetch + segue logic untouched). Compare mode hides the team row's Change button exactly as today.
- Empty teams/roster → `ErrorStateView` with the original alert copy.

## Part 5 — Player verdict (PlayerModelVC, mockup p3)

- "‹ Home" back link → dismiss. Identity row: headshot `AvatarView` (initials fallback per Decision 3) + name + meta line "Forward, #32. Drafted 2025, 1 year played" built from `position`, `jerseyNumber`, `startingYear`, `yearsExperience` (body font, `textSecondary`, numberOfLines 0).
- `PillSegmentControl` "<season>" / "Career" wired to `segmentChanged` (rebuild model + `displayResult`).
- Orange `CardView` verdict: huge "Yes"/"No"/"¯\_(ツ)_/¯" (`accentOn` on `accent`) + first model line ("He's productive as a high-usage starter." = `responseBuilder.firstLine()`).
- Strengths card: two rows "Strength / <stat> — <rank>" and "Weakest area / <stat> — <rank>". Add structured getters to `PlayerModelResponse` returning `(label, statString, rankString)` from `maxStatString`/`minStatString`/`rankDict`/`positionString` — same strings as `secondLine()`/`thirdLine()`, no new model logic. Inconclusive case keeps today's behavior (lines as-is).
- Helper "Don't believe me? Check the stats yourself." + bottom bar `SecondaryButton` "Compare" (`comparePressed`) / `PrimaryButton` "Check stats" (`checkStatsPressed`).
- Drop the headshot `UIImageView` from this screen (mockups use initials); `ClassTypeImage` infra stays untouched for team screens.

## Part 6 — Player stats (PlayerStatsVC, mockup p4)

- "‹ Verdict" back link → dismiss. Title "<Name>, <career|current season>." (keep duration semantics; mockup shows "Cooper Flagg, career.").
- `PillSegmentControl` "Regular season"/"Playoffs" → existing `segmentChanged` → `setPlayerStats`.
- Three headline `CardView`s: Points / Rebounds / Assists from `tradStats` (one-decimal). Sub-line "99 games, 34.0 minutes per game." from `gamesPlayed` + `minutesPlayed`.
- "Shooting and ball control." card: two-column `StatRow` grid — FG%, 3PT%, FT%, TS% | FGM/A, 3PM/A, eFG%, Turnovers (map to existing outlets: `fieldGoalPercent`, `threePointPercent`, `freeThrowPercent`, `trueShooting`, `fieldGoalsMade`/`fieldGoalAttempts`, `threePointsMade`/`threePointAttempts`, `effectiveFG`, `turnovers`). Keep the existing per-stat formatting (`threeDecimalString`/`oneDecimalString`) and the plusMinus show/hide rule for current season.
- "Advanced." card: Off rtg, Net rtg, Pace | Def rtg, Usage, PIE (`offRating`, `netRating`, `pace`, `defRating`, `usage`, `pie`).
- Empty-stats branch keeps `errorLabel` behavior (route through `ErrorStateView` copy).
- Bottom `PrimaryButton` "Compare." → existing `comparePressed` (`toSelectFromStats`).
- Mockup p4 shows no player image, but the current screen has one — per Decision 4 keep the headshot (with initials fallback) in the title area.

## Part 7 — Compare flow (mockups p5–p7)

**p5 — compare picker (consolidation).** Mockup p5 is ONE screen (title + Cancel + league toggle + season dropdown + team dropdown + search + list + "Compare with <lastName>"). Today compare spans two screens (MainVC compare mode → SelectVC compare mode). Implement p5 as MainVC in compare mode: title "Compare <name> with", "Cancel" top-right → dismiss (today's Back), league `PillSegmentControl` locked to the entering league (keep `alpha 0.5`/interaction-off semantics), season list (as Part 3), "Change team"-style team dropdown over `league.teams` (fetch league if needed), search, roster list with check. CTA "Compare with <lastName>" runs the compare: fetch BOTH sides (`comparePlayer.getAllStats()` + `selectedPlayer.getAllStats()` + `setClassTypeImage()` for both) then present `ComparePlayerModelVC` with `playerOne = comparePlayer`, `playerTwo = selectedPlayer`. SelectVC's compare-mode branch (`toComparePlayerModel`) is retired; its non-compare flow is unchanged. **Flagged deviation:** current compare mode hides the team button; the mockup shows a team dropdown — mockup wins, team selection already exists in SelectVC so no functionality is lost.
**p6 — ComparePlayerModelVC.** "‹ Back" → dismiss. Two ringed headshot avatars (`accent` ring player one, `link` ring player two; initials fallback per Decision 3) + names + sub-lines "F, 1 year" (position abbreviation + `yearsExperience`). `PillSegmentControl` "<season>"/"Career" → `segmentChanged`. Orange verdict card: winner surname (from `setPlayerName` logic: `>`/`=`/`<` on statsScore ±0.05) + `firstLine()` sentence ("Both are good. Flagg has the higher model score."). Stat card: two rows — True shooting, Net rating — values colored per player (`accent`/`link`), from `oneAdvStats`/`twoAdvStats` via `CompareModelResponse` comparisons. Keep the different-position alert. Bottom bar `SecondaryButton` "Start over" (`toStartFromCompareModel`) / `PrimaryButton` "Check stats" (`toComparePlayerStats`).
**p7 — ComparePlayerStatsVC.** "‹ Back" → dismiss. Title "Career, side by side" / "Current season, side by side" by duration. `PillSegmentControl` Regular/Playoffs → `segmentChanged`. Column headers: player-one surname in `accent`, player-two in `link`. One `CardView` table, 14 rows (Games, Minutes, Points, Rebounds, Assists, Turnovers, FG%, 3PT%, 3PM, TS%, Usage%, Off rtg, Def rtg, Net rtg) as three-column `StatRow`s; better value bold + player color (compare helper on the raw doubles; ties plain white). Per-side empty-stats error labels keep today's behavior. Bottom `PrimaryButton` "Start over." → `toStartFromCompareStats`. Fix that segue's `kind="showDetail"` → `show` when editing the scene.

## Part 8 — Unmocked screens + branding/a11y

- TeamModelVC / TeamStatsVC: restyle to tokens (keep SVGKit team logos, segments, info labels, error labels, all buttons/segues). No flow change.
- VoiceOver: every `StatRow` single element; verdict card announces "Yes — <line>"; list rows announce name + selected state.
- Dynamic type: all labels `adjustsFontForContentSizeCategory`; verify on the smallest sim too.
- App icon/launch screen: out of scope (not in mockups) — leave untouched.

## Part 9 — Verification & closeout

Per-phase gate (every part, standing): build green (grep log), install on iPhone 18 Pro sim, capture screenshots of every touched screen, present with a plain statement of what visibly changed and what is still behind the first tap. Flow parity: diff flow code (`grep -n 'performSegue\|dismiss\|notify\|compareMode'`) against the Part 0 inventory after each part; fix deviations BEFORE presenting. Do not commit until the user approves the change set.
Final sweep: `as!`/bare-index audit of parsers touched by new data getters; `curl -sIL` any image URL surfaced by the new UI; full-flow manual pass: Home→Select→Verdict→Stats→Compare→Picker→CompareVerdict→CompareStats→Start over, plus WNBA leg and team leg.

## Known pitfalls for this codebase

- `prepare(for segue:)` keeps `sender: Any?`.
- Code-built `UISegmentedControl`/pill: insert segments before titles.
- `performSegue` with a missing identifier is a silent no-op — keep the segue-id grep diff.
- Compare mode flag must be set BEFORE async loads; fetch BOTH sides before the compare destination.
- Emptying a storyboard scene can break unarchive (IB error -1) — fall back to runtime subview stripping.
- Build with `-workspace`; products under `build/Build/Products/Debug-iphonesimulator/`.
- The `ui-overhaul` branch has earlier themed work; this branch starts from master and does NOT cherry-pick it unless asked.
