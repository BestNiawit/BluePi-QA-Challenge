*** Settings ***
Documentation       Central import resource. Every suite imports only this file.

Library             Collections
Library             String
Library             Browser    auto_closing_level=SUITE
Library             ${CURDIR}/../tooling/Library/config_loader.py
Library             ${CURDIR}/../tooling/Library/local_server.py
Resource            ${CURDIR}/variables.robot
Variables           ${CURDIR}/testdata/testdata.yaml
Resource            ${CURDIR}/locators/todo_locator.robot
Resource            ${CURDIR}/../keywords/common/browser_keywords.robot
Resource            ${CURDIR}/../keywords/web/page/todo_page.robot
Resource            ${CURDIR}/../keywords/web/feature/todo_feature_keywords.robot
