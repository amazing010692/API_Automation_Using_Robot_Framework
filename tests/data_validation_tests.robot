*** Settings ***
Documentation    JSONPlaceholder API data validation and JSON schema tests.
...              Validates response structure, data types, formats, and full schema compliance.
Resource         ../resources/common.robot
Library          JSONSchemaLibrary    ${CURDIR}/../test_data/schemas
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${USERS_ENDPOINT}    /users
${POSTS_ENDPOINT}    /posts

*** Test Cases ***
Validate User Against JSON Schema
    [Documentation]    Validate full user response matches JSON schema definition
    [Tags]    validation    schema    get    users    smoke

    ${response}=    Send GET Request    ${USERS_ENDPOINT}/1

    Validate Response Status    ${response}    200
    Validate Response Header    ${response}    Content-Type    application/json
    Validate Json    user_schema.json    ${response.json()}

Validate Post Against JSON Schema
    [Documentation]    Validate full post response matches JSON schema definition
    [Tags]    validation    schema    get    posts

    ${response}=    Send GET Request    ${POSTS_ENDPOINT}/1

    Validate Response Status    ${response}    200
    Validate Response Header    ${response}    Content-Type    application/json
    Validate Json    post_schema.json    ${response.json()}

Validate All Users Match Schema
    [Documentation]    Validate every user in the list matches the schema
    [Tags]    validation    schema    get    users    regression

    ${response}=    Send GET Request    ${USERS_ENDPOINT}

    Validate Response Status    ${response}    200
    ${users}=    Set Variable    ${response.json()}

    FOR    ${user}    IN    @{users}
        Validate Json    user_schema.json    ${user}
    END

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

Validate Post Creation Required Fields
    [Documentation]    Test POST request with incomplete data
    [Tags]    validation    negative    post    posts

    ${incomplete_data}=    Create Dictionary    title=Test Post
    ${response}=    Send POST Request    ${POSTS_ENDPOINT}    ${incomplete_data}

    # JSONPlaceholder accepts incomplete data (returns 201)
    # In a real API, this would return 400
    Validate Response Status    ${response}    201

Validate Email Format
    [Documentation]    Test all user emails match valid email format
    [Tags]    validation    format    get    users

    ${response}=    Send GET Request    ${USERS_ENDPOINT}

    Validate Response Status    ${response}    200
    ${users}=    Set Variable    ${response.json()}

    FOR    ${user}    IN    @{users}
        Should Match Regexp    ${user['email']}    ^[\\w\\.-]+@[\\w\\.-]+\\.[a-zA-Z]{2,}$
    END
