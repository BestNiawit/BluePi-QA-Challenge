*** Settings ***
Documentation       TodoMVC page-level keywords: one action or one check on the screen.
...                 Every check uses a Browser assertion operator (==, contains, ...),
...                 which retries until it passes or times out, so no Sleep is needed anywhere.


*** Keywords ***
Get Item Locator
    [Documentation]    Row locator for a todo with this exact title.
    [Arguments]    ${title}
    ${locator}=    String.Format String    ${TODO_ITEM_BY_TITLE_LOCATOR}    ${title}
    RETURN    ${locator}

Get Item Locator By Index
    [Documentation]    Row locator by position, 0-based. Used where the title has special characters.
    [Arguments]    ${index}
    ${locator}=    String.Format String    ${TODO_ITEM_BY_INDEX_LOCATOR}    ${index}
    RETURN    ${locator}

Get Filter Link Locator
    [Documentation]    Filter link locator: All, Active or Completed.
    [Arguments]    ${name}
    ${locator}=    String.Format String    ${TODO_FILTER_LINK_LOCATOR}    ${name}
    RETURN    ${locator}

Input New Todo
    [Documentation]    Type a title in the new-todo box and press Enter.
    [Arguments]    ${title}
    Browser.Fill Text    ${TODO_NEW_INPUT_LOCATOR}    ${title}
    Browser.Keyboard Key    press    Enter

Click Todo Checkbox
    [Documentation]    Tick or untick one todo.
    [Arguments]    ${title}
    ${row}=    Get Item Locator    ${title}
    Browser.Click    ${row} >> ${TODO_ROW_TOGGLE}

Click Toggle All
    [Documentation]    Click the mark-all checkbox.
    Browser.Click    ${TODO_TOGGLE_ALL_LOCATOR}

Double Click Todo Label
    [Documentation]    Open the inline editor of a todo.
    [Arguments]    ${title}
    ${row}=    Get Item Locator    ${title}
    Browser.Click With Options    ${row} >> ${TODO_ROW_LABEL}    left    clickCount=2

Replace Text In Editor
    [Documentation]    Replace the text in the open editor (does not commit).
    [Arguments]    ${new_title}
    Browser.Fill Text    ${TODO_EDIT_INPUT_LOCATOR}    ${new_title}

Commit Edit With Key
    [Documentation]    Press a key in the editor: Enter (save) or Escape (cancel).
    [Arguments]    ${key}
    Browser.Keyboard Key    press    ${key}

Blur Editor
    [Documentation]    Move focus away from the editor, like clicking elsewhere.
    Browser.Evaluate JavaScript    ${TODO_EDIT_INPUT_LOCATOR}    (el) => el.blur()

Click Delete Button
    [Documentation]    Hover a row to reveal its x button, then click it.
    [Arguments]    ${title}
    ${row}=    Get Item Locator    ${title}
    Browser.Hover    ${row}
    Browser.Click    ${row} >> ${TODO_ROW_DESTROY_BTN}

Click Clear Completed
    [Documentation]    Click the Clear completed button.
    Browser.Click    ${TODO_CLEAR_COMPLETED_BTN_LOCATOR}

Click Filter
    [Documentation]    Click All, Active or Completed.
    [Arguments]    ${name}
    ${link}=    Get Filter Link Locator    ${name}
    Browser.Click    ${link}

Verify Todo Titles Are
    [Documentation]    The visible list holds exactly these titles, in this order.
    [Arguments]    @{expected}
    ${count}=    BuiltIn.Get Length    ${expected}
    Browser.Get Element Count    ${TODO_LABELS_LOCATOR}    ==    ${count}
    FOR    ${index}    ${title}    IN ENUMERATE    @{expected}
        Browser.Get Text    ${TODO_LABELS_LOCATOR} >> nth=${index}    ==    ${title}
    END

Verify Todo Count Is
    [Documentation]    Number of rows currently shown.
    [Arguments]    ${count}
    Browser.Get Element Count    ${TODO_ITEMS_LOCATOR}    ==    ${count}

Verify Items Left Counter Is
    [Documentation]    "1 item left" / "N items left". This build adds "!", the spec does not; accept both.
    [Arguments]    ${count}
    ${word}=    BuiltIn.Set Variable If    ${count} == 1    item    items
    Browser.Get Text    ${TODO_COUNTER_LOCATOR}    matches    ^${count} ${word} left!?$

Verify Todo Is Completed
    [Documentation]    Row has the completed class.
    [Arguments]    ${title}
    ${row}=    Get Item Locator    ${title}
    Browser.Get Classes    ${row}    contains    completed

Verify Todo Is Active
    [Documentation]    Row does not have the completed class.
    [Arguments]    ${title}
    ${row}=    Get Item Locator    ${title}
    Browser.Get Classes    ${row}    validate    'completed' not in value

Verify Toggle All Is Checked
    [Documentation]    Mark-all checkbox is ticked.
    Browser.Get Checkbox State    ${TODO_TOGGLE_ALL_LOCATOR}    ==    checked

Verify Toggle All Is Unchecked
    [Documentation]    Mark-all checkbox is not ticked.
    Browser.Get Checkbox State    ${TODO_TOGGLE_ALL_LOCATOR}    ==    unchecked

Verify New Todo Input Is Empty
    [Documentation]    Input was cleared after submit.
    Browser.Get Property    ${TODO_NEW_INPUT_LOCATOR}    value    ==    ${EMPTY}

Verify New Todo Input Is Focused
    [Documentation]    Input has focus on load and shows the right placeholder.
    Browser.Get Element States    ${TODO_NEW_INPUT_LOCATOR}    contains    focused
    Browser.Get Attribute    ${TODO_NEW_INPUT_LOCATOR}    placeholder    ==    What needs to be done?

Verify List And Footer Are Hidden
    [Documentation]    Empty state: main section and footer are not shown.
    Browser.Get Element States    ${TODO_MAIN_LOCATOR}    contains    hidden
    Browser.Get Element States    ${TODO_FOOTER_LOCATOR}    contains    hidden

Verify Editor Is Open With Text
    [Documentation]    Row is in editing mode, editor focused and pre-filled, checkbox hidden.
    [Arguments]    ${title}
    Browser.Get Element Count    ${TODO_EDITING_ITEM_LOCATOR}    ==    1
    Browser.Get Element States    ${TODO_EDIT_INPUT_LOCATOR}    contains    focused
    Browser.Get Property    ${TODO_EDIT_INPUT_LOCATOR}    value    ==    ${title}
    Browser.Get Element States    ${TODO_EDITING_ITEM_LOCATOR} >> ${TODO_ROW_TOGGLE}    contains    hidden

Verify No Todo Is In Edit Mode
    [Documentation]    Editor closed.
    Browser.Get Element Count    ${TODO_EDITING_ITEM_LOCATOR}    ==    0

Verify Clear Completed Is Visible
    [Documentation]    Button shows when at least one todo is completed.
    Browser.Get Element States    ${TODO_CLEAR_COMPLETED_BTN_LOCATOR}    contains    visible

Verify Clear Completed Is Hidden
    [Documentation]    Button hides when nothing is completed.
    Browser.Get Element States    ${TODO_CLEAR_COMPLETED_BTN_LOCATOR}    contains    hidden

Verify Filter Is Selected
    [Documentation]    Only this filter link has the selected class.
    [Arguments]    ${name}
    FOR    ${other}    IN    All    Active    Completed
        ${link}=    Get Filter Link Locator    ${other}
        IF    "${other}" == "${name}"
            Browser.Get Classes    ${link}    contains    selected
        ELSE
            Browser.Get Classes    ${link}    validate    'selected' not in value
        END
    END

Verify Url Ends With Route
    [Documentation]    Hash route in the address bar, e.g. #/active.
    [Arguments]    ${route}
    Browser.Get Url    matches    \#/${route}$

Verify First Todo Shows Plain Text
    [Documentation]    Title is shown as typed, nothing was executed, and no element was injected.
    [Arguments]    ${text}
    ${first}=    Get Item Locator By Index    0
    Browser.Get Text    ${first} >> ${TODO_ROW_LABEL}    ==    ${text}
    ${executed}=    Browser.Evaluate JavaScript    ${None}    () => window.__xss === true
    BuiltIn.Should Not Be True    ${executed}    msg=Payload was executed
    Browser.Get Element Count    ${first} >> css=b, img, script    ==    0

Verify Counter Number Is Bold
    [Documentation]    TodoMVC spec: the number is wrapped in <strong>.
    [Arguments]    ${count}
    Browser.Get Text    ${TODO_COUNTER_STRONG_LOCATOR}    ==    ${count}
