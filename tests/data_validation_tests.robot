*** Settings ***
Documentation    JSONPlaceholder API data validation and schema tests
Resource         ../resources/common.robot
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${USERS_ENDPOINT}    /users
${POSTS_ENDPOINT}    /posts

*** Test Cases ***
Validate User Response Schema
    [Documentation]    Test user API response contains required fields
    [Tags]    validation    schema    get    users
    
    ${response}=    Send GET Request    ${USERS_ENDPOINT}
    
    Validate Response Status    ${response}    200
    ${user}=    Set Variable    ${response.json()[0]}
    
    Should Contain    ${user}    id
    Should Contain    ${user}    name
    Should Contain    ${user}    username
    Should Contain    ${user}    email
    Should Contain    ${user}    address
    Should Contain    ${user}    phone
    Should Contain    ${user}    website
    Should Contain    ${user}    company

Validate User Data Types
    [Documentation]    Test user API response data types are correct
    [Tags]    validation    types    get    users
    
    ${response}=    Send GET Request    ${USERS_ENDPOINT}/1
    
    Validate Response Status    ${response}    200
    ${user}=    Set Variable    ${response.json()}
    
    Should Be True    isinstance($user['id'], int)
    Should Be True    isinstance($user['name'], str)
    Should Be True    isinstance($user['email'], str)
    Should Be True    isinstance($user['address'], dict)

Validate Post Response Schema
    [Documentation]    Test post API response contains required fields
    [Tags]    validation    schema    get    posts
    
    ${response}=    Send GET Request    ${POSTS_ENDPOINT}/1
    
    Validate Response Status    ${response}    200
    ${post}=    Set Variable    ${response.json()}
    
    Should Contain    ${post}    id
    Should Contain    ${post}    userId
    Should Contain    ${post}    title
    Should Contain    ${post}    body

Validate Post Creation Required Fields
    [Documentation]    Test POST request validates required fields
    [Tags]    validation    negative    post    posts
    
    ${incomplete_data}=    Create Dictionary    title=Test Post
    ${response}=    Send POST Request    ${POSTS_ENDPOINT}    ${incomplete_data}
    
    # JSONPlaceholder accepts incomplete data but returns 201
    # In real API, this would return 400
    Validate Response Status    ${response}    201

Validate Email Format
    [Documentation]    Test email format validation in user data
    [Tags]    validation    format    get    users
    
    ${response}=    Send GET Request    ${USERS_ENDPOINT}
    
    Validate Response Status    ${response}    200
    ${users}=    Set Variable    ${response.json()}
    
    FOR    ${user}    IN    @{users}
        Should Match Regexp    ${user['email']}    ^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}$
    END