*** Settings ***
Documentation       Edit todo.
...                 Covers TC-EDT-01 to 07. TC-EDT-06 is a known gap in this build (tag known_issue).

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_EDT_01 Double click opens the editor with the current title
    [Documentation]    Row enters editing mode, editor focused and pre-filled, checkbox hidden.
    [Tags]    regression    todo    test_id:tc-edt-01    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Double Click Todo Label    Buy milk
    todo_page.Verify Editor Is Open With Text    Buy milk

TC_EDT_02 Edit is saved with Enter
    [Documentation]    New title saved, editor closed.
    [Tags]    regression    smoke    todo    test_id:tc-edt-02    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_feature_keywords.User Edits Todo    Buy milk    ${TC_TODO_SC_003['new_title']}
    todo_page.Verify Todo Titles Are    Buy oat milk    Pay electricity bill    Book dentist
    todo_page.Verify No Todo Is In Edit Mode

TC_EDT_03 Edit is saved on blur
    [Documentation]    Clicking away saves the change.
    [Tags]    regression    todo    test_id:tc-edt-03    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_feature_keywords.User Edits Todo    Buy milk    ${TC_TODO_SC_003['new_title']}    commit=blur
    todo_page.Verify Todo Titles Are    Buy oat milk    Pay electricity bill    Book dentist

TC_EDT_04 Edited title is trimmed
    [Documentation]    Spaces around the new title are removed.
    [Tags]    regression    todo    test_id:tc-edt-04    boundary    web
    todo_feature_keywords.User Has Three Active Todos
    todo_feature_keywords.User Edits Todo    Buy milk    ${TC_TODO_SC_003['padded_title']}
    todo_page.Verify Todo Titles Are    Buy oat milk    Pay electricity bill    Book dentist

TC_EDT_05 Clearing the title deletes the todo
    [Documentation]    Empty and spaces-only both delete the row.
    [Tags]    regression    todo    test_id:tc-edt-05    boundary    web
    FOR    ${blank}    IN    ${EMPTY}    ${SPACE * 4}
        todo_feature_keywords.User Adds Todos    Buy milk    Keep me
        todo_feature_keywords.User Edits Todo    Buy milk    ${blank}
        todo_page.Verify Todo Titles Are    Keep me
        todo_page.Click Delete Button    Keep me
    END

TC_EDT_06 Escape discards the change
    [Documentation]    TodoMVC spec, Editing: Escape leaves edit mode and discards changes.
    ...    KNOWN ISSUE: this build ignores Escape; the editor stays open and a later blur saves the half-typed text.
    [Tags]    regression    todo    test_id:tc-edt-06    negative    web    known_issue
    todo_feature_keywords.User Has Three Active Todos
    todo_feature_keywords.User Edits Todo    Buy milk    ${TC_TODO_SC_003['discarded_title']}    commit=Escape
    todo_page.Verify No Todo Is In Edit Mode
    todo_page.Verify Todo Titles Are    Buy milk    Pay electricity bill    Book dentist

TC_EDT_07 Editing keeps the completed state
    [Documentation]    A completed todo stays completed after rename.
    [Tags]    regression    todo    test_id:tc-edt-07    positive    web
    todo_feature_keywords.User Has Three Active Todos
    todo_page.Click Todo Checkbox    Buy milk
    todo_feature_keywords.User Edits Todo    Buy milk    ${TC_TODO_SC_003['new_title']}
    todo_page.Verify Todo Is Completed    Buy oat milk
    todo_page.Verify Items Left Counter Is    2
