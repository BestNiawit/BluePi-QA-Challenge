*** Settings ***
Documentation       TodoMVC (React) locators.
...                 data-testid first (stable, made for tests), then the classes the TodoMVC spec defines.


*** Variables ***
${TODO_HEADER_LOCATOR}                  css=[data-testid="header"]
${TODO_NEW_INPUT_LOCATOR}               css=[data-testid="header"] input.new-todo
${TODO_MAIN_LOCATOR}                    css=[data-testid="main"]
${TODO_FOOTER_LOCATOR}                  css=[data-testid="footer"]
${TODO_ITEMS_LOCATOR}                   css=[data-testid="todo-item"]
${TODO_LABELS_LOCATOR}                  css=[data-testid="todo-item-label"]
${TODO_TOGGLE_ALL_LOCATOR}              css=[data-testid="toggle-all"]
${TODO_COUNTER_LOCATOR}                 css=.todo-count
${TODO_COUNTER_STRONG_LOCATOR}          css=.todo-count strong
${TODO_CLEAR_COMPLETED_BTN_LOCATOR}     css=button.clear-completed
${TODO_EDIT_INPUT_LOCATOR}              css=[data-testid="todo-item"].editing input.edit
${TODO_EDITING_ITEM_LOCATOR}            css=[data-testid="todo-item"].editing

# Locators that need a value are filled with Format String in the page keywords.
# Titles used with BY_TITLE must not contain double quotes (markup tests go by index instead).
${TODO_ITEM_BY_TITLE_LOCATOR}           xpath=//li[@data-testid="todo-item"][.//label[@data-testid="todo-item-label"][.="{}"]]
${TODO_ITEM_BY_INDEX_LOCATOR}           css=[data-testid="todo-item"] >> nth={}
${TODO_FILTER_LINK_LOCATOR}             css=[data-testid="footer-navigation"] a >> text="{}"

# Children of one list row
${TODO_ROW_TOGGLE}                      css=[data-testid="todo-item-toggle"]
${TODO_ROW_LABEL}                       css=[data-testid="todo-item-label"]
${TODO_ROW_DESTROY_BTN}                 css=[data-testid="todo-item-button"]
