*** Settings ***
Documentation    ReqRes API authentication tests using public demo API
Resource         ../resources/common.robot
Test Setup       Create API Session    ${REQRES_BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${LOGIN_ENDPOINT}    /login
${REGISTER_ENDPOINT}    /register
${USERS_ENDPOINT}    /users

*** Test Cases ***
Successful Login
    [Documentation]    Test successful login with valid credentials
    [Tags]    auth    post    login    smoke
    
    ${login_data}=    Create Dictionary    email=eve.holt@reqres.in    password=cityslicka
    ${response}=    Send POST Request    ${LOGIN_ENDPOINT}    ${login_data}
    
    Validate Response Status    ${response}    200
    Should Contain    ${response.json()}    token
    ${token}=    Set Variable    ${response.json()['token']}
    Should Not Be Empty    ${token}

Failed Login Missing Password
    [Documentation]    Test login failure with missing password
    [Tags]    auth    negative    post    login
    
    ${login_data}=    Create Dictionary    email=eve.holt@reqres.in
    ${response}=    Send POST Request    ${LOGIN_ENDPOINT}    ${login_data}
    
    Validate Response Status    ${response}    400
    Should Contain    ${response.json()}    error
    Should Be Equal    ${response.json()['error']}    Missing password

Failed Login Invalid Credentials
    [Documentation]    Test login failure with invalid credentials
    [Tags]    auth    negative    post    login
    
    ${login_data}=    Create Dictionary    email=invalid@test.com    password=wrongpass
    ${response}=    Send POST Request    ${LOGIN_ENDPOINT}    ${login_data}
    
    Validate Response Status    ${response}    400
    Should Contain    ${response.json()}    error

Successful Registration
    [Documentation]    Test successful user registration
    [Tags]    auth    post    register
    
    ${register_data}=    Create Dictionary    email=eve.holt@reqres.in    password=pistol
    ${response}=    Send POST Request    ${REGISTER_ENDPOINT}    ${register_data}
    
    Validate Response Status    ${response}    200
    Should Contain    ${response.json()}    id
    Should Contain    ${response.json()}    token

Failed Registration Missing Password
    [Documentation]    Test registration failure with missing password
    [Tags]    auth    negative    post    register
    
    ${register_data}=    Create Dictionary    email=sydney@fife
    ${response}=    Send POST Request    ${REGISTER_ENDPOINT}    ${register_data}
    
    Validate Response Status    ${response}    400
    Should Contain    ${response.json()}    error
    Should Be Equal    ${response.json()['error']}    Missing password

Get Users List
    [Documentation]    Test GET request to retrieve users list
    [Tags]    auth    get    users
    
    ${response}=    Send GET Request    ${USERS_ENDPOINT}?page=2
    
    Validate Response Status    ${response}    200
    Should Contain    ${response.json()}    data
    Should Contain    ${response.json()}    page
    Should Be Equal As Numbers    ${response.json()['page']}    2