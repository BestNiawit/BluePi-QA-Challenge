*** Settings ***
Documentation       Browser session lifecycle shared by all web suites.


*** Keywords ***
Open Browser Session
    [Documentation]    Start one browser per suite. Each test gets its own context (see Open Fresh Todo App),
    ...    so tests never share state and can run in any order or in parallel with pabot.
    ${base_url}=    Resolve Web Base Url
    BuiltIn.Set Suite Variable    ${WEB_BASE_URL}    ${base_url}
    IF    "${BROWSER_PATH}" == "${EMPTY}"
        Browser.New Browser    ${BROWSER}    headless=${HEADLESS}
    ELSE
        Browser.New Browser    ${BROWSER}    headless=${HEADLESS}    executablePath=${BROWSER_PATH}
    END
    Browser.Set Browser Timeout    ${TIMEOUT_DEFAULT}

Resolve Web Base Url
    [Documentation]    Read web.base_url for ${ENV}; "auto" means serve the bundled app locally.
    ${url}=    config_loader.Get Env Value    web.base_url
    IF    "${url}" == "auto"
        ${url}=    local_server.Start Local Todo App
    END
    RETURN    ${url}

Open Fresh Todo App
    [Documentation]    New browser context = empty localStorage, cookies and history.
    [Arguments]    ${route}=${EMPTY}
    Browser.New Context    viewport={'width': ${VIEWPORT_WIDTH}, 'height': ${VIEWPORT_HEIGHT}}
    Browser.New Page    ${WEB_BASE_URL}#/${route}
    Browser.Wait For Elements State    ${TODO_NEW_INPUT_LOCATOR}    visible    ${TIMEOUT_PAGE_LOAD}

Close Todo App
    [Documentation]    Screenshot on failure, then drop the context.
    BuiltIn.Run Keyword If Test Failed    Browser.Take Screenshot    EMBED
    Browser.Close Context

Teardown Browser Session
    [Documentation]    Close everything this suite opened.
    Browser.Close Browser    ALL
