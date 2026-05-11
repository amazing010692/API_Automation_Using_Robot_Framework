*** Settings ***
Documentation    Weather API tests with retry logic for intermittent API availability.
Resource         ../resources/common.robot
Test Setup       Create API Session    http://restapi.demoqa.com
Test Teardown    Delete All Sessions

*** Variables ***
${CITY}          Delhi

*** Test Cases ***
Get Weather Information
    [Documentation]    Test GET request to retrieve weather info (with retry for flaky API)
    [Tags]    smoke    get    weather    regression

    Wait Until Keyword Succeeds    3x    2s    Fetch Weather For City    ${CITY}

Get Weather Information Invalid City
    [Documentation]    Test GET request with invalid city name returns error
    [Tags]    negative    get    weather

    ${response}=    Send GET Request    /utilities/weather/city/InvalidCity123    expected_status=any

    Should Not Be Equal As Strings    ${response.status_code}    200

*** Keywords ***
Fetch Weather For City
    [Documentation]    Fetches weather and validates response — used with retry
    [Arguments]    ${city}
    ${response}=    Send GET Request    /utilities/weather/city/${city}
    Validate Response Status    ${response}    200
    Validate Response Contains    ${response}    ${city}
    Validate Response Header    ${response}    Content-Type    application/json
