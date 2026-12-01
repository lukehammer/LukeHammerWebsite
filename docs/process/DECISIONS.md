# Decision log

Newest first. Append only: a changed decision gets a new entry; old entries are never edited. Photo shoot decisions made before this log are in [docs/photoshoot/POC-DECISIONS.md](../photoshoot/POC-DECISIONS.md).

## 2026-12-01: No real security for Family Events and Sports organizer
- **Decided (Luke):** "I'm not worried about security there that's just a test out for me and my family If it went away tomorrow there wouldn't be a problem. No need for real security."
- **Effect:** the current organizer code stays as it is. Moving it to an `ORGANIZER_CODE` setting and the Sports "Luke needs the code" fix are dropped.

## 2026-12-01: Photo shoot area and Photo Library retired
- **Decided (Luke):** "let's depercate that page tottally and only use capturechecklist.com" for the photo shoot planner and review, and for `/photos` "We will send people to capture checklist or myvisibilitytoolkit.com".
- **Effect:** `/photoshoot` and `/photoshoot/*` forward (301) to https://capturechecklist.com, and `/photos` to https://myvisibilitytoolkit.com. The pages, APIs, shared code, tests, nav links and the old hard-coded password code are removed.
- **Data:** stored data is kept untouched in the `photoshoot` container and was backed up on 2026-12-01 to a read-only backup on Luke's PC.
- **Shelved:** the safer sign-in design (branch `claude/photoshoot-safer-signin-ba6432`).

## 2026-12-01: Christmas and camping clearly different, with soft solid colours
- **Decided (Luke):** "We wanna make sure that we are visually different between camping and Christmas but we can do that with Solid softer colors too." Christmas: soft pink-cream page, red accents, green chosen RSVP. Camping: soft sage page, forest-green accents, brown chosen RSVP. Each keeps its own top strip. Colours in the [design](../designs/2026-12-01-family-events-calmer-look.md).
- **Adds to:** the calmer-look entry below (which had both themes share one cream page).

## 2026-12-01: Family Events calmer look, design approved by Luke
- **Decided (Luke):** `/FamilyEvents` gets a calmer, easier-to-read look for older and non-technical relatives; look only, nothing it does changes. Design: [docs/designs/2026-12-01-family-events-calmer-look.md](../designs/2026-12-01-family-events-calmer-look.md).
- **Christmas touch:** the picture pattern stays only as a thin strip at the top; plain cream background, white cards, red title with a holly sprig. No full-page pattern, string of lights, title emoji or candy-cane borders.
- **Steps:** the first sections are numbered Step 1 "Your name", Step 2 "Are you coming?", Step 3 "What will you bring?" (numbers adjust when an event has no RSVP; hidden when locked).
- **Camping and unthemed events** get the same calm style (camping strip and green accent; no strip for unthemed).
- **Bigger text and buttons:** body 18–19 px, nothing under 16 px, inputs and main buttons at least 56 px tall, WCAG AA contrast.
- `/Camping`, `/FamilyNotes` and `/Sports` stay as they are.

## 2026-11-30: Five accessibility and web-practice fixes
- **Decided:** build the five fixes from the 2026-11-17 modern web review that were tagged "safe to build now":
  - The menu button has an accessible name and says whether the menu is open (`aria-expanded`).
  - Photo Library thumbnails and the shot page's photo picker give their width and height, so the page does not jump as photos load.
  - Animations, transitions and smooth scrolling are cut short for visitors whose device asks for reduced motion.
  - Links that open a new tab have `rel="noopener"` (never `nofollow` added). The unused `SurveyPrompt` template leftover was left alone.
  - The start-up script moved from `index.html` to `Client/wwwroot/js/site-boot.js`, with the same behaviour.

## 2026-11-30: Show Planner and Capture Checklist marked "Demo"
- **Decided (Luke, via the Master chat):** on `/projects`, the Show Planner and Capture Checklist cards carry the same "Demo" badge as ShowStill. No other wording changes.

## 2026-11-30: No more projects added for now
- **Decided (Luke, via the Master chat):** Lucky Levi Website, Quintrell Construction and FM Global Coffee Maker stay off the Projects page.

## 2026-11-30: Cursor rule files kept
- **Decided (Luke, via the Master chat):** the rule files in `.cursor/rules/` are kept as they are, alongside the project profile.

## 2026-11-30: Project janitor retired
- **Decided (Luke, via the Master chat):** this project's own janitor was retired; the shared "Janitor Jerry" covers all projects.

## 2026-11-24: Greg Moreland stays on the Projects page
- **Decided (Luke):** the Greg Moreland card stays on `/projects`.

## 2026-11-24: ShowStill demo card put live
- **Decided (Luke):** the ShowStill demo card was put live (PR #48).

## 2026-11-18: ShowStill demo linked on the Projects page
- **Decided (Luke):** the ShowStill card on `/projects` has a "Demo" badge and two links, both opening in a new tab with no `nofollow`: "See how it works (preview)" (brave-cliff-03cdb131e.6.azurestaticapps.net/demo.html) and "View the photo library" (the same site's home page, 12 finished, labelled photos). The text says the app itself is still being built.
- **Replaces:** the 2026-11-14 choice that ShowStill had a description only and no link. ShowStill stays the last card.

## 2026-11-17: Client on .NET 11, Api and tests on .NET 10
- **Decided:** Client moves to net11.0 (packages 11.0.0). Api, UnitTest and tools move to net10.0. Shared stays netstandard2.0.
- **Why:** Microsoft's SWA runtimes page lists `dotnet-isolated:10.0` as the newest for managed Functions and has no 11.0 row (https://learn.microsoft.com/en-us/azure/static-web-apps/languages-runtimes). Docs don't say whether the SWA build service (Oryx) builds .NET 11, so the workflow now installs the SDKs, publishes the Client itself and deploys with `skip_app_build`. The Api is still built by SWA on .NET 10.
- **Packages:** Functions Worker 2.52.0, Worker.Sdk 2.1.0, Extensions.Http 3.3.0, Azure.Storage.Blobs 12.30.1, System.Text.Json 10.0.0 (Shared). Worker has no net11.0 asset yet.
- **Side effects:** BL0012/BL0016 (new Blazor analyzers) are silenced in the Client rather than editing many pages. One Blobs call needed explicit arguments. The WebAssembly.DevServer package is marked deprecated by NuGet; kept for now.
- **Revisit:** move the Api to net11.0 when SWA lists `dotnet-isolated:11.0`.

## 2026-11-14: Public Projects page at /projects
- **Decided (Luke):** a public page at `/projects` with a "Projects" link in the left menu, listing his projects with a short plain-words summary and a direct link. Links are ordinary backlinks (no `nofollow`), opening in a new tab.
- **Entries, in order:** Lucky Luke Magic (luckylukemagic.com, his main site); Capture Checklist (capturechecklist.com); Show Planner (its Azure address); Greg Moreland's website; ShowStill.
- **Greg Moreland:** links the preview address (gregmoreland-preview.azurewebsites.net), not gregmoreland.com, which is still the old site.
- **ShowStill:** description only, marked "In development", no link.

## 2026-11-14: Sports test uses a fixed date; fixes QA-1
- **Decided:** `BainSoccer_schedule_is_upcoming_only_and_ordered` passes a fixed "today" (2026-09-01) to `SportsSchedules.GetUpcoming` through a new optional `today` parameter, and now also checks the list is not empty. It no longer fails when the real date passes the seeded games.
- **Same fix for the Baseball and Combined schedule tests** (fixed 2026-09-01, plus a not-empty check), so none of the schedule tests depend on the real date.
- **Live site unchanged:** the parameter defaults to `DateTime.Today`. The "known date-dependent test" note is removed from the project profile.

## 2026-11-13: Uses the shared agent-team plugin, version 1.2.0+202611132243
- **Decided (Luke):** this project uses the shared `agent-team` plugin (`lukehammer/agent-team-playbook`). The main Claude session is a dispatcher that hands work to child sessions and pushes only after Luke's OK.
- **Project facts:** `docs/process/PROJECT_PROFILE.md`. The plugin is switched on in `.claude/settings.json`.
- **Retired copies:** none; the project had no copied playbook or review skills.
