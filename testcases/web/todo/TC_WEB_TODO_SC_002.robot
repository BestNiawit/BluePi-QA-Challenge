*** Settings ***
Documentation       Add todo - input variants (data-driven).
...                 Covers TC-ADD-03, 05, 06, 07. One row = one test, so each variant is reported on its own.

Resource            ${CURDIR}/../../../resources/imports.robot

Suite Setup         browser_keywords.Open Browser Session
Suite Teardown      browser_keywords.Teardown Browser Session
Test Setup          browser_keywords.Open Fresh Todo App
Test Teardown       browser_keywords.Close Todo App


*** Test Cases ***
TC_ADD_03 Empty input is ignored
    [Tags]    regression    todo    test_id:tc-add-03    negative    web
    [Template]    Blank Input Should Not Create A Todo
    ${TC_TODO_SC_001['blank_inputs']['empty']}

TC_ADD_03 Spaces only input is ignored
    [Tags]    regression    todo    test_id:tc-add-03    negative    web
    [Template]    Blank Input Should Not Create A Todo
    ${TC_TODO_SC_001['blank_inputs']['spaces']}

TC_ADD_05 Thai text is kept as typed
    [Tags]    regression    todo    test_id:tc-add-05    boundary    web
    [Template]    Title Should Be Kept As Typed
    ${TC_TODO_SC_001['text_variants']['thai']}

TC_ADD_05 Emoji is kept as typed
    [Tags]    regression    todo    test_id:tc-add-05    boundary    web
    [Template]    Title Should Be Kept As Typed
    ${TC_TODO_SC_001['text_variants']['emoji']}

TC_ADD_05 Symbols are kept as typed
    [Tags]    regression    todo    test_id:tc-add-05    boundary    web
    [Template]    Title Should Be Kept As Typed
    ${TC_TODO_SC_001['text_variants']['symbols']}

TC_ADD_05 Digits only title is kept as typed
    [Tags]    regression    todo    test_id:tc-add-05    boundary    web
    [Template]    Title Should Be Kept As Typed
    ${TC_TODO_SC_001['text_variants']['numbers_only']}

TC_ADD_06 Script tag is shown as text and not executed
    [Tags]    regression    todo    test_id:tc-add-06    security    web
    [Template]    Markup Should Be Rendered As Plain Text
    ${TC_TODO_SC_001['markup_inputs']['script_tag']}

TC_ADD_06 Image onerror payload is shown as text and not executed
    [Tags]    regression    todo    test_id:tc-add-06    security    web
    [Template]    Markup Should Be Rendered As Plain Text
    ${TC_TODO_SC_001['markup_inputs']['img_onerror']}

TC_ADD_06 Bold tag is shown as text
    [Tags]    regression    todo    test_id:tc-add-06    security    web
    [Template]    Markup Should Be Rendered As Plain Text
    ${TC_TODO_SC_001['markup_inputs']['bold_tag']}

TC_ADD_07 Very long title is stored in full
    [Tags]    regression    todo    test_id:tc-add-07    boundary    web
    [Template]    Long Title Should Be Stored In Full
    ${TC_TODO_SC_001['long_title_length']}


*** Keywords ***
Blank Input Should Not Create A Todo
    [Documentation]    Submit a blank title; nothing is added.
    [Arguments]    ${blank}
    todo_feature_keywords.User Adds Todos    ${blank}
    todo_feature_keywords.Todo List Should Be Empty

Title Should Be Kept As Typed
    [Documentation]    Submit a title; it is shown exactly as typed.
    [Arguments]    ${title}
    todo_feature_keywords.User Adds Todos    ${title}
    todo_page.Verify Todo Titles Are    ${title}

Markup Should Be Rendered As Plain Text
    [Documentation]    Submit HTML; it shows as text, never runs, never becomes an element.
    [Arguments]    ${payload}
    todo_feature_keywords.User Adds Todos    ${payload}
    todo_page.Verify First Todo Shows Plain Text    ${payload}

Long Title Should Be Stored In Full
    [Documentation]    Submit a title of the given extra length; nothing is cut.
    [Arguments]    ${length}
    ${tail}=    BuiltIn.Evaluate    "x" * int(${length})
    ${title}=    BuiltIn.Set Variable    Long title ${tail}
    todo_feature_keywords.User Adds Todos    ${title}
    todo_page.Verify Todo Titles Are    ${title}
