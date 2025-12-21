*** Settings ***
Documentation    JSONPlaceholder API CRUD operations test suite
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
    Should Contain    ${response.json()}    id
    Should Be Equal    ${response.json()['name']}    John Doe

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
    Should Contain    ${response.json()}    name
    Should Contain    ${response.json()}    email

Update User
    [Documentation]    Test PUT request to update user information
    [Tags]    crud    put    users
    
    ${updated_data}=    Create Dictionary    name=Jane Doe    email=jane@example.com    username=janedoe
    ${response}=    Send PUT Request    ${USERS_ENDPOINT}/1    ${updated_data}
    
    Validate Response Status    ${response}    200
    Should Be Equal    ${response.json()['name']}    Jane Doe
    Should Be Equal    ${response.json()['email']}    jane@example.com

Delete User
    [Documentation]    Test DELETE request to remove user
    [Tags]    crud    delete    users
    
    ${response}=    Send DELETE Request    ${USERS_ENDPOINT}/1
    
    Validate Response Status    ${response}    200

Get Non-Existent User
    [Documentation]    Test GET request for non-existent user
    [Tags]    crud    negative    get    users
    
    ${response}=    Send GET Request    ${USERS_ENDPOINT}/999
    
    Validate Response Status    ${response}    404

Create New Post
    [Documentation]    Test POST request to create a new post
    [Tags]    crud    post    posts
    
    ${post_data}=    Create Dictionary    title=Test Post    body=This is a test post    userId=1
    ${response}=    Send POST Request    ${POSTS_ENDPOINT}    ${post_data}
    
    Validate Response Status    ${response}    201
    Should Be Equal    ${response.json()['title']}    Test Post
    Should Be Equal As Numbers    ${response.json()['userId']}    1