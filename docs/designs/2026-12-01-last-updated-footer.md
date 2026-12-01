# Design: "last updated" footer on every page

Date: 2026-12-01. Architect: Ava. Status: approved by Luke, 2026-12-01.

## 1. What and why
Every page of lukehammer.com gets a quiet grey footer showing, to the minute in Pacific time, when the last code change was made, when it was deployed, and what that change was, plus a "Last 5 changes" list. Luke can tell what is live from the site itself, without opening GitHub history.

## 2. Who uses it and how
Luke (and anyone curious), on a phone or a computer:
1. Opens any page and scrolls to the bottom.
2. Reads, in small grey text:
   - Computer: `Code changed Dec 1, 2026 9:42 PM · Deployed Dec 1, 9:48 PM (Pacific)` and, on the next line, `Last change: Log Luke's recent decisions and the safe web fixes · 9a3d0bc · Last 5 changes`.
   - Phone (lines wrap, nothing cut off): `Changed Dec 1, 9:42 PM` / `Deployed Dec 1, 9:48 PM` / `Log Luke's recent decisions… · 9a3d0bc · Last 5`.
3. Taps the short code (`9a3d0bc`) to open that change on GitHub in a new tab, or taps "Last 5 changes" to open a small list underneath (time, description, code link per line). Tapping again closes it.
4. On a pull request preview site, the first line says `Preview of PR #51` instead, so previews can't be mistaken for the live site.

## 3. Decisions
| Question | Options | Answer |
| --- | --- | --- |
| Scope | Newest change only; newest plus a short history | **Newest plus the last 5** (Luke) |
| Look | A: quiet footer always visible; B: one chip, tap for details; C: A plus a per-page "this page changed" line | **A** (Luke) |
| Link to the change | Plain text; link to GitHub | **Link to GitHub**, new tab, `rel="noopener"` (Luke) |
| Per-page time | Possible (git time of each page's own `.razor` file), but misleading: shared menu, styles, API and saved data changes don't move it | **Left out** (Luke picked A, not C) |
| Time zone | Pacific, `America/Los_Angeles`, so PST/PDT switch on their own | Pacific (Luke's request) |
| Where the times come from | Stamped by GitHub Actions at deploy time into a small file `build-info.json` | Architect's choice (below) |

### How the times get stamped
- The deploy workflow (`.github/workflows/azure-static-web-apps-agreeable-wave-05d270b1e.yml`) gets a new step after "Publish Client" and before "Build And Deploy". It runs `scripts/write-build-info.sh`, which writes `client-publish/wwwroot/build-info.json`.
- Checkout changes to `fetch-depth: 0` so the history is there (today it's shallow, one commit).
- "Code changed" = time of the newest commit on `main` (the merge time of the pull request). "Deployed" = the moment the workflow stamps the file, right before upload; the site is normally live within a few minutes of it. The footer says "Deployed", not "Live", to stay honest.
- Description: for GitHub merge commits ("Merge pull request #49 from …") use the pull request title (the first line of the merge commit's body); otherwise the commit's first line. Trim to about 80 characters.
- History: `git log --first-parent -5` on the deployed commit, same description rule.
- Times are formatted in the script with `TZ=America/Los_Angeles` (`Dec 1, 2026 9:42 PM`) and also stored as UTC ISO strings. The page shows the pre-formatted text, so no time-zone data is needed in the browser.
- On pull request runs, the script uses the PR's head commit and title, and adds `"preview": true` and the PR number (values from the `github.event.pull_request` context).
- JSON is written with `jq` (preinstalled on `ubuntu-latest`), so quotes in commit messages are escaped safely.
- No secrets: everything comes from git history that is already public.

Example `build-info.json`:
```json
{
  "commit": "9a3d0bc…full sha…",
  "shortCommit": "9a3d0bc",
  "commitUrl": "https://github.com/lukehammer/LukeHammerWebsite/commit/9a3d0bc…",
  "description": "Log Luke's recent decisions and the safe web fixes",
  "codeChangedUtc": "2026-12-02T05:42:00Z",
  "codeChangedPacific": "Dec 1, 2026 9:42 PM",
  "deployedUtc": "2026-12-02T05:48:00Z",
  "deployedPacific": "Dec 1, 2026 9:48 PM",
  "preview": false,
  "pullRequestNumber": null,
  "recent": [ { "shortCommit": "…", "commitUrl": "…", "description": "…", "changedPacific": "…" } ]
}
```

### How the page shows it
- New component `Client/Shared/SiteUpdatedFooter.razor` (+ `SiteUpdatedFooter.razor.css`), placed in `MainLayout.razor` after the `<article>`, so every page gets it (PDX Magic Jam included).
- It fetches `/build-info.json` with no caching (a `?t=` query value), so it always shows what is on the server now, even if the visitor's browser still runs an older cached copy of the app. The file isn't in the service worker's asset list, so the service worker doesn't cache it.
- If the file is missing (local runs) or the fetch fails, the footer shows nothing. It never breaks a page.
- Look: 12–13px, the site's muted grey with enough contrast to read (WCAG AA, 4.5:1), thin top border, generous line height. The "Last 5 changes" toggle is a real `<button>` with `aria-expanded`. Respects reduced motion (no animation needed).
- Style lives only in the component's scoped CSS. `Client/wwwroot/css/app.css` is not touched (Family Events is changing it).

## 4. Acceptance scenarios
1. On a computer, on `/`, `/projects` and `/FamilyEvents`, the footer shows "Code changed …" and "Deployed …" with date and time to the minute and "(Pacific)", matching the merge time of the newest PR on `main` and the deploy run's time.
2. On a phone (375px wide), the same pages show the footer in two or three lines, no sideways scrolling, nothing cut off.
3. The description shown is the pull request's title, not "Merge pull request #… from …".
4. Tapping the short code opens the right commit on GitHub in a new tab.
5. "Last 5 changes" opens a list of the five newest changes on `main`, newest first, each with time, description and link; tapping again closes it; a screen reader hears whether it's open.
6. After a new merge to `main` deploys, reloading any page shows the new times and description without clearing the browser cache.
7. A pull request preview site shows "Preview of PR #n" and that PR's title.
8. Run locally with no `build-info.json`: pages load normally with no footer and no console error shown to the visitor.
9. In November-to-March (PST) and March-to-November (PDT), times match Pacific clock time (check with one fixed winter and one fixed summer timestamp in the script's test).
10. `dotnet build` and `dotnet test UnitTest/UnitTest.csproj` are green.

## 5. Build plan
One wave, one builder (Sonnet 5.5), own worktree from `main`. Files:
- `.github/workflows/azure-static-web-apps-agreeable-wave-05d270b1e.yml` (checkout `fetch-depth: 0`; new step running the script; pass PR number and title as environment variables, never inline `${{ }}` into the shell, to avoid script injection from PR titles).
- `scripts/write-build-info.sh` (new).
- `Client/Shared/SiteUpdatedFooter.razor` and `.razor.css` (new).
- `Client/Shared/MainLayout.razor` (one line to place the component).
- A small model class for the JSON (in the Client, not `Shared/`).
- Optional: unit tests for the description rule (merge title vs subject) if it's put in C#; otherwise a `--self-test` mode in the script.

Done means: scenarios 1–10 checked (1–7 on the PR preview site, then on production after merge), build and tests green, a DECISIONS entry, and the PR open. No overlap with Family Events files (`FamilyEvents.razor`, `app.css`, `Shared/FamilyEvents.cs`), so it can be built now; merge order doesn't matter.

## 6. Risks and open questions
- The "Deployed" time is stamped just before upload, so it is a minute or two earlier than the exact moment the site switches over. Acceptable; labelled "Deployed".
- A deploy that fails after stamping never reaches the site, so the footer still shows the previous good deploy. That is the right behaviour.
- `fetch-depth: 0` makes checkout a little slower (the repo has images). If it gets slow, `fetch-depth: 20` is enough for 5 first-parent changes.
- Preview sites use the three-preview limit as today; nothing new.

## 7. Not included
- A per-page "this page changed" time (option C).
- More than 5 changes, or a full changelog page.
- A "new version available, reload" prompt when a visitor's cached app is older than the live one.
