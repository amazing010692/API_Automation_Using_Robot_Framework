*** Settings ***
Documentation    Common API keywords for reusable operations
Library          RequestsLibrary
Library          Collections
Library          OperatingSystem
Variables        ../config/test_config.py

*** Keywords ***
Create API Session
    [Documentation]    Creates a session for API requests
    [Arguments]    ${base_url}    ${alias}=APISession
    Create Session    ${alias}    ${base_url}    verify=True

Send GET Request
    [Documentation]    Sends GET request with optional headers and parameters
    [Arguments]    ${endpoint}    ${headers}=${EMPTY}    ${params}=${EMPTY}    ${alias}=APISession
    ${response}=    GET On Session    ${alias}    ${endpoint}    headers=${headers}    params=${params}
    [Return]    ${response}

Send POST Request
    [Documentation]    Sends POST request with data and headers
    [Arguments]    ${endpoint}    ${data}    ${headers}=${EMPTY}    ${alias}=APISession
    ${response}=    POST On Session    ${alias}    ${endpoint}    json=${data}    headers=${headers}
    [Return]    ${response}

Validate Response Status
    [Documentation]    Validates HTTP response status code
    [Arguments]    ${response}    ${expected_status}=200
    Should Be Equal As Strings    ${response.status_code}    ${expected_status}

Validate Response Contains
    [Documentation]    Validates response body contains expected text
    [Arguments]    ${response}    ${expected_text}
    ${response_text}=    Convert To String    ${response.text}
    Should Contain    ${response_text}    ${expected_text}

Get Auth Headers
    [Documentation]    Returns authorization headers
    [Arguments]    ${token}
    ${headers}=    Create Dictionary    Authorization=Bearer ${token}
    [Return]    ${headers}

Send PUT Request
    [Documentation]    Sends PUT request with data and headers
    [Arguments]    ${endpoint}    ${data}    ${headers}=${EMPTY}    ${alias}=APISession
    ${response}=    PUT On Session    ${alias}    ${endpoint}    json=${data}    headers=${headers}
    [Return]    ${response}

Send DELETE Request
    [Documentation]    Sends DELETE request with optional headers
    [Arguments]    ${endpoint}    ${headers}=${EMPTY}    ${alias}=APISession
    ${response}=    DELETE On Session    ${alias}    ${endpoint}    headers=${headers}
    [Return]    ${response}