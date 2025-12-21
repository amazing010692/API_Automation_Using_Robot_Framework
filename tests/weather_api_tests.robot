*** Settings ***
Documentation    Weather API GET request tests - Improved version
Resource         ../resources/common.robot
Test Setup       Create API Session    http://restapi.demoqa.com
Test Teardown    Delete All Sessions

*** Variables ***
${CITY}          Delhi

*** Test Cases ***
Get Weather Information
    [Documentation]    Test GET request to retrieve weather information for a city
    [Tags]    smoke    get    weather    regression
    
    ${response}=    Send GET Request    /utilities/weather/city/${CITY}
    
    Validate Response Status    ${response}    200
    Validate Response Contains    ${response}    ${CITY}
    
    ${content_type}=    Get From Dictionary    ${response.headers}    Content-Type
    Should Be Equal    ${content_type}    application/json

Get Weather Information Invalid City
    [Documentation]    Test GET request with invalid city name
    [Tags]    negative    get    weather
    
    ${response}=    Send GET Request    /utilities/weather/city/InvalidCity123
    
    # Expecting 404 or similar error for invalid city
    Should Not Be Equal As Strings    ${response.status_code}    200