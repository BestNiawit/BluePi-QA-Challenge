# TodoMVC (React) – Automation Test Cases

Source of truth for behaviour: the [TodoMVC app spec](https://github.com/tastejs/todomvc/blob/master/app-spec.md).
Each row maps to a Robot test whose name starts with the ID (`TC_ADD_01 Add a single todo`) and carries the tag
`test_id:tc-add-01`, so a failing test in `report.html` points straight back to this table, and
`robot --include test_id:tc-add-01 testcases` runs exactly one case.

| Suite | Cases |
|---|---|
| `testcases/web/todo/TC_WEB_TODO_SC_001.robot` | Add todo – basic |
| `testcases/web/todo/TC_WEB_TODO_SC_002.robot` | Add todo – input variants (data-driven) |
| `testcases/web/todo/TC_WEB_TODO_SC_003.robot` | Complete / mark all |
| `testcases/web/todo/TC_WEB_TODO_SC_004.robot` | Edit |
| `testcases/web/todo/TC_WEB_TODO_SC_005.robot` | Delete / clear completed |
| `testcases/web/todo/TC_WEB_TODO_SC_006.robot` | Filters and routing |
| `testcases/web/todo/TC_WEB_TODO_SC_007.robot` | Counter and persistence |

## How the cases were chosen

1. Walked the spec section by section (New todo, Mark all, Item, Editing, Counter, Clear completed, Persistence, Routing).
2. For each rule, wrote one positive case, then the boundaries that break it most often: blank input, whitespace, very long text, non-ASCII text, markup.
3. Added cases where two features meet, because that is where state bugs usually hide: editing a completed item, completing an item while a filter is active, toggle-all after clear completed.
4. Kept out things that automation does badly or that add no signal here: visual styling, hover colours, cross-browser pixel layout. Those stay in a short manual checklist (bottom of this file).

Priority: **P1** = core flow, breaks the product if it fails (also tagged `smoke`). **P2** = important rule. **P3** = edge case / robustness.

## Add todo

| ID | Scenario | Expected | Priority |
|---|---|---|---|
| TC-ADD-01 | Type a title, press Enter | Item appears, input cleared, counter = 1 | P1 smoke |
| TC-ADD-02 | Add three items | Shown in the order they were added | P2 |
| TC-ADD-03 | Submit empty / spaces only / tab | Nothing is added, list stays hidden | P2 |
| TC-ADD-04 | Title with leading/trailing spaces | Saved trimmed | P2 |
| TC-ADD-05 | Thai, emoji, symbols, mixed case, digits only | Saved exactly as typed | P3 |
| TC-ADD-06 | `<script>`, `<img onerror>`, `<b>` as title | Shown as plain text, nothing executes, no element injected | P2 |
| TC-ADD-07 | 500+ character title | Saved in full | P3 |
| TC-ADD-08 | Same title twice | Both items kept | P3 |
| TC-ADD-09 | Page load | New-todo input is focused, placeholder correct | P3 |
| TC-ADD-10 | Empty list | Main section and footer hidden | P2 |

## Complete todo

| ID | Scenario | Expected | Priority |
|---|---|---|---|
| TC-CMP-01 | Tick one item | `completed` class on that item only, counter −1 | P1 smoke |
| TC-CMP-02 | Tick then untick | Back to active, counter restored | P2 |
| TC-CMP-03 | Click toggle-all | Every item completed, counter = 0 | P2 |
| TC-CMP-04 | Click toggle-all twice | Every item active again | P2 |
| TC-CMP-05 | Tick each item one by one, then untick one | Toggle-all checks itself, then unchecks | P2 |

## Edit todo

| ID | Scenario | Expected | Priority |
|---|---|---|---|
| TC-EDT-01 | Double-click a title | `editing` class, editor focused with current text, checkbox hidden | P2 |
| TC-EDT-02 | Change text, press Enter | New title saved, leaves edit mode | P1 smoke |
| TC-EDT-03 | Change text, click away (blur) | New title saved | P2 |
| TC-EDT-04 | Edit with surrounding spaces | Saved trimmed | P3 |
| TC-EDT-05 | Clear text (empty or spaces), press Enter | Item is deleted | P2 |
| TC-EDT-06 | Change text, press Escape | Change discarded, leaves edit mode – **known issue** | P2 |
| TC-EDT-07 | Edit a completed item | Stays completed | P3 |

## Delete / clear

| ID | Scenario | Expected | Priority |
|---|---|---|---|
| TC-DEL-01 | Hover, click × | Item removed, counter updated | P1 smoke |
| TC-DEL-02 | Delete the only item | Main and footer hidden | P2 |
| TC-DEL-03 | Clear completed with mixed items | Only completed removed; button visible only when something is completed | P2 |
| TC-DEL-04 | Toggle-all, clear completed, add new | Toggle-all is unchecked | P3 |

## Filters and routing

| ID | Scenario | Expected | Priority |
|---|---|---|---|
| TC-FLT-01 | Click Active | Only active items | P1 smoke |
| TC-FLT-02 | Click Completed | Only completed items | P2 |
| TC-FLT-03 | Completed → All | Everything again | P2 |
| TC-FLT-04 | Click each filter | Only that link has `selected` | P3 |
| TC-FLT-05 | Click Active | URL is `#/active`, link highlighted | P2 |
| TC-FLT-06 | In Active view, tick an item | Item disappears from the view | P2 |
| TC-FLT-07 | Active → Completed → browser Back | Back on Active with the right items | P3 |

## Counter and persistence

| ID | Scenario | Expected | Priority |
|---|---|---|---|
| TC-CNT-01 | 0, 1, 2 active items | "0 items", "1 item", "2 items" | P2 |
| TC-CNT-02 | Counter markup | Number wrapped in `<strong>` – **known issue** | P3 |
| TC-PER-01 | Add items, tick one, reload | Items and states restored – **known issue** | P2 |
| TC-PER-02 | Select Completed, reload | Filter still Completed | P3 |

## Findings from the run

The React build currently deployed does not implement three things the TodoMVC spec asks for. The tests stay in the
suite with the tag `known_issue` and the run uses `--skiponfailure known_issue`. That way:

- the report shows each gap as SKIP with the real failure message, every run, so nobody forgets it;
- the pipeline stays green for everything else, so a new failure is not hidden behind old ones;
- the day the gap is fixed the test simply passes, and the tag can be removed.

| ID | Spec says | Build does | Impact |
|---|---|---|---|
| TC-PER-01 | Persist todos to localStorage | Nothing is saved; reload empties the list | High – user loses data |
| TC-EDT-06 | Escape cancels the edit | Escape does nothing; blur then saves the half-typed text | Medium |
| TC-CNT-02 | Counter number inside `<strong>` | Plain text, and the label reads "items left!" | Low – cosmetic |

## Manual checklist (not automated on purpose)

- Look and feel against the reference design, focus outlines, hover state of the × button.
- Keyboard-only use and screen reader labels (quick pass with VoiceOver / NVDA).
- Mobile Safari and Chrome on a real phone: tap targets, double-tap to edit.
