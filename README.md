# TodoMVC (React) – Test Automation with Robot Framework

UI regression for [React • TodoMVC](https://todomvc.com/examples/react/dist/) built with
**Robot Framework + Browser library (Playwright)** in a Page Object structure, plus an API suite for the
registration flow from Part 1 of the challenge.

```
Web  : 45 tests  → 42 passed, 3 skipped (known issues of the site, not of the tests)
API  : 34 tests  → 34 passed
All  : 79 tests in ~26 s with pabot --processes 4
```

The 3 skipped tests are real gaps between this React build and the TodoMVC spec: todos are not saved on reload,
Escape does not cancel an edit, and the counter number is not in `<strong>`. See
[docs/TEST_CASES.md](docs/TEST_CASES.md#findings-from-the-run).

---

## 1. Set up a machine from zero

You need **Python 3.10+**, **Node.js 18+** (the Browser library runs Playwright on Node) and **Git**.

### macOS

```bash
brew install python@3.12 node git          # skip what you already have

git clone <this-repo-url> todomvc-robot-automation
cd todomvc-robot-automation

python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

rfbrowser init chromium                    # downloads Playwright + Chromium, one time (~150 MB)
```

### Windows (PowerShell)

```powershell
winget install Python.Python.3.12 OpenJS.NodeJS.LTS Git.Git
git clone <this-repo-url> todomvc-robot-automation
cd todomvc-robot-automation
py -3 -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
rfbrowser init chromium
```

### Linux

Same as macOS with your package manager. On a bare server also run `npx playwright install-deps chromium`.

Check that it works (5 smoke tests, a few seconds):

```bash
robot --include smoke --outputdir results testcases/web
```

Open `results/report.html` for the summary and `results/log.html` for every step, with a screenshot on each failure.

## 2. Run

| What | Command |
|---|---|
| Web suite against the live site | `robot --skiponfailure known_issue --outputdir results testcases/web` |
| Same, against the bundled offline copy | add `--variable ENV:local` |
| Everything in parallel (web + API) | `pabot --processes 4 --variable ENV:local --skiponfailure known_issue --outputdir results testcases` |
| Smoke only | `robot --include smoke --outputdir results testcases` |
| One test case by ID | `robot --include test_id:tc-edt-02 testcases` |
| See the browser | add `--variable HEADLESS:False` |
| Firefox / WebKit | add `--variable BROWSER:firefox` (after `rfbrowser init firefox`) |
| Use a Chrome already on the machine | add `--variable BROWSER_PATH:/path/to/chrome` |
| Lint and format check | `robocop check testcases keywords resources` and `robotidy --check testcases keywords resources` |

`ENV` picks a file in `config/environments/`:

| ENV | web.base_url | api.base_url |
|---|---|---|
| `prod` (default) | https://todomvc.com/examples/react/dist/ | none (registration API is not public) → local stub |
| `local` | `auto` = serve `app_under_test/` on a free port | `auto` = start the local stub |

`app_under_test/` is the same production build that todomvc.com serves, taken from the official
[tastejs/todomvc](https://github.com/tastejs/todomvc/tree/master/examples/react/dist) repo (MIT licence).
CI runs against it so a red build means *our* change broke something, not the internet; the nightly job runs
against the live site to catch changes we did not make.

## 3. Structure

```
.
├── config/environments/          # one YAML per environment (base URLs)
├── resources/
│   ├── imports.robot             # the only file a web suite imports
│   ├── api_imports.robot         # the only file an API suite imports
│   ├── variables.robot           # browser, timeouts, defaults (override with --variable)
│   ├── locators/todo_locator.robot
│   └── testdata/testdata.yaml    # test data per suite
├── keywords/
│   ├── common/browser_keywords.robot       # open/close browser and context, screenshots
│   ├── web/page/todo_page.robot            # page level: one action or one check
│   ├── web/feature/todo_feature_keywords.robot   # feature level: what a user does
│   └── api/registration_api_keywords.robot       # bonus: one keyword per endpoint
├── testcases/
│   ├── web/todo/TC_WEB_TODO_SC_00x.robot   # one suite per feature
│   └── api/registration/TC_API_REG_SC_00x.robot  # bonus
├── tooling/Library/              # small Python libraries: config loader, local server, API stub, schema check
├── app_under_test/               # offline copy of the React TodoMVC build
├── load_test/                    # bonus: k6 script for the Part 3 approach
├── docs/TEST_CASES.md            # test design, IDs, priorities, findings
└── .github/workflows/            # lint + regression (smoke first, then parallel full run)
```

How the layers talk to each other:

```
test case  ──calls──▶  feature keyword  ──calls──▶  page keyword  ──uses──▶  locator
"User Edits Todo"       Double Click, Replace,       Browser.Fill Text     ${TODO_EDIT_INPUT_LOCATOR}
                        Commit With Key
```

- **Test cases** read like the spec and hold no selectors and no waits.
- **Feature keywords** (`User …`) are journeys made of page keywords, reused across suites.
- **Page keywords** (`Click …`, `Input …`, `Verify …`) do exactly one thing on screen.
- **Locators** live in one file. When the UI changes, this is the file that changes.
- **Every keyword call is fully qualified** (`todo_page.Verify Todo Titles Are`), so you can tell where a keyword lives
  without searching, and two files can never clash on a name.

## 4. Design decisions

**Why the Browser library and not SeleniumLibrary.** Browser waits for an element to be ready before every action
and retries every assertion (`Get Text  ==  …`) until it passes or times out. The suite has no `Sleep` and no
explicit waits apart from page load, which is the main reason it is not flaky. It also starts a fresh browser
context per test in milliseconds, so tests are isolated and run in parallel with pabot. SeleniumLibrary would work,
but needs explicit `Wait Until …` around most steps and a driver that matches the browser version.

**Selectors.** `data-testid` first (they exist for tests and do not change with styling), then the classes the
TodoMVC spec itself defines (`completed`, `editing`, `selected`). No positional XPath.

**Test data** sits in `resources/testdata/testdata.yaml`, not in the tests. Input variants (blank, Thai, emoji,
markup, long text) are a data-driven suite with `[Template]`, one row per test so each variant has its own result.

**Known issues** are tagged `known_issue` and run with `--skiponfailure known_issue`: the report shows the gap and
the real error every run, the pipeline stays green for everything else, and when the gap is fixed the test just
passes and the tag is removed.

**Traceability.** Test name starts with the ID, and the tag `test_id:<id>` lets you run or filter by it. The same
IDs are in `docs/TEST_CASES.md`, and the API suites use the IDs of the Part 1 test case sheet.

## 5. Adding a test

1. Add a row to `docs/TEST_CASES.md` with the next ID.
2. New element? Add its locator to `resources/locators/todo_locator.robot`.
3. New interaction? Add a page keyword; if it is a multi-step user action, add a feature keyword that uses it.
4. Write the test in the matching suite, name it `<ID> <expected behaviour>`, tag it `test_id:<id>`.
5. Run it 10 times before merging to catch flakiness:
   `for i in $(seq 10); do robot --include test_id:<id> --output NONE --log NONE --report NONE testcases || break; done`
6. `robocop` and `robotidy` must be clean (pre-commit runs both: `pre-commit install` once).

## 6. Bonus – links to the other parts of the challenge

### Registration API suite (Part 1)

The endpoints in Part 1 are not reachable, so `tooling/Library/registration_stub.py` is a small Flask stub that
follows the business rules assumed in the Part 1 test case sheet. `testcases/api/registration/` runs 34 tests
against it, with the same IDs as the sheet (`REG_PHN_01`, `REG_OTP_05`, …). Point `api.base_url` in an environment
file at a real server and the same suites run there.

Besides status codes, every call checks the response envelope from the brief against a JSON schema,
that `code` in the body equals the HTTP status, that citizen ID and account number are masked, that OTP locks after
five wrong tries and cannot be replayed, and that steps cannot be skipped (`bank-check` before `identity-check` is
refused).

Rules assumed in the stub (to confirm with the product owner): OTP is 6 digits, valid 5 minutes, locks after 5 wrong
tries, resend every 60 s; applicant is 20 or older; GSB account numbers are 12 digits, the other banks 10.

### Load test (Part 3)

`load_test/registration_load.js` is a k6 script that steps the request rate up (20 → 50 → 100 req/s) with
pass/fail thresholds on p95/p99 latency and error rate: the "find where latency bends" step from Part 3.

```bash
python tooling/Library/registration_stub.py &
k6 run -e BASE_URL=http://127.0.0.1:5055 load_test/registration_load.js
```

I have not run this script myself: k6 was not available on the machine I built this on.
