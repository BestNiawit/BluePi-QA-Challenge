*** Settings ***
Documentation       Registration API - otp-check. Covers REG-OTP-01 to 08.

Resource            ${CURDIR}/../../../resources/api_imports.robot

Suite Setup         registration_api_keywords.Open Registration Api Session
Test Setup          registration_api_keywords.Reset Registration Data


*** Test Cases ***
REG_OTP_01 Correct OTP is accepted
    [Tags]    regression    smoke    api    registration    test_id:reg-otp-01    positive
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${resp}=    registration_api_keywords.Check Otp
    registration_api_keywords.Response Should Be    ${resp}    200    QA-2001

REG_OTP_02 Wrong OTP is rejected and attempts are counted
    [Tags]    regression    api    registration    test_id:reg-otp-02    negative
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${wrong}=    registration_api_keywords.Get Wrong Otp
    ${resp}=    registration_api_keywords.Check Otp    ${wrong}
    ${first}=    registration_api_keywords.Response Should Be    ${resp}    400    QA-4011
    ${resp}=    registration_api_keywords.Check Otp    ${wrong}
    ${second}=    registration_api_keywords.Response Should Be    ${resp}    400    QA-4011
    BuiltIn.Should Be Equal As Integers    ${second}[remaining_attempts]    ${${first}[remaining_attempts] - 1}

REG_OTP_03 OTP format is validated
    [Tags]    regression    api    registration    test_id:reg-otp-03    negative
    [Template]    Otp Format Should Be Rejected
    12345
    1234567
    12a456
    ${EMPTY}
    ${SPACE}123456

REG_OTP_04 Expired OTP is rejected
    [Tags]    regression    api    registration    test_id:reg-otp-04    negative
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    registration_api_keywords.Expire Current Otp
    ${resp}=    registration_api_keywords.Check Otp
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4012

REG_OTP_05 OTP locks after five wrong attempts
    [Documentation]    Even the right code is refused once locked: stops brute force of the 1,000,000 combinations.
    [Tags]    regression    api    registration    test_id:reg-otp-05    security
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${wrong}=    registration_api_keywords.Get Wrong Otp
    FOR    ${_}    IN RANGE    5
        registration_api_keywords.Check Otp    ${wrong}
    END
    ${resp}=    registration_api_keywords.Check Otp
    registration_api_keywords.Response Should Be    ${resp}    423    QA-4013

REG_OTP_06 OTP with another reference code is rejected
    [Tags]    regression    api    registration    test_id:reg-otp-06    negative
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${resp}=    registration_api_keywords.Check Otp    ref_code=ZZZZ
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4014

REG_OTP_07 Used OTP cannot be replayed
    [Tags]    regression    api    registration    test_id:reg-otp-07    security
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${otp}=    registration_api_keywords.Get Current Otp
    ${resp}=    registration_api_keywords.Check Otp    ${otp}
    registration_api_keywords.Response Should Be    ${resp}    200    QA-2001
    ${resp}=    registration_api_keywords.Check Otp    ${otp}
    BuiltIn.Should Be Equal    ${resp.json()}[status]    FAILED

REG_OTP_08 OTP check without a registration token is unauthorised
    [Tags]    regression    api    registration    test_id:reg-otp-08    security
    ${resp}=    registration_api_keywords.Check Otp    123456    ABCD
    registration_api_keywords.Response Should Be    ${resp}    401    QA-4010


*** Keywords ***
Otp Format Should Be Rejected
    [Documentation]    Anything that is not exactly 6 digits gets QA-4015.
    [Arguments]    ${otp}
    registration_api_keywords.Reset Registration Data
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${resp}=    registration_api_keywords.Check Otp    ${otp}
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4015
