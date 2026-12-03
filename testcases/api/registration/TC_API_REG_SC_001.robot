*** Settings ***
Documentation       Registration API - phone-check. Covers REG-PHN-01 to 06 in the Part 1 test case sheet.

Resource            ${CURDIR}/../../../resources/api_imports.robot

Suite Setup         registration_api_keywords.Open Registration Api Session
Test Setup          registration_api_keywords.Reset Registration Data


*** Test Cases ***
REG_PHN_01 New Thai mobile number starts registration
    [Tags]    regression    api    registration    test_id:reg-phn-01    positive
    [Template]    New Number Should Start Registration
    0612345678
    0891234567
    0991234567

REG_PHN_02 Common phone formats are normalised
    [Tags]    regression    api    registration    test_id:reg-phn-02    positive
    [Template]    Phone Should Be Normalised
    +66891234567
    66891234567
    089-123-4567
    089 123 4567

REG_PHN_03 Registered number goes to the login flow
    [Tags]    regression    smoke    api    registration    test_id:reg-phn-03    positive
    ${resp}=    registration_api_keywords.Check Phone    ${TC_REG_COMMON['registered_phone']}
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    200    QA-2008
    BuiltIn.Should Be Equal    ${data}[flow]    login

REG_PHN_04 Invalid numbers are rejected
    [Tags]    regression    api    registration    test_id:reg-phn-04    negative
    [Template]    Phone Should Be Rejected
    089123456    QA-4001
    08912345678    QA-4001
    021234567    QA-4001
    0112345678    QA-4001
    0512345678    QA-4001
    08912345ab    QA-4001
    +1 415 555 0100    QA-4001
    ๐๘๙๑๒๓๔๕๖๗    QA-4001

REG_PHN_05 Missing phone number is rejected
    [Tags]    regression    api    registration    test_id:reg-phn-05    negative
    [Template]    Phone Should Be Rejected
    ${EMPTY}    QA-4002
    ${None}    QA-4002

REG_PHN_06 OTP resend is rate limited
    [Tags]    regression    api    registration    test_id:reg-phn-06    security
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${resp}=    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    registration_api_keywords.Response Should Be    ${resp}    429    QA-4291


*** Keywords ***
New Number Should Start Registration
    [Documentation]    QA-2007, flow=register, 4-char ref code.
    [Arguments]    ${phone}
    registration_api_keywords.Reset Registration Data
    ${resp}=    registration_api_keywords.Check Phone    ${phone}
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    200    QA-2007
    BuiltIn.Should Be Equal    ${data}[flow]    register
    BuiltIn.Should Be Equal    ${data}[phone_number]    ${phone}
    BuiltIn.Length Should Be    ${data}[ref_code]    4

Phone Should Be Normalised
    [Documentation]    Any accepted format comes back as 0XXXXXXXXX.
    [Arguments]    ${raw}
    registration_api_keywords.Reset Registration Data
    ${resp}=    registration_api_keywords.Check Phone    ${raw}
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    200    QA-2007
    BuiltIn.Should Be Equal    ${data}[phone_number]    0891234567

Phone Should Be Rejected
    [Documentation]    400 with the given service code.
    [Arguments]    ${phone}    ${service_code}
    ${resp}=    registration_api_keywords.Check Phone    ${phone}
    registration_api_keywords.Response Should Be    ${resp}    400    ${service_code}
