# Family Events: a calmer look

Date: 2026-12-01. Status: **approved by Luke** (mock-up shown on 2026-12-01). Look only: nothing about what the page does changes.

Mock-up and pictures: [mockup.html](2026-12-01-family-events-calmer-look/mockup.html) (sample names, nothing saves), [phone top](2026-12-01-family-events-calmer-look/phone-1-top.jpg), [steps](2026-12-01-family-events-calmer-look/phone-2-steps.jpg), [RSVP](2026-12-01-family-events-calmer-look/phone-3-rsvp.jpg). Christmas vs camping colours: [compare.html](2026-12-01-family-events-calmer-look/compare.html), [picture](2026-12-01-family-events-calmer-look/christmas-vs-camping.jpg). Where the two mock-ups differ, the colour rules in section 3 win.

## 1. What and why
`/FamilyEvents` is used by older, non-technical relatives on phones and laptops. Luke: "Make this visually friendly for older people and non technical people all still maintaining some of the Christmas spirit. Right now it just looks very visually busy." The page gets a calm, plain background, bigger dark text, big buttons and numbered steps, with one light Christmas touch at the top.

## 2. Who uses it and how
A relative opens the link on a phone (or the installed home-screen app, or a laptop):
1. **Top:** a thin band of the Christmas picture pattern (about 84 px tall on a phone, 96 px on a laptop) with a red line under it. Then the title "Family Events" in Christmas red with a small holly sprig (an inline SVG, no emoji). The install prompt and event picker sit below, as today.
2. **Event card:** white card with a red top edge. Event title large and red, date and time bold, the address as a link with the map pin (same link as today), then the details.
3. **Step 1 – Your name:** round red "1" badge before the heading. Big name box.
4. **Step 2 – Are you coming?** Counts, goal bar, reply-by date, then three big full-width buttons stacked on a phone ("We're in!", "Maybe", "Can't make it"). The chosen one turns solid green with a tick. Then how many people, one row per person (name + age), note, the autosave status, and the list of replies.
5. **Step 3 – What will you bring?** Bring box and a big red "Save what you're bringing" button.
6. Below, without numbers: potluck theme voting (bigger ▲ ▼ buttons), "What everyone is bringing", any extra sign-up lists, Questions & answers, and the small "Organizer sign in" link at the bottom.

Everything is on plain surfaces: a soft solid page colour for the theme (section 3), white cards with a thin warm-grey border, rounded corners, a faint shadow. No pattern behind the cards, no candy-cane borders, no string of lights, no 🎄🎁 in the title.

## 3. Decisions
| # | Question | Options | Luke's answer |
|---|---|---|---|
| 1 | Is the play-back right (calm, readable, light Christmas touch, behaviour unchanged)? | Yes / change / not quite | **Yes** |
| 2 | How much of the Christmas picture pattern stays? | Thin strip at top only / none / faded everywhere | **Thin strip at top only** |
| 3 | Number the main sections as steps? | Yes / no | **Yes**: Step 1 Your name, Step 2 Are you coming?, Step 3 What will you bring? |
| 4 | Do camping events get the same calm look? | Yes / leave as is | **Yes**: same calm style, camping strip and green accent |
| 5 | Mock-up | Yes / change / not now | **Yes, this look is right** |
| 6 | Christmas and camping must look clearly different (Luke, via the dispatcher: "We wanna make sure that we are visually different between camping and Christmas but we can do that with Solid softer colors too") | Colours shown side by side | **Yes, these colours**: each theme has its own soft solid page colour, accent and card tops |

Design choices made inside those answers (no further question needed):
- **Text:** page text 19 px on laptops, 18 px on phones, line height 1.6, near-black `#1c1c1c`. Hints and small print never below 16 px, colour `#3b3b3b`. All text and buttons meet WCAG AA contrast (4.5:1); headings and body aim for 7:1.
- **Theme colours** (solid, soft; no patterns except the top strip). Accent is used for the title, event title, step badges, the 8 px top edge of every card, the 6 px line under the strip and primary buttons. "Chosen" is used for the picked RSVP button, the goal bar and the saved tick.

  | Theme | Page colour | Accent | Chosen | Soft (bar track) | Card border | Strip |
  |---|---|---|---|---|---|---|
  | Christmas | soft pink-cream `#f9eee8` | red `#a3171c` | green `#1e5c3a` | `#f3dcd4` | `#e6cfc6` | `christmas-montage.jpg` |
  | Camping | soft sage `#e9efe3` | forest green `#2d5e3e` | warm brown `#6b4423` | `#d6e2cc` | `#c9d6bd` | `camping-montage.jpg` |
  | No theme | cream `#fbf7f0` | deep blue `#1f4e79` | green `#1e5c3a` | `#e8e2d8` | `#ddd5c8` | none |

  All accents and chosen colours pass 4.5:1 with white text.
- **Inputs and buttons:** at least 56 px tall (48 px for small secondary buttons such as Edit, Delete, Remove), 2 px dark-grey border, thick blue focus ring. On a phone, main buttons are full width.
- **Step numbers are computed**: if an event has no RSVP, "What will you bring?" becomes Step 2. When an event is locked (read-only), the step badges are hidden, and "Who came" stays unnumbered.
- **Wording:** only the three step headings change ("Who are you?" → "Your name", "Potluck" → "What will you bring?"; "Are you coming?" stays). The name box's label becomes "Type your name". All other words stay as today.
- **High-contrast mode** (`prefers-contrast: more` / forced colours): the strip is hidden, as today. **Reduced motion:** no animation is added.

## 4. Acceptance scenarios
QA tests these at 375 px (phone), 768 px (tablet) and 1280 px (laptop), on a local copy with test data, never against production storage.
1. On a phone, a Christmas event shows one thin picture strip at the top and a plain cream background below it; no pattern shows behind or beside any card at any width.
2. The title reads "Family Events" in red with a holly sprig; there are no 🎄 🎁 emoji, no string of lights and no candy-cane card borders.
3. Body text is at least 18 px on a phone; no text on the page is smaller than 16 px; every text/background pair passes WCAG AA (check with the browser's contrast tool).
4. The three RSVP buttons are full width and at least 56 px tall on a phone; tapping "We're in!" turns it solid green with a tick, and the RSVP still autosaves with the same "Saved" status as before.
5. Headings show red badges 1, 2, 3 for Your name, Are you coming?, What will you bring?. On an event without RSVP, the bring step shows 2. On a locked event no badges show.
6. Adding people, picking ages (Adult, Under 1, 1…), the note, "Remove my RSVP", bring save, inline bring edit, theme voting and "Add option", sign-up lists, asking, answering, voting on and deleting questions all behave exactly as before.
7. The address link still opens the map; the organizer sign-in, New event, Edit details, Delete event and Send test notification still work for the organizer.
8. A camping event shows the camping strip, a soft sage page, forest-green headings, card tops and buttons, and a brown chosen RSVP. Put side by side with a Christmas event (pink-cream page, red accents, green chosen RSVP), the two are clearly different at a glance, using solid colours only.
9. An event with no theme shows the calm layout with no strip.
10. `/Camping`, `/FamilyNotes` and `/Sports` (which share some `camping-*` classes and the install prompt) look exactly as before.
11. The home-screen app install prompt still appears and works on `/FamilyEvents`.
12. With high contrast turned on, the strip is hidden and everything is still readable.
13. `dotnet build` and `dotnet test UnitTest/UnitTest.csproj` pass.

## 5. Build plan
One wave, one builder (the CSS and markup are tightly linked, so splitting would put two builders in the same files).

**Wave 1 – Builder (Sonnet 5.5):**
- **Files owned:** `Client/Pages/FamilyEvents.razor` (markup only, no `@code` logic changes beyond a small helper that computes step numbers) and the Family Events section of `Client/wwwroot/css/app.css` (the "Family Events themes" block, about lines 544–728, plus new rules). No other files.
- **How:**
  - Add a page class (for example `family-calm`) on the FamilyEvents `<main>` and scope every new rule under it, so `Camping.razor`, `FamilyNotes.razor` and `Sports.razor` are untouched. Do not change the shared `.camping-*` or `.schedule-pwa-*` rules themselves.
  - Replace the busy theme rules (full-page backdrop, light string, emoji, striped borders) with the calm ones; the theme stays picked by `FamilyEventTheme.For` exactly as now. The fixed backdrop `<div>` may be removed.
  - Step badge: a `<span class="family-step" aria-hidden="true">` before the heading text, with the number also readable to screen readers (e.g. visually hidden "Step 1:").
  - RSVP buttons: keep the same buttons and handlers; add `aria-pressed` and a tick on the chosen one.
  - Use the mock-up's CSS as the reference for sizes and colours.
- **Done means:** acceptance scenarios 1–13 pass; screenshots at 375 px and 1280 px for a Christmas, a camping and an unthemed event are attached to the PR; no change to `Shared/`, `Api/`, saved data or the manifest.

**Wave 2 – QA reviewer:** runs the acceptance scenarios on the PR preview before Luke's OK.

## 6. Risks and open questions
- **Shared class names:** `camping-*` classes are also used by `/Camping` and `/FamilyNotes`; unscoped edits would change those pages. Mitigation: everything scoped under the new page class; scenario 10.
- **Install prompt** is shared with `/Sports`: any styling of it must be scoped to the Family Events page.
- **Live event:** the Christmas Party (Dec 12) is in use now. The change is CSS and headings only, no data change, so replies already saved are unaffected; ship after QA, ideally well before the party.
- **Long details text** can make the event card tall; it stays as plain wrapped text (no change).
- No open questions for Luke.

## 7. Not included
- Any change to what the page does (RSVP, autosave, voting, Q&A, organizer tools, notifications, locking).
- Splitting the page into separate screens or hiding sections.
- The home-screen app's splash colours and icons (`manifest-family-events.json`) and the site's left menu.
- A redesign of `/Camping`, `/FamilyNotes` or `/Sports`.
