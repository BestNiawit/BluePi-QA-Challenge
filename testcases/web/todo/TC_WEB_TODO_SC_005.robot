*** Settings ***
Documentation       Delete todo and clear completed.
...                 Covers TC-DEL-01 to 04.

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_DEL_01 Delete a todo with the x button
    [Documentation]    Row removed, counter updated.
    [Tags]    regression    smoke    todo    test_id:tc-del-01    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Click Delete Button    Pay electricity bill
    todo_page.Verify Todo Titles Are    Buy milk    Book dentist
    todo_page.Verify Items Left Counter Is    2

TC_DEL_02 Deleting the last todo returns to the empty state
    [Documentation]    Main section and footer hide again.
    [Tags]    regression    todo    test_id:tc-del-02    positive    web
    todo_feature_keywords.User Adds Todos    Only one
    todo_page.Click Delete Button    Only one
    todo_feature_keywords.Todo List Should Be Empty

TC_DEL_03 Clear completed removes only completed todos
    [Documentation]    Button appears only when something is completed, and removes only those.
    [Tags]    regression    todo    test_id:tc-del-03    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Verify Clear Completed Is Hidden
    todo_feature_keywords.User Completes Todos    Buy milk    Book dentist
    todo_page.Verify Clear Completed Is Visible
    todo_page.Click Clear Completed
    todo_page.Verify Todo Titles Are    Pay electricity bill
    todo_page.Verify Clear Completed Is Hidden

TC_DEL_04 Toggle all is reset after clear completed
    [Documentation]    After clearing everything and adding a new todo, toggle-all is unchecked.
    [Tags]    regression    todo    test_id:tc-del-04    boundary    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Click Toggle All
    todo_page.Click Clear Completed
    todo_feature_keywords.User Adds Todos    New after clear
    todo_page.Verify Toggle All Is Unchecked
