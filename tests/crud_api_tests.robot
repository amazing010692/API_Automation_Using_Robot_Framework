*** Settings ***
Documentation    JSONPlaceholder API CRUD operations test suite.
...              Covers all HTTP methods: GET, POST, PUT, PATCH, DELETE.
Resource         ../resources/common.robot
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${USERS_ENDPOINT}    /users
${POSTS_ENDPOINT}    /posts

*** Test Cases ***
Create New User
    [Documentation]    Test POST request to create a new user
    [Tags]    crud    post    users    smoke

    ${user_data}=    Create Dictionary    name=John Doe    email=john@example.com    username=johndoe
    ${response}=    Send POST Request    ${USERS_ENDPOINT}    ${user_data}

    Validate Response Status    ${response}    201
    Validate JSON Field Exists    ${response}    id
    Validate JSON Field    ${response}    name    John Doe

Get All Users
    [Documentation]    Test GET request to retrieve all users
    [Tags]    crud    get    users    regression

    ${response}=    Send GET Request    ${USERS_ENDPOINT}

    Validate Response Status    ${response}    200
    Should Not Be Empty    ${response.json()}
    ${users_count}=    Get Length    ${response.json()}
    Should Be True    ${users_count} == 10

Get User By ID
    [Documentation]    Test GET request to retrieve specific user
    [Tags]    crud    get    users

    ${response}=    Send GET Request    ${USERS_ENDPOINT}/1

    Validate Response Status    ${response}    200
    Should Be Equal As Numbers    ${response.json()['id']}    1
    Validate JSON Field Exists    ${response}    name
    Validate JSON Field Exists    ${response}    email

Update User With PUT
    [Documentation]    Test PUT request to fully replace user information
    [Tags]    crud    put    users

    ${updated_data}=    Create Dictionary    name=Jane Doe    email=jane@example.com    username=janedoe
    ${response}=    Send PUT Request    ${USERS_ENDPOINT}/1    ${updated_data}

    Validate Response Status    ${response}    200
    Validate JSON Field    ${response}    name    Jane Doe
    Validate JSON Field    ${response}    email    jane@example.com

Partial Update User With PATCH
    [Documentation]    Test PATCH request to partially update user information
    [Tags]    crud    patch    users

    ${patch_data}=    Create Dictionary    name=Updated Name
    ${response}=    Send PATCH Request    ${USERS_ENDPOINT}/1    ${patch_data}

    Validate Response Status    ${response}    200
    Validate JSON Field    ${response}    name    Updated Name

Delete User
    [Documentation]    Test DELETE request to remove user
    [Tags]    crud    delete    users

    ${response}=    Send DELETE Request    ${USERS_ENDPOINT}/1

    Validate Response Status    ${response}    200

Get Non-Existent User
    [Documentation]    Test GET request for non-existent user returns 404
    [Tags]    crud    negative    get    users

    ${response}=    Send GET Request    ${USERS_ENDPOINT}/999    expected_status=404

    Validate Response Status    ${response}    404

Create New Post
    [Documentation]    Test POST request to create a new post
    [Tags]    crud    post    posts

    ${post_data}=    Create Dictionary    title=Test Post    body=This is a test post    userId=${1}
    ${response}=    Send POST Request    ${POSTS_ENDPOINT}    ${post_data}

    Validate Response Status    ${response}    201
    Validate JSON Field    ${response}    title    Test Post
    Should Be Equal As Numbers    ${response.json()['userId']}    1
