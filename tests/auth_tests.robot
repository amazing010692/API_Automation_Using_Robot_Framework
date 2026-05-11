*** Settings ***
Documentation    ReqRes API authentication tests using public demo API.
...              Covers login, registration, and user listing.
Resource         ../resources/common.robot
Test Setup       Create API Session    ${REQRES_BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${LOGIN_ENDPOINT}       /login
${REGISTER_ENDPOINT}    /register
${USERS_ENDPOINT}       /users

*** Test Cases ***
Successful Login
    [Documentation]    Test successful login with valid credentials
    [Tags]    auth    post    login    smoke

    ${login_data}=    Create Dictionary    email=eve.holt@reqres.in    password=cityslicka
    ${response}=    Send POST Request    ${LOGIN_ENDPOINT}    ${login_data}

    Validate Response Status    ${response}    200
    Validate JSON Field Exists    ${response}    token
    ${token}=    Get JSON Field    ${response}    token
    Should Not Be Empty    ${token}

Failed Login Missing Password
    [Documentation]    Test login failure with missing password
    [Tags]    auth    negative    post    login

    ${login_data}=    Create Dictionary    email=eve.holt@reqres.in
    ${response}=    Send POST Request    ${LOGIN_ENDPOINT}    ${login_data}    expected_status=400

    Validate Response Status    ${response}    400
    Validate JSON Field    ${response}    error    Missing password

Failed Login Invalid Credentials
    [Documentation]    Test login failure with invalid credentials
    [Tags]    auth    negative    post    login

    ${login_data}=    Create Dictionary    email=invalid@test.com    password=wrongpass
    ${response}=    Send POST Request    ${LOGIN_ENDPOINT}    ${login_data}    expected_status=400

    Validate Response Status    ${response}    400
    Validate JSON Field Exists    ${response}    error

Successful Registration
    [Documentation]    Test successful user registration
    [Tags]    auth    post    register

    ${register_data}=    Create Dictionary    email=eve.holt@reqres.in    password=pistol
    ${response}=    Send POST Request    ${REGISTER_ENDPOINT}    ${register_data}

    Validate Response Status    ${response}    200
    Validate JSON Field Exists    ${response}    id
    Validate JSON Field Exists    ${response}    token

Failed Registration Missing Password
    [Documentation]    Test registration failure with missing password
    [Tags]    auth    negative    post    register

    ${register_data}=    Create Dictionary    email=sydney@fife
    ${response}=    Send POST Request    ${REGISTER_ENDPOINT}    ${register_data}    expected_status=400

    Validate Response Status    ${response}    400
    Validate JSON Field    ${response}    error    Missing password

Get Users List
    [Documentation]    Test GET request to retrieve paginated users list
    [Tags]    auth    get    users

    ${response}=    Send GET Request    ${USERS_ENDPOINT}?page=2

    Validate Response Status    ${response}    200
    Validate JSON Field Exists    ${response}    data
    Validate JSON Field    ${response}    page    2
