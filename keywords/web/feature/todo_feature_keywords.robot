*** Settings ***
Documentation       TodoMVC feature-level workflows: what a user does, built from page keywords.

Resource            ${CURDIR}/../page/todo_page.robot


*** Keywords ***
User Adds Todos
    [Documentation]    Add one or more todos in order.
    [Arguments]    @{titles}
    FOR    ${title}    IN    @{titles}
        todo_page.Input New Todo    ${title}
    END

User Has Three Active Todos
    [Documentation]    Common starting state used by most suites.
    User Adds Todos    @{TC_TODO_COMMON['three_todos']}
    todo_page.Verify Items Left Counter Is    3

User Has One Completed And Two Active Todos
    [Documentation]    Buy milk = completed, the other two active.
    User Has Three Active Todos
    todo_page.Click Todo Checkbox    Buy milk

User Completes Todos
    [Documentation]    Tick each of the given todos.
    [Arguments]    @{titles}
    FOR    ${title}    IN    @{titles}
        todo_page.Click Todo Checkbox    ${title}
    END

User Edits Todo
    [Documentation]    Double-click, replace the text, then commit with Enter, Escape or blur.
    [Arguments]    ${title}    ${new_title}    ${commit}=Enter
    todo_page.Double Click Todo Label    ${title}
    todo_page.Replace Text In Editor    ${new_title}
    IF    "${commit}" == "blur"
        todo_page.Blur Editor
    ELSE
        todo_page.Commit Edit With Key    ${commit}
    END

User Reloads The Page
    [Documentation]    Browser refresh, then wait for the app to be ready again.
    Browser.Reload
    Browser.Wait For Elements State    ${TODO_NEW_INPUT_LOCATOR}    visible    ${TIMEOUT_PAGE_LOAD}

User Goes Back In Browser History
    [Documentation]    Browser back button.
    Browser.Go Back

Todo List Should Be Empty
    [Documentation]    Nothing in the list and the empty state is shown.
    todo_page.Verify Todo Count Is    0
    todo_page.Verify List And Footer Are Hidden
