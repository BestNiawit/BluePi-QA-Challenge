*** Settings ***
Documentation       Complete todo and mark all.
...                 Covers TC-CMP-01 to 05.

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_CMP_01 Mark a todo as completed
    [Documentation]    Only that row is completed and the counter goes down by one.
    [Tags]    regression    smoke    todo    test_id:tc-cmp-01    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Click Todo Checkbox    Buy milk
    todo_page.Verify Todo Is Completed    Buy milk
    todo_page.Verify Todo Is Active    Pay electricity bill
    todo_page.Verify Items Left Counter Is    2

TC_CMP_02 Unmark a completed todo
    [Documentation]    Ticking twice returns the todo to active.
    [Tags]    regression    todo    test_id:tc-cmp-02    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_feature_keywords.User Completes Todos    Buy milk    Buy milk
    todo_page.Verify Todo Is Active    Buy milk
    todo_page.Verify Items Left Counter Is    3

TC_CMP_03 Toggle all marks every todo completed
    [Documentation]    Mark-all completes everything, counter is 0.
    [Tags]    regression    todo    test_id:tc-cmp-03    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Click Toggle All
    FOR    ${title}    IN    @{TC_TODO_COMMON['three_todos']}
        todo_page.Verify Todo Is Completed    ${title}
    END
    todo_page.Verify Items Left Counter Is    0

TC_CMP_04 Toggle all twice makes every todo active again
    [Documentation]    Second click reverts all.
    [Tags]    regression    todo    test_id:tc-cmp-04    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Click Toggle All
    todo_page.Click Toggle All
    FOR    ${title}    IN    @{TC_TODO_COMMON['three_todos']}
        todo_page.Verify Todo Is Active    ${title}
    END
    todo_page.Verify Items Left Counter Is    3

TC_CMP_05 Toggle all follows the state of individual todos
    [Documentation]    Ticking every row checks toggle-all; unticking one unchecks it.
    [Tags]    regression    todo    test_id:tc-cmp-05    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_feature_keywords.User Completes Todos    @{TC_TODO_COMMON['three_todos']}
    todo_page.Verify Toggle All Is Checked
    todo_page.Click Todo Checkbox    Book dentist
    todo_page.Verify Toggle All Is Unchecked
