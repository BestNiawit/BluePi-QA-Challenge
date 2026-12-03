*** Settings ***
Documentation       Filters and routing.
...                 Covers TC-FLT-01 to 07. Starting state: Buy milk completed, two active.

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_FLT_01 Active filter shows only active todos
    [Tags]    regression    smoke    todo    test_id:tc-flt-01    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_page.Click Filter    Active
    todo_page.Verify Todo Titles Are    Pay electricity bill    Book dentist

TC_FLT_02 Completed filter shows only completed todos
    [Tags]    regression    todo    test_id:tc-flt-02    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_page.Click Filter    Completed
    todo_page.Verify Todo Titles Are    Buy milk

TC_FLT_03 All filter shows every todo again
    [Tags]    regression    todo    test_id:tc-flt-03    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_page.Click Filter    Completed
    todo_page.Click Filter    All
    todo_page.Verify Todo Titles Are    Buy milk    Pay electricity bill    Book dentist

TC_FLT_04 Only the current filter is highlighted
    [Tags]    regression    todo    test_id:tc-flt-04    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    FOR    ${name}    IN    Active    Completed    All
        todo_page.Click Filter    ${name}
        todo_page.Verify Filter Is Selected    ${name}
    END

TC_FLT_05 Filter is reflected in the URL
    [Tags]    regression    todo    test_id:tc-flt-05    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_page.Click Filter    Active
    todo_page.Verify Url Ends With Route    active
    todo_page.Verify Filter Is Selected    Active

TC_FLT_06 Completing a todo in the Active view hides it
    [Tags]    regression    todo    test_id:tc-flt-06    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_page.Click Filter    Active
    todo_page.Click Todo Checkbox    Book dentist
    todo_page.Verify Todo Titles Are    Pay electricity bill
    todo_page.Verify Items Left Counter Is    1

TC_FLT_07 Browser back returns to the previous filter
    [Tags]    regression    todo    test_id:tc-flt-07    positive    web
    todo_feature_keywords.User Has One Completed And Two Active Todos
    todo_page.Click Filter    Active
    todo_page.Click Filter    Completed
    todo_feature_keywords.User Goes Back In Browser History
    todo_page.Verify Filter Is Selected    Active
    todo_page.Verify Todo Titles Are    Pay electricity bill    Book dentist
