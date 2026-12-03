*** Settings ***
Documentation       Registration API - register (end of the journey). Covers REG-SUB-01 to 03.
...                 REG-SUB-05 (response contract) is checked on every call by Response Should Be.

Resource            ${CURDIR}/../../../resources/api_imports.robot

Suite Setup         registration_api_keywords.Open Registration Api Session
Test Setup          registration_api_keywords.Reset Registration Data


*** Test Cases ***
REG_SUB_01 Full registration happy path
    [Tags]    regression    smoke    api    registration    test_id:reg-sub-01    positive
    registration_api_keywords.User Has Passed Identity Check
    ${resp}=    registration_api_keywords.Check Bank
    registration_api_keywords.Response Should Be    ${resp}    200    QA-2003
    ${resp}=    registration_api_keywords.Submit Registration
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    200    QA-2010
    BuiltIn.Should Be Equal    ${data}[phone_number]    ${TC_REG_COMMON['new_phone']}

REG_SUB_02 Register with missing steps is forbidden
    [Tags]    regression    api    registration    test_id:reg-sub-02    security
    registration_api_keywords.User Has Passed Otp
    ${resp}=    registration_api_keywords.Submit Registration
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    403    QA-4041
    BuiltIn.Should Be Equal    ${data}[missing]    ${{ ["bank", "identity"] }}

REG_SUB_03 Double submit does not create a second account
    [Tags]    regression    api    registration    test_id:reg-sub-03    negative
    registration_api_keywords.User Has Passed Identity Check
    registration_api_keywords.Check Bank
    ${resp}=    registration_api_keywords.Submit Registration
    registration_api_keywords.Response Should Be    ${resp}    200    QA-2010
    ${resp}=    registration_api_keywords.Submit Registration
    registration_api_keywords.Response Should Be    ${resp}    409    QA-4091
