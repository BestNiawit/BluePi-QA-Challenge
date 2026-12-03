*** Settings ***
Documentation       Add todo - basic behaviour.
...                 Covers TC-ADD-01, 02, 04, 08, 09, 10 in docs/TEST_CASES.md.

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_ADD_01 Add a single todo
    [Documentation]    Item appears, input is cleared, counter shows 1 item left.
    [Tags]    regression    smoke    todo    test_id:tc-add-01    positive    web
    todo_feature_keywords.User Adds Todos    ${TC_TODO_SC_001['single']}
    todo_page.Verify Todo Titles Are    ${TC_TODO_SC_001['single']}
    todo_page.Verify New Todo Input Is Empty
    todo_page.Verify Items Left Counter Is    1

TC_ADD_02 New todos are appended in the order they were added
    [Documentation]    Three todos keep their order.
    [Tags]    regression    todo    test_id:tc-add-02    positive    web
    todo_feature_keywords.User Adds Todos    @{TC_TODO_SC_001['ordered']}
    todo_page.Verify Todo Titles Are    @{TC_TODO_SC_001['ordered']}
    todo_page.Verify Items Left Counter Is    3

TC_ADD_04 Title is trimmed
    [Documentation]    Leading and trailing spaces are removed.
    [Tags]    regression    todo    test_id:tc-add-04    boundary    web
    todo_feature_keywords.User Adds Todos    ${TC_TODO_SC_001['padded']}
    todo_page.Verify Todo Titles Are    Buy milk

TC_ADD_08 Duplicate titles are allowed
    [Documentation]    Two todos with the same title are both kept.
    [Tags]    regression    todo    test_id:tc-add-08    boundary    web
    todo_feature_keywords.User Adds Todos    Buy milk    Buy milk
    todo_page.Verify Todo Titles Are    Buy milk    Buy milk
    todo_page.Verify Items Left Counter Is    2

TC_ADD_09 New todo input is focused on page load
    [Documentation]    Input has focus and the expected placeholder.
    [Tags]    regression    todo    test_id:tc-add-09    positive    web
    todo_page.Verify New Todo Input Is Focused

TC_ADD_10 Main section and footer are hidden when the list is empty
    [Documentation]    Empty state.
    [Tags]    regression    todo    test_id:tc-add-10    positive    web
    todo_feature_keywords.Todo List Should Be Empty
