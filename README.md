# BluePi QA Challenge

Automation for the BluePi QA challenge, written with Robot Framework.

- `testcases/web` - TodoMVC (React) tests for Part 2
- `testcases/api` - API tests for the registration flow in Part 1, run against a small stub
- `load_test` - k6 script for Part 3

## Setup

You need Python 3.10+ and Node.js 18+ (Browser library runs Playwright on Node).

```bash
git clone https://github.com/BestNiawit/BluePi-QA-Challenge.git
cd BluePi-QA-Challenge

python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
rfbrowser init chromium          # first time only, downloads the browser
```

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

Last run: 79 tests, 76 pass, 3 skipped.

The 3 skipped ones are real bugs in the React TodoMVC build. They're tagged `known_issue` so they show up in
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
