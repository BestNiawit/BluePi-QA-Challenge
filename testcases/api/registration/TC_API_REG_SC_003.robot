*** Settings ***
Documentation       Registration API - identity-check. Covers REG-IDV-01 to 09.

Resource            ${CURDIR}/../../../resources/api_imports.robot

Suite Setup         registration_api_keywords.Open Registration Api Session
Test Setup          registration_api_keywords.Reset Registration Data


*** Test Cases ***
REG_IDV_01 Valid identity is verified and the citizen ID is masked
    [Tags]    regression    smoke    api    registration    test_id:reg-idv-01    positive
    registration_api_keywords.User Has Passed Otp
    ${resp}=    registration_api_keywords.Check Identity
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    200    QA-2002
    BuiltIn.Should Be Equal    ${data}[citizen_id]    1XXXXXXXX0708    msg=Full citizen ID must not be echoed back

REG_IDV_02 Invalid citizen ID is rejected
    [Tags]    regression    api    registration    test_id:reg-idv-02    negative
    [Template]    Identity Field Should Be Rejected
    citizen_id    1101700230705    400    QA-4021
    citizen_id    110170023070    400    QA-4021
    citizen_id    11017002307080    400    QA-4021
    citizen_id    0101700230708    400    QA-4021
    citizen_id    1-1017-00230-70-8    400    QA-4021
    citizen_id    ${EMPTY}    400    QA-4021

REG_IDV_03 Invalid laser code format is rejected
    [Tags]    regression    api    registration    test_id:reg-idv-03    negative
    [Template]    Identity Field Should Be Rejected
    laser_code    JT123456789    400    QA-4022
    laser_code    J11234567890    400    QA-4022
    laser_code    1234567890JT    400    QA-4022
    laser_code    ${EMPTY}    400    QA-4022

REG_IDV_04 Name must be in Thai
    [Tags]    regression    api    registration    test_id:reg-idv-04    negative
    [Template]    Identity Field Should Be Rejected
    first_name    Somchai    400    QA-4026
    last_name    Jaidee    400    QA-4026
    first_name    สมชาย1    400    QA-4026
    last_name    ${EMPTY}    400    QA-4026

REG_IDV_05 Invalid birth date is rejected
    [Tags]    regression    api    registration    test_id:reg-idv-05    negative
    [Template]    Identity Field Should Be Rejected
    birth_date    31/02/2535    400    QA-4027
    birth_date    15-06-2535    400    QA-4027
    birth_date    2535/06/15    400    QA-4027
    birth_date    01/01/2600    400    QA-4027
    birth_date    ${EMPTY}    400    QA-4027

REG_IDV_06 Data that does not match the civil registry is rejected
    [Documentation]    The response must not say which field is wrong, or it helps someone guess another person's data.
    [Tags]    regression    api    registration    test_id:reg-idv-06    negative
    [Template]    Identity Field Should Be Rejected
    laser_code    JT0000000000    400    QA-4023
    first_name    สมศักดิ์    400    QA-4023
    last_name    ใจร้าย    400    QA-4023
    birth_date    16/06/2535    400    QA-4023
    birth_date    15/06/1992    400    QA-4023

REG_IDV_07 Applicant under 20 is rejected
    [Tags]    regression    api    registration    test_id:reg-idv-07    negative
    registration_api_keywords.User Has Passed Otp
    ${resp}=    registration_api_keywords.Check Identity    citizen_id=1100800000070    laser_code=AB1111111111
    ...    first_name=น้องใหม่    last_name=อายุน้อย    birth_date=01/01/2555
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4024

REG_IDV_08 Citizen ID already linked to another account is rejected
    [Tags]    regression    api    registration    test_id:reg-idv-08    negative
    registration_api_keywords.User Has Passed Otp
    ${resp}=    registration_api_keywords.Check Identity    citizen_id=3100600000013    laser_code=ME0987654321
    ...    first_name=สมหญิง    last_name=รักเรียน    birth_date=01/01/2520
    registration_api_keywords.Response Should Be    ${resp}    409    QA-4025

REG_IDV_09 Identity check before OTP is forbidden
    [Tags]    regression    api    registration    test_id:reg-idv-09    security
    registration_api_keywords.Check Phone    ${TC_REG_COMMON['new_phone']}
    ${resp}=    registration_api_keywords.Check Identity
    registration_api_keywords.Response Should Be    ${resp}    403    QA-4030


*** Keywords ***
Identity Field Should Be Rejected
    [Documentation]    Change one field of a valid person and expect this error.
    [Arguments]    ${field}    ${value}    ${http_status}    ${service_code}
    registration_api_keywords.Reset Registration Data
    registration_api_keywords.User Has Passed Otp
    ${resp}=    registration_api_keywords.Check Identity    ${field}=${value}
    registration_api_keywords.Response Should Be    ${resp}    ${http_status}    ${service_code}
