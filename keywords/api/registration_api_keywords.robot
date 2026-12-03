*** Settings ***
Documentation       Registration API keywords (bonus for Part 1).
...                 Each step keyword calls one endpoint and keeps the registration token
...                 for the next step, so tests read as the user journey.


*** Variables ***
${REG_SESSION}      reg


*** Keywords ***
Open Registration Api Session
    [Documentation]    api.base_url "auto" starts the local stub; anything else is a real environment.
    ${url}=    config_loader.Get Env Value    api.base_url
    IF    "${url}" == "auto" or "${url}" == "${EMPTY}"
        ${url}=    registration_stub.Start Registration Stub
    END
    BuiltIn.Set Suite Variable    ${REG_API_URL}    ${url}
    RequestsLibrary.Create Session    ${REG_SESSION}    ${url}    timeout=5

Reset Registration Data
    [Documentation]    Test-only endpoint of the stub: clear sessions and registered numbers.
    RequestsLibrary.POST On Session    ${REG_SESSION}    /__test__/reset    expected_status=204
    BuiltIn.Set Test Variable    ${REG_TOKEN}    ${EMPTY}
    BuiltIn.Set Test Variable    ${REG_REF}    ${EMPTY}

Call Registration Api
    [Documentation]    POST with the current registration token. Never fails on status: tests assert it.
    [Arguments]    ${path}    ${payload}=${None}
    ${payload}=    BuiltIn.Set Variable If    ${payload} is None    ${{ {} }}    ${payload}
    ${headers}=    BuiltIn.Create Dictionary    X-Registration-Token=${REG_TOKEN}
    ${resp}=    RequestsLibrary.POST On Session    ${REG_SESSION}    ${path}
    ...    json=${payload}    headers=${headers}    expected_status=anything
    RETURN    ${resp}

Check Phone
    [Documentation]    phone-check. Keeps token and ref code when the call succeeds.
    [Arguments]    ${phone}
    ${resp}=    Call Registration Api    /api/phone-check    ${{ {"phone_number": $phone} }}
    IF    ${resp.status_code} == 200
        BuiltIn.Set Test Variable    ${REG_TOKEN}    ${resp.json()}[data][registration_token]
        BuiltIn.Set Test Variable    ${REG_REF}    ${resp.json()}[data][ref_code]
    END
    RETURN    ${resp}

Get Current Otp
    [Documentation]    Read the OTP the stub just "sent" (non-prod helper, like reading a test SMS inbox).
    ${resp}=    RequestsLibrary.GET On Session    ${REG_SESSION}    /__test__/otp/${REG_TOKEN}
    RETURN    ${resp.json()}[otp]

Get Wrong Otp
    [Documentation]    A 6-digit code guaranteed to differ from the real one.
    ${otp}=    Get Current Otp
    ${wrong}=    BuiltIn.Set Variable If    "${otp}" == "000000"    111111    000000
    RETURN    ${wrong}

Expire Current Otp
    [Documentation]    Move the OTP issue time past its TTL (stub helper).
    RequestsLibrary.POST On Session    ${REG_SESSION}    /__test__/expire-otp/${REG_TOKEN}    expected_status=204

Check Otp
    [Documentation]    otp-check. Uses the real OTP and ref code unless given.
    [Arguments]    ${otp}=${None}    ${ref_code}=${None}
    IF    $otp is None
        ${otp}=    Get Current Otp
    END
    ${ref_code}=    BuiltIn.Set Variable If    $ref_code is None    ${REG_REF}    ${ref_code}
    ${resp}=    Call Registration Api    /api/otp-check    ${{ {"otp": $otp, "ref_code": $ref_code} }}
    RETURN    ${resp}

Check Identity
    [Documentation]    identity-check with the valid person, overridden by any field=value given.
    [Arguments]    &{overrides}
    ${payload}=    BuiltIn.Create Dictionary    &{TC_REG_COMMON['person']}    &{overrides}
    ${resp}=    Call Registration Api    /api/identity-check    ${payload}
    RETURN    ${resp}

Check Bank
    [Documentation]    bank-check with the valid account, overridden by any field=value given.
    [Arguments]    &{overrides}
    ${payload}=    BuiltIn.Create Dictionary    &{TC_REG_COMMON['bank']}    &{overrides}
    ${resp}=    Call Registration Api    /api/bank-check    ${payload}
    RETURN    ${resp}

Submit Registration
    [Documentation]    register.
    ${resp}=    Call Registration Api    /api/register
    RETURN    ${resp}

User Has Passed Otp
    [Documentation]    New phone number, OTP verified.
    [Arguments]    ${phone}=${TC_REG_COMMON['new_phone']}
    ${resp}=    Check Phone    ${phone}
    Response Should Be    ${resp}    200    QA-2007
    ${resp}=    Check Otp
    Response Should Be    ${resp}    200    QA-2001

User Has Passed Identity Check
    [Documentation]    OTP and identity verified.
    User Has Passed Otp
    ${resp}=    Check Identity
    Response Should Be    ${resp}    200    QA-2002

Response Should Be
    [Documentation]    HTTP status, body.code, status and service_code all agree, and the body
    ...    matches the envelope contract from the brief. Returns body.data.
    [Arguments]    ${resp}    ${http_status}    ${service_code}
    ${body}=    BuiltIn.Set Variable    ${resp.json()}
    schema_validator.Response Envelope Should Match Contract    ${body}
    BuiltIn.Should Be Equal As Integers    ${resp.status_code}    ${http_status}    msg=${body}
    BuiltIn.Should Be Equal As Integers
    ...    ${body}[code]
    ...    ${resp.status_code}
    ...    msg=body.code must mirror HTTP status
    BuiltIn.Should Be Equal    ${body}[service_code]    ${service_code}    msg=${body}
    ${expected_status}=    BuiltIn.Set Variable If    ${http_status} < 300    SUCCESS    FAILED
    BuiltIn.Should Be Equal    ${body}[status]    ${expected_status}
    RETURN    ${body}[data]
