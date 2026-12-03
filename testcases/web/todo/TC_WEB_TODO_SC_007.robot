*** Settings ***
Documentation       Counter and persistence.
...                 Covers TC-CNT-01, 02 and TC-PER-01, 02. CNT-02 and PER-01 are known gaps (tag known_issue).

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_CNT_01 Counter says 0 items
    [Tags]    regression    todo    test_id:tc-cnt-01    boundary    web
    todo_feature_keywords.User Adds Todos    a    b
    todo_feature_keywords.User Completes Todos    a    b
    todo_page.Verify Items Left Counter Is    0

TC_CNT_01 Counter says 1 item
    [Tags]    regression    todo    test_id:tc-cnt-01    boundary    web
    todo_feature_keywords.User Adds Todos    a    b
    todo_feature_keywords.User Completes Todos    b
    todo_page.Verify Items Left Counter Is    1

TC_CNT_01 Counter says 2 items
    [Tags]    regression    todo    test_id:tc-cnt-01    boundary    web
    todo_feature_keywords.User Adds Todos    a    b
    todo_page.Verify Items Left Counter Is    2

TC_CNT_02 Counter number is wrapped in strong
    [Documentation]    TodoMVC spec, Counter. KNOWN ISSUE: plain text in this build.
    [Tags]    regression    todo    test_id:tc-cnt-02    positive    web    known_issue
    todo_feature_keywords.User Adds Todos    a
    todo_page.Verify Counter Number Is Bold    1

TC_PER_01 Todos survive a page reload
    [Documentation]    TodoMVC spec, Persistence: todos are saved to localStorage.
    ...    KNOWN ISSUE: this build keeps todos in memory only; a reload empties the list.
    [Tags]    regression    todo    test_id:tc-per-01    positive    web    known_issue
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_feature_keywords.User Reloads The Page
    todo_page.Verify Todo Titles Are    Buy milk    Pay electricity bill    Book dentist
    todo_page.Verify Todo Is Completed    Buy milk

TC_PER_02 Selected filter survives a page reload
    [Documentation]    The hash route keeps the filter. A todo is added after reload because todos themselves are not persisted (TC_PER_01).
    [Tags]    regression    todo    test_id:tc-per-02    positive    web
    todo_feature_keywords.User Adds Todos    a
    todo_page.Click Filter    Completed
    todo_feature_keywords.User Reloads The Page
    todo_feature_keywords.User Adds Todos    b
    todo_page.Verify Url Ends With Route    completed
    todo_page.Verify Filter Is Selected    Completed
    todo_page.Verify Todo Count Is    0
