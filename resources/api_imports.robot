*** Settings ***
Documentation       Central import resource for API suites (bonus: Part 1 registration API).

Library             Collections
Library             RequestsLibrary
Library             ${CURDIR}/../tooling/Library/config_loader.py
Library             ${CURDIR}/../tooling/Library/registration_stub.py
Library             ${CURDIR}/../tooling/Library/schema_validator.py
Resource            ${CURDIR}/variables.robot
Variables           ${CURDIR}/testdata/testdata.yaml
Resource            ${CURDIR}/../keywords/api/registration_api_keywords.robot
