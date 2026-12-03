# BluePi QA Challenge

Automation for the BluePi QA challenge, written with Robot Framework.

- `testcases/web` - TodoMVC (React) tests for Part 2
- `testcases/api` - API tests for the registration flow in Part 1, run against a small stub
- `load_test` - k6 script for Part 3

## What's covered

The challenge only gives the URL, so expected behaviour for TodoMVC comes from the
[TodoMVC app spec](https://github.com/tastejs/todomvc/blob/master/app-spec.md), the doc every TodoMVC version is supposed to follow.
Full list with priority is in [docs/TEST_CASES.md](docs/TEST_CASES.md).

TodoMVC (45 tests)

- Add: add/order, trim spaces, empty or spaces only is ignored, Thai/emoji/symbols, HTML/script in title shows as text, very long title
- Complete: mark/unmark one item, toggle all, toggle all follows the items
- Edit: double click, save with Enter and on blur, empty title deletes the item, Escape cancels, keeps completed state
- Delete: x button, clear completed, back to empty state
- Filter: All/Active/Completed, URL `#/active` `#/completed`, browser back, completing an item inside Active view
- Counter and persistence: 0 items / 1 item / 2 items, data still there after reload

Registration API (34 tests, against the stub, same IDs as the Part 1 sheet)

- Phone: new/registered number, formats, invalid number, OTP resend limit
- OTP: correct/wrong, format, expired, lock after 5 tries, replay, wrong ref code
- Identity: citizen ID checksum, laser code, Thai name, birth date, age under 20, ID already used, calling out of order
- Bank: supported banks, account length per bank, account must be the same person, bank down
- Register: full happy path, missing steps, double submit

## Setup

You need Python 3.11+ (`robotframework-browser` 21.x doesn't install on 3.10; CI uses 3.12) and
Node.js 18+ (Browser library runs Playwright on Node).

```bash
git clone https://github.com/BestNiawit/BluePi-QA-Challenge.git
cd BluePi-QA-Challenge

python3.12 -m venv .venv         # any 3.11+; check with: python3 --version
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
rfbrowser init chromium          # first time only, downloads the browser
```

Always activate the venv before running. If you get `No module named 'Browser'`, `robot` is coming from
your global Python instead of `.venv` (check with `which robot`).

### Chromium crashes on macOS

On some macOS versions the Chromium that `rfbrowser init` downloads dies after a couple of tests
(`Target page, context or browser has been closed`, with `icudtl.dat not found in bundle` in the log).
Use your installed Google Chrome instead via `BROWSER_PATH`:

```bash
robot --variable ENV:prod --skiponfailure known_issue \
  --variable "BROWSER_PATH:/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --outputdir results testcases/web
```

The same `--variable BROWSER_PATH:...` works with `pabot` and every command below.

## Run

```bash
# everything, using the local copy of TodoMVC + API stub
pabot --processes 4 --variable ENV:mock --skiponfailure known_issue --outputdir results testcases

# TodoMVC on the real site
robot --variable ENV:prod --skiponfailure known_issue --outputdir results testcases/web

# smoke only
robot --variable ENV:mock --include smoke --outputdir results testcases

# one case
robot --variable ENV:mock --include test_id:tc-edt-02 --outputdir results testcases

# see the browser
robot --variable ENV:mock --variable HEADLESS:False testcases/web
```

Report is at `results/report.html`.

`ENV:mock` serves `app_under_test/` (same build as todomvc.com, copied from
[tastejs/todomvc](https://github.com/tastejs/todomvc)) and starts the registration stub, so it works offline.
CI uses this one. `ENV:prod` points to todomvc.com.

## Result

Last run (2026-12-03, macOS, Python 3.12, Google Chrome via `BROWSER_PATH`):

| Run | Command | Tests | Pass | Fail | Skipped |
| --- | --- | ---: | ---: | ---: | ---: |
| Mock, everything (web + API) | `pabot --processes 4 --variable ENV:mock ... testcases` | 79 | 76 | 0 | 3 |
| Prod, TodoMVC on todomvc.com | `robot --variable ENV:prod ... testcases/web` | 45 | 42 | 0 | 3 |

The 3 skipped ones are real bugs in the React TodoMVC build (it doesn't follow the
[app spec](https://github.com/tastejs/todomvc/blob/master/app-spec.md) here). They're tagged `known_issue` so they show up in
the report with the error but don't break the pipeline:

- TC_PER_01 - todos disappear after refresh (spec says save to localStorage)
- TC_EDT_06 - Escape doesn't cancel editing
- TC_CNT_02 - counter number isn't in `<strong>`

## Structure

```text
testcases/            test suites, one file per feature
keywords/
  web/page/           page keywords, one action or one check each
  web/feature/        user flows built from page keywords
  api/                registration API keywords
  common/             browser open/close
resources/
  imports.robot       the only import a web suite needs
  locators/           all selectors
  testdata/           test data (yaml)
config/environments/  mock / prod
tooling/Library/      python helpers: config loader, local server, API stub
docs/TEST_CASES.md    TodoMVC test cases
```

Selectors use `data-testid` where possible. There are no sleeps; Browser library waits and retries
assertions by itself, and every test gets a fresh browser context so they can run in parallel.

## Registration API stub

The endpoints in the brief aren't reachable, so `tooling/Library/registration_stub.py` fakes them using
the rules from my Part 1 test cases. Test IDs match the test case sheet (`REG-PHN-01`, ...).
Things I assumed and would confirm with the PO: OTP 6 digits / 5 min / locked after 5 wrong tries,
minimum age 20, one ID card per account, GSB account number is 12 digits.

## CI

- `ci.yml` - robocop + robotidy, smoke, then the full run on mock
- `nightly-prod.yml` - TodoMVC against the real site

Both only run manually for now (Actions > Run workflow). The push / PR / schedule triggers are
commented out at the top of each file.
