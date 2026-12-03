*** Settings ***
Documentation       Shared project default variables. Override any of them with --variable NAME:value.


*** Variables ***
# --- Environment (config/environments/<ENV>.yaml) ---
${ENV}                  prod

# --- Browser ---
${BROWSER}              chromium
${HEADLESS}             ${True}
# Path to a local Chrome/Chromium binary. Empty = use the browser that `rfbrowser init` installed.
${BROWSER_PATH}         ${EMPTY}
${VIEWPORT_WIDTH}       1280
${VIEWPORT_HEIGHT}      800

# --- Timeout constants ---
${TIMEOUT_SHORT}        2s
${TIMEOUT_DEFAULT}      5s
${TIMEOUT_PAGE_LOAD}    15s
