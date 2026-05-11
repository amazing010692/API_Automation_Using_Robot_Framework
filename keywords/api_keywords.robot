*** Settings ***
Documentation    Reusable API keywords for all HTTP operations, validation, and utilities.
...              This file is the single source of truth for all API interactions.
Library          RequestsLibrary
Library          Collections
Library          OperatingSystem
Library          String
Variables        ../config/test_config.py

*** Keywords ***
# ============================================================
# SESSION MANAGEMENT
# ============================================================
Create API Session
    [Documentation]    Creates a named session for API requests
    [Arguments]    ${base_url}    ${alias}=APISession
    Create Session    ${alias}    ${base_url}    verify=True

# ============================================================
# HTTP REQUEST KEYWORDS
# ============================================================
Send GET Request
    [Documentation]    Sends GET request and returns response. Supports expected_status to allow non-2xx responses.
    [Arguments]    ${endpoint}    ${headers}=${EMPTY}    ${params}=${EMPTY}    ${expected_status}=${NONE}    ${alias}=APISession
    ${response}=    GET On Session    ${alias}    ${endpoint}    headers=${headers}    params=${params}    expected_status=${expected_status}
    Log API Response    ${response}
    RETURN    ${response}

Send POST Request
    [Documentation]    Sends POST request with JSON body. Supports expected_status to allow non-2xx responses.
    [Arguments]    ${endpoint}    ${data}    ${headers}=${EMPTY}    ${expected_status}=${NONE}    ${alias}=APISession
    ${response}=    POST On Session    ${alias}    ${endpoint}    json=${data}    headers=${headers}    expected_status=${expected_status}
    Log API Response    ${response}
    RETURN    ${response}

Send PUT Request
    [Documentation]    Sends PUT request (full resource update). Supports expected_status to allow non-2xx responses.
    [Arguments]    ${endpoint}    ${data}    ${headers}=${EMPTY}    ${expected_status}=${NONE}    ${alias}=APISession
    ${response}=    PUT On Session    ${alias}    ${endpoint}    json=${data}    headers=${headers}    expected_status=${expected_status}
    Log API Response    ${response}
    RETURN    ${response}

Send PATCH Request
    [Documentation]    Sends PATCH request (partial resource update). Supports expected_status to allow non-2xx responses.
    [Arguments]    ${endpoint}    ${data}    ${headers}=${EMPTY}    ${expected_status}=${NONE}    ${alias}=APISession
    ${response}=    PATCH On Session    ${alias}    ${endpoint}    json=${data}    headers=${headers}    expected_status=${expected_status}
    Log API Response    ${response}
    RETURN    ${response}

Send DELETE Request
    [Documentation]    Sends DELETE request. Supports expected_status to allow non-2xx responses.
    [Arguments]    ${endpoint}    ${headers}=${EMPTY}    ${expected_status}=${NONE}    ${alias}=APISession
    ${response}=    DELETE On Session    ${alias}    ${endpoint}    headers=${headers}    expected_status=${expected_status}
    Log API Response    ${response}
    RETURN    ${response}

# ============================================================
# RESPONSE VALIDATION KEYWORDS
# ============================================================
Validate Response Status
    [Documentation]    Asserts the HTTP status code matches expected value
    [Arguments]    ${response}    ${expected_status}=200
    Should Be Equal As Strings    ${response.status_code}    ${expected_status}

Validate Response Contains
    [Documentation]    Asserts response body contains expected text
    [Arguments]    ${response}    ${expected_text}
    Should Contain    ${response.text}    ${expected_text}

Validate Response Header
    [Documentation]    Asserts a response header exists and optionally matches expected value
    [Arguments]    ${response}    ${header_name}    ${expected_value}=${NONE}
    Dictionary Should Contain Key    ${response.headers}    ${header_name}
    IF    '${expected_value}' != 'None'
        ${actual}=    Get From Dictionary    ${response.headers}    ${header_name}
        Should Contain    ${actual}    ${expected_value}
    END

Validate JSON Field
    [Documentation]    Asserts a top-level field in JSON response equals expected value
    [Arguments]    ${response}    ${field}    ${expected_value}
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    ${field}
    Should Be Equal As Strings    ${json['${field}']}    ${expected_value}

Validate JSON Field Exists
    [Documentation]    Asserts a top-level field exists in JSON response
    [Arguments]    ${response}    ${field}
    ${json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    ${field}

# ============================================================
# AUTH HELPERS
# ============================================================
Get Auth Headers
    [Documentation]    Returns headers dict with Bearer token
    [Arguments]    ${token}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}    Content-Type=application/json
    RETURN    ${headers}

Get API Key Headers
    [Documentation]    Returns headers dict with API key
    [Arguments]    ${api_key}    ${header_name}=X-API-Key
    ${headers}=    Create Dictionary    ${header_name}=${api_key}    Content-Type=application/json
    RETURN    ${headers}

# ============================================================
# PERFORMANCE KEYWORDS
# ============================================================
Measure Response Time
    [Documentation]    Sends GET request and asserts response time is under max_time (seconds)
    [Arguments]    ${endpoint}    ${max_time}=5    ${alias}=APISession
    ${start_time}=    Get Time    epoch
    ${response}=    GET On Session    ${alias}    ${endpoint}
    ${end_time}=    Get Time    epoch
    ${elapsed}=    Evaluate    ${end_time} - ${start_time}
    Should Be True    ${elapsed} < ${max_time}    Response time ${elapsed}s exceeded ${max_time}s limit
    Log    Response time: ${elapsed}s
    RETURN    ${response}

# ============================================================
# UTILITY KEYWORDS
# ============================================================
Log API Response
    [Documentation]    Logs response status and body for debugging
    [Arguments]    ${response}
    Log    Status: ${response.status_code} | URL: ${response.url}    level=INFO
    Log    Body: ${response.text}    level=DEBUG

Get JSON Field
    [Documentation]    Extracts and returns a field value from JSON response
    [Arguments]    ${response}    ${field}
    ${json}=    Set Variable    ${response.json()}
    ${value}=    Get From Dictionary    ${json}    ${field}
    RETURN    ${value}
