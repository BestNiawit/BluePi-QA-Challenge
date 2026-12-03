*** Settings ***
Documentation       Registration API - bank-check. Covers REG-BNK-01 to 08.

Resource            ${CURDIR}/../../../resources/api_imports.robot

Suite Setup         registration_api_keywords.Open Registration Api Session
Test Setup          registration_api_keywords.Reset Registration Data


*** Test Cases ***
REG_BNK_01 Valid bank account is verified and masked
    [Tags]    regression    smoke    api    registration    test_id:reg-bnk-01    positive
    registration_api_keywords.User Has Passed Identity Check
    ${resp}=    registration_api_keywords.Check Bank
    ${data}=    registration_api_keywords.Response Should Be    ${resp}    200    QA-2003
    BuiltIn.Should Be Equal    ${data}[account_number]    XXXXXX7890

REG_BNK_02 Unsupported bank is rejected
    [Tags]    regression    api    registration    test_id:reg-bnk-02    negative
    [Template]    Bank Field Should Be Rejected
    bank_code    CITI    400    QA-4031
    bank_code    ${EMPTY}    400    QA-4031
    bank_code    kbank${SPACE}    400    QA-4031

REG_BNK_03 Account number length follows the bank rule
    [Tags]    regression    api    registration    test_id:reg-bnk-03    negative
    [Template]    Account Number Should Be Rejected
    KBANK    123456789
    KBANK    12345678901
    KBANK    12345abcde
    GSB    0200000000
    KBANK    ${EMPTY}

REG_BNK_04 Unknown account is rejected
    [Tags]    regression    api    registration    test_id:reg-bnk-04    negative
    [Template]    Bank Field Should Be Rejected
    account_number    1111111111    400    QA-4033

REG_BNK_05 Account must belong to the verified person
    [Documentation]    Stops payouts to someone else's account.
    [Tags]    regression    api    registration    test_id:reg-bnk-05    security
    registration_api_keywords.User Has Passed Identity Check
    ${resp}=    registration_api_keywords.Check Bank
    ...    bank_code=SCB
    ...    account_number=9876543210
    ...    account_name=สมหญิง รักเรียน
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4034
    ${resp}=    registration_api_keywords.Check Bank    account_name=สมชาย ใจดีมาก
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4034

REG_BNK_06 Bank outage returns a retryable error
    [Tags]    regression    api    registration    test_id:reg-bnk-06    resilience
    [Template]    Bank Field Should Be Rejected
    bank_code    UOB    503    QA-5031

REG_BNK_07 Bank check before identity check is forbidden
    [Tags]    regression    api    registration    test_id:reg-bnk-07    security
    registration_api_keywords.User Has Passed Otp
    ${resp}=    registration_api_keywords.Check Bank
    registration_api_keywords.Response Should Be    ${resp}    403    QA-4030

REG_BNK_08 Twelve-digit GSB account is accepted
    [Tags]    regression    api    registration    test_id:reg-bnk-08    positive
    [Template]    Gsb Account Should Be Accepted
    020000000001
    0200-0000-0001


*** Keywords ***
Bank Field Should Be Rejected
    [Documentation]    Change one field of the valid account and expect this error.
    [Arguments]    ${field}    ${value}    ${http_status}    ${service_code}
    registration_api_keywords.Reset Registration Data
    registration_api_keywords.User Has Passed Identity Check
    ${resp}=    registration_api_keywords.Check Bank    ${field}=${value}
    registration_api_keywords.Response Should Be    ${resp}    ${http_status}    ${service_code}

Account Number Should Be Rejected
    [Documentation]    Wrong length or characters for that bank: QA-4032.
    [Arguments]    ${bank}    ${account}
    registration_api_keywords.Reset Registration Data
    registration_api_keywords.User Has Passed Identity Check
    ${resp}=    registration_api_keywords.Check Bank    bank_code=${bank}    account_number=${account}
    registration_api_keywords.Response Should Be    ${resp}    400    QA-4032

Gsb Account Should Be Accepted
    [Documentation]    GSB uses 12 digits; dashes are allowed.
    [Arguments]    ${account}
    registration_api_keywords.Reset Registration Data
    registration_api_keywords.User Has Passed Identity Check
    ${resp}=    registration_api_keywords.Check Bank    bank_code=GSB    account_number=${account}
    registration_api_keywords.Response Should Be    ${resp}    200    QA-2003
