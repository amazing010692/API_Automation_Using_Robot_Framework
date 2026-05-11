# API Automation Using Robot Framework

Industry-standard API test automation framework built with Robot Framework, designed for reusability and scalability across projects.

---

## Table of Contents

- [What Is This Project?](#what-is-this-project)
- [How It Works (Architecture)](#how-it-works-architecture)
- [Project Structure](#project-structure)
- [Understanding JSON Schema Validation](#understanding-json-schema-validation)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Running Tests](#running-tests)
- [Test Reports](#test-reports)
- [Available Tags](#available-tags)
- [Writing New Tests](#writing-new-tests)
- [Available Keywords Reference](#available-keywords-reference)
- [Best Practices](#best-practices)
- [CI/CD Integration](#cicd-integration)
- [Troubleshooting](#troubleshooting)

---

## What Is This Project?

This project automates **API testing** — it sends HTTP requests (GET, POST, PUT, PATCH, DELETE) to web APIs and verifies the responses are correct. Think of it like a robot that clicks buttons on a website, but instead it talks directly to the server behind the scenes.

**Why automate API tests?**
- Catch bugs before they reach users
- Run hundreds of checks in seconds
- Ensure nothing breaks when code changes
- Validate data formats, security, and performance

---

## How It Works (Architecture)

```
┌─────────────────────────────────────────────────────────────────┐
│                        TEST SUITES (tests/)                      │
│  auth_tests.robot | crud_api_tests.robot | performance_tests... │
│                                                                  │
│  Each file contains test cases that describe WHAT to test        │
└──────────────────────────────┬──────────────────────────────────┘
                               │ uses
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                   RESOURCE LAYER (resources/common.robot)         │
│                                                                  │
│  Imports all libraries and keywords so tests don't repeat setup  │
└──────────┬──────────────────────────────────┬───────────────────┘
           │ imports                           │ imports
           ▼                                  ▼
┌──────────────────────────┐    ┌──────────────────────────────┐
│  KEYWORDS                │    │  CONFIG                       │
│  (keywords/              │    │  (config/test_config.py)      │
│   api_keywords.robot)    │    │                               │
│                          │    │  Reads .env file and provides │
│  Reusable actions like:  │    │  URLs, tokens, timeouts       │
│  • Send GET Request      │    │  to all tests                 │
│  • Send POST Request     │    └──────────────────────────────┘
│  • Validate Response     │
│  • Measure Response Time │
│  • Validate JSON Field   │
│  • Get Auth Headers      │
└──────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│                    TEST DATA (test_data/)                         │
│                                                                  │
│  users.json          → Sample data to send in requests           │
│  invalid_users.json  → Bad data to test error handling           │
│  schemas/            → JSON Schema files that define the         │
│    user_schema.json     "shape" of valid API responses           │
│    post_schema.json                                              │
└─────────────────────────────────────────────────────────────────┘
```

**The flow in plain English:**

1. A **test case** (e.g., "Create New User") calls a **keyword** (e.g., `Send POST Request`)
2. The **keyword** uses the **config** to know which URL to hit
3. The keyword sends the HTTP request and returns the response
4. The test case **validates** the response (status code, data, schema)

---

## Project Structure

```
API_Automation_Using_Robot_Framework/
├── .github/workflows/         # CI/CD pipeline (runs tests automatically)
│   └── api-tests.yml         # GitHub Actions workflow
├── config/                    # Configuration files
│   ├── env.template          # Environment variables template
│   └── test_config.py        # Loads .env and exposes variables
├── keywords/                  # Reusable custom keywords (actions)
│   └── api_keywords.robot    # All HTTP operations + validation + utilities
├── resources/                 # Shared settings
│   └── common.robot          # Glues keywords + config together
├── tests/                     # Test suites (the actual tests)
│   ├── __init__.robot               # Suite-level documentation
│   ├── auth_tests.robot             # Login/register tests
│   ├── crud_api_tests.robot         # Create/Read/Update/Delete + Patch
│   ├── data_driven_tests.robot      # Tests from JSON files
│   ├── data_validation_tests.robot  # Schema + type + format validation
│   ├── performance_tests.robot      # Speed + load tests
│   └── weather_api_tests.robot      # Weather API (with retry logic)
├── test_data/                 # Test data files
│   ├── schemas/              # JSON Schema definitions
│   │   ├── user_schema.json  # What a valid user looks like
│   │   └── post_schema.json  # What a valid post looks like
│   ├── users.json            # Sample user data
│   └── invalid_users.json    # Invalid data for negative tests
├── results/                   # Test reports (generated after run)
│   └── .gitkeep             # Keeps folder in git
├── .gitignore                # Files git should ignore
├── requirements.txt          # Python packages to install
├── run_tests.bat             # Windows test runner
├── run_tests.sh              # Linux/Mac test runner
└── README.md                 # You are here!
```

---

## Understanding JSON Schema Validation

> **This section explains JSON Schema from scratch — no prior knowledge needed.**

### What is a JSON Schema?

A JSON Schema is a **blueprint** (a set of rules) that describes what valid JSON data should look like.

**Real-world analogy:** Think of a job application form:
- "Name" field → must be filled in, must be text
- "Age" field → must be a number, not text
- "Email" field → must look like `something@something.com`
- "Address" section → must contain street, city, and zip code

A JSON Schema does the **exact same thing** but for data that APIs send back.

### Why Do We Need It?

Without schema validation, you'd have to manually check every single field:
```robot
# Without schema — tedious, easy to miss fields:
Should Contain    ${user}    id
Should Contain    ${user}    name
Should Contain    ${user}    email
Should Contain    ${user}    address
Should Be True    isinstance($user['id'], int)
Should Be True    isinstance($user['name'], str)
# ... 20 more lines for nested fields ...
```

With schema validation, **one line** checks everything:
```robot
# With schema — checks ALL fields, types, and nesting at once:
Validate Json    user_schema.json    ${response.json()}
```

### How It Works Step by Step

```
Step 1: You define the "rules" in a .json file (the schema)
         ↓
Step 2: Your test fetches data from the API
         ↓
Step 3: The schema library compares the data against the rules
         ↓
Step 4: If data matches rules → TEST PASSES ✅
         If data breaks any rule → TEST FAILS ❌ (tells you exactly what's wrong)
```

### The Schema File Explained (Line by Line)

Here's `test_data/schemas/user_schema.json` with every line explained:

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
```
☝️ **What version of JSON Schema we're using.** Think of it like saying "this document follows English grammar rules." You can ignore this line.

```json
  "title": "User",
  "description": "Schema for a JSONPlaceholder user object",
```
☝️ **Human-readable labels.** These don't affect validation — they're just for documentation.

```json
  "type": "object",
```
☝️ **The response must be a JSON object** (data wrapped in `{ }`). Not an array `[ ]`, not a string, not a number.

```json
  "required": ["id", "name", "username", "email", "address", "phone", "website", "company"],
```
☝️ **These fields MUST exist.** If the API response is missing any of these, the test fails immediately.

```json
  "properties": {
    "id": { "type": "integer" },
```
☝️ **The `id` field must be a whole number** (1, 2, 3... not "one" or 1.5).

```json
    "name": { "type": "string", "minLength": 1 },
```
☝️ **The `name` field must be text AND at least 1 character long** (can't be empty `""`).

```json
    "email": { "type": "string", "format": "email" },
```
☝️ **The `email` field must be text AND look like a valid email** (has `@` and a domain).

```json
    "address": {
      "type": "object",
      "required": ["street", "suite", "city", "zipcode", "geo"],
      "properties": {
        "street": { "type": "string" },
        "suite": { "type": "string" },
        "city": { "type": "string" },
        "zipcode": { "type": "string" },
        "geo": {
          "type": "object",
          "required": ["lat", "lng"],
          "properties": {
            "lat": { "type": "string" },
            "lng": { "type": "string" }
          }
        }
      }
    },
```
☝️ **The `address` field is a nested object** — it has its own required fields and rules. The `geo` inside `address` is ANOTHER nested object with `lat` and `lng`. This is how you validate deeply nested data in one shot.

```json
    "phone": { "type": "string" },
    "website": { "type": "string" },
    "company": {
      "type": "object",
      "required": ["name", "catchPhrase", "bs"],
      "properties": {
        "name": { "type": "string" },
        "catchPhrase": { "type": "string" },
        "bs": { "type": "string" }
      }
    }
  }
}
```
☝️ **More fields with their rules.** `company` is another nested object that must have `name`, `catchPhrase`, and `bs`.

### What the API Actually Returns (Example)

When you call `GET /users/1`, the API returns something like:
```json
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {
      "lat": "-37.3159",
      "lng": "81.1496"
    }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
```

The schema checks: ✅ `id` is integer, ✅ `name` is string and not empty, ✅ `email` looks like an email, ✅ `address` has all required sub-fields, ✅ `geo` has `lat` and `lng`... **all in one validation call**.

### How Schema Validation Runs in Our Tests

In `tests/data_validation_tests.robot`:

```robot
*** Settings ***
Library    JSONSchemaLibrary    ${CURDIR}/../test_data/schemas   ← Tells Robot where schemas live

*** Test Cases ***
Validate User Against JSON Schema
    ${response}=    Send GET Request    /users/1               ← Step 1: Get data from API
    Validate Response Status    ${response}    200             ← Step 2: Check we got a 200 OK
    Validate Json    user_schema.json    ${response.json()}    ← Step 3: Validate against schema
```

**What happens behind the scenes:**
1. `Send GET Request` fetches user #1 from the API
2. `Validate Json` loads `user_schema.json` from the schemas folder
3. It compares every field in the response against the rules
4. If ANY rule is broken → test fails with a clear error message like:
   ```
   ValidationError: 'id' is a required property
   ```
   or
   ```
   ValidationError: 123 is not of type 'string' (at path: $.name)
   ```

### When to Use Schema Validation vs Field Checks

| Approach | Use When | Example |
|----------|----------|---------|
| **Schema validation** | Validate the entire response structure at once | `Validate Json    user_schema.json    ${response.json()}` |
| **Field checks** | Verify specific business values | `Validate JSON Field    ${response}    name    John` |
| **Both together** | Critical endpoints where structure AND values matter | Schema first, then specific assertions |

### How to Create Your Own Schema

1. **Look at what the API returns** — call the endpoint and see the JSON structure
2. **Create a `.json` file** in `test_data/schemas/`
3. **Define the rules** — what type each field should be, which are required
4. **Use it in your test** — `Validate Json    my_schema.json    ${response.json()}`

**Minimal schema example** (`test_data/schemas/post_schema.json`):
```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["userId", "id", "title", "body"],
  "properties": {
    "userId": { "type": "integer" },
    "id": { "type": "integer" },
    "title": { "type": "string", "minLength": 1 },
    "body": { "type": "string", "minLength": 1 }
  }
}
```

**Common schema rules you can use:**

| Rule | What It Does | Example |
|------|-------------|---------|
| `"type": "string"` | Must be text | `"name": { "type": "string" }` |
| `"type": "integer"` | Must be a whole number | `"id": { "type": "integer" }` |
| `"type": "number"` | Can be decimal | `"price": { "type": "number" }` |
| `"type": "boolean"` | Must be true/false | `"active": { "type": "boolean" }` |
| `"type": "array"` | Must be a list | `"tags": { "type": "array" }` |
| `"type": "object"` | Must be a nested object | `"address": { "type": "object" }` |
| `"minLength": 1` | String can't be empty | `"name": { "type": "string", "minLength": 1 }` |
| `"minimum": 0` | Number must be >= 0 | `"age": { "type": "integer", "minimum": 0 }` |
| `"format": "email"` | Must look like an email | `"email": { "type": "string", "format": "email" }` |
| `"enum": ["a", "b"]` | Must be one of these values | `"status": { "enum": ["active", "inactive"] }` |
| `"required": [...]` | These fields must exist | `"required": ["id", "name"]` |

---

## Prerequisites

- Python 3.8+
- pip (Python package manager)

## Public APIs Used (Free, No Keys Required)

| API | URL | Purpose |
|-----|-----|---------|
| JSONPlaceholder | https://jsonplaceholder.typicode.com | CRUD operations, validation, performance |
| ReqRes | https://reqres.in | Authentication and user management |
| DemoQA Weather | http://restapi.demoqa.com | Weather info (intermittent — has retry logic) |

---

## Setup

### 1. Clone the repository
```bash
git clone <repository-url>
cd API_Automation_Using_Robot_Framework
```

### 2. Create virtual environment (recommended)
```bash
# Linux/Mac
python3 -m venv venv
source venv/bin/activate

# Windows
python -m venv venv
venv\Scripts\activate
```

### 3. Install dependencies
```bash
pip install -r requirements.txt
```

### 4. Configure environment
```bash
cp config/env.template .env
# Edit .env with your values — never commit .env to version control
```

---

## Running Tests

### Quick Start
```bash
# Linux/Mac
chmod +x run_tests.sh
./run_tests.sh

# Windows
run_tests.bat
```

### Run Specific Tests

```bash
# Run all tests
robot --outputdir results tests/

# Run a single test file
robot --outputdir results tests/crud_api_tests.robot

# Run by tag
robot --outputdir results --include smoke tests/
robot --outputdir results --include auth tests/
robot --outputdir results --include crud tests/
robot --outputdir results --include performance tests/
robot --outputdir results --include validation tests/
robot --outputdir results --include data-driven tests/

# Skip flaky weather tests
robot --outputdir results --exclude weather tests/

# Skip negative/error tests
robot --outputdir results --exclude negative tests/

# Run for a specific environment
ENVIRONMENT=staging robot --outputdir results tests/
```

---

## Test Reports

After running tests, open these files in your browser from `results/`:

| File | What It Shows |
|------|---------------|
| `report.html` | High-level pass/fail summary |
| `log.html` | Detailed step-by-step execution log |
| `output.xml` | Machine-readable results (for CI/CD tools) |

---

## Available Tags

| Tag | Description |
|-----|-------------|
| `smoke` | Critical path tests (run these first) |
| `regression` | Full regression suite |
| `auth` | Authentication tests |
| `crud` | Create/Read/Update/Delete tests |
| `performance` | Speed and load tests |
| `validation` | Data validation and schema tests |
| `data-driven` | Tests powered by JSON data files |
| `negative` | Error/failure scenarios |
| `weather` | Weather API tests (may be flaky) |
| `get`, `post`, `put`, `patch`, `delete` | Filter by HTTP method |

---

## Writing New Tests

### Step 1: Create a test file in `tests/`

```robot
*** Settings ***
Documentation    Describe what this test suite covers
Resource         ../resources/common.robot
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Test Cases ***
My First Test
    [Documentation]    What this specific test verifies
    [Tags]    smoke    get
    ${response}=    Send GET Request    /users/1
    Validate Response Status    ${response}    200
    Validate JSON Field    ${response}    id    1
```

### Step 2: Add custom keywords (if needed)

Add to `keywords/api_keywords.robot` or create a new keyword file:
```robot
*** Keywords ***
Verify User Exists
    [Documentation]    Checks that a user ID returns 200
    [Arguments]    ${user_id}
    ${response}=    Send GET Request    /users/${user_id}
    Validate Response Status    ${response}    200
    RETURN    ${response}
```

### Step 3: Add a JSON schema (if validating structure)

Create `test_data/schemas/my_schema.json`:
```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["id", "title"],
  "properties": {
    "id": { "type": "integer" },
    "title": { "type": "string", "minLength": 1 }
  }
}
```

Then use it in your test:
```robot
*** Settings ***
Library    JSONSchemaLibrary    ${CURDIR}/../test_data/schemas

*** Test Cases ***
Validate My Endpoint Schema
    ${response}=    Send GET Request    /my-endpoint
    Validate Json    my_schema.json    ${response.json()}
```

---

## Available Keywords Reference

These are the reusable keywords in `keywords/api_keywords.robot`:

### HTTP Request Keywords

| Keyword | Arguments | Description |
|---------|-----------|-------------|
| `Create API Session` | base_url, alias | Opens a connection to an API |
| `Send GET Request` | endpoint, headers, params, expected_status, alias | Sends a GET request |
| `Send POST Request` | endpoint, data, headers, expected_status, alias | Sends a POST request |
| `Send PUT Request` | endpoint, data, headers, expected_status, alias | Sends a PUT (full update) |
| `Send PATCH Request` | endpoint, data, headers, expected_status, alias | Sends a PATCH (partial update) |
| `Send DELETE Request` | endpoint, headers, expected_status, alias | Sends a DELETE request |

### Validation Keywords

| Keyword | Arguments | Description |
|---------|-----------|-------------|
| `Validate Response Status` | response, expected_status | Checks HTTP status code |
| `Validate Response Contains` | response, expected_text | Checks response body text |
| `Validate Response Header` | response, header_name, expected_value | Checks response header |
| `Validate JSON Field` | response, field, expected_value | Checks a JSON field value |
| `Validate JSON Field Exists` | response, field | Checks a JSON field exists |

### Auth & Utility Keywords

| Keyword | Arguments | Description |
|---------|-----------|-------------|
| `Get Auth Headers` | token | Returns Bearer token headers |
| `Get API Key Headers` | api_key, header_name | Returns API key headers |
| `Measure Response Time` | endpoint, max_time, alias | GET + assert time < limit |
| `Get JSON Field` | response, field | Extracts a field value from response |
| `Log API Response` | response | Logs status and body for debugging |

### The `expected_status` Parameter

By default, RequestsLibrary raises an exception on non-2xx responses. The `expected_status` parameter tells it "I expect this status, don't crash":

```robot
# Without expected_status — this would CRASH on 400:
${response}=    Send POST Request    /login    ${bad_data}    # ❌ Exception!

# With expected_status — this handles 400 gracefully:
${response}=    Send POST Request    /login    ${bad_data}    expected_status=400    # ✅ Works!

# Accept ANY status (useful for negative tests):
${response}=    Send GET Request    /unknown    expected_status=any    # ✅ Never crashes
```

---

## Best Practices

1. **Security** — Never hardcode credentials; use `.env` or a secrets manager
2. **Reusability** — Use the keyword layer; never write raw HTTP calls in tests
3. **Organization** — One test file per feature/endpoint
4. **Tagging** — Tag every test so you can run subsets easily
5. **Schema Validation** — Use JSON schemas for structural checks, field assertions for values
6. **Data-Driven** — Keep test data in `test_data/` JSON files, not hardcoded
7. **Documentation** — Add `[Documentation]` to every test case and keyword
8. **Use `RETURN`** — Never use the deprecated `[Return]` (RF 6.x+)
9. **expected_status** — Always pass `expected_status` for negative tests (4xx/5xx)
10. **Retry Logic** — Use `Wait Until Keyword Succeeds` for flaky external APIs

---

## CI/CD Integration

This project includes a GitHub Actions workflow (`.github/workflows/api-tests.yml`) that:
- Runs on every push and pull request
- Installs Python 3.9 and dependencies
- Executes all tests
- Uploads results as downloadable artifacts

To use it: just push to GitHub — it runs automatically.

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `ModuleNotFoundError` | Run `pip install -r requirements.txt` |
| Session/connection error | Check BASE_URL in `.env` or environment variables |
| Auth tests failing | Verify `REQRES_BASE_URL` is `https://reqres.in/api` |
| Weather tests failing | API may be down — skip with `--exclude weather` |
| Schema validation error | Check your JSON schema syntax at [jsonschemavalidator.net](https://www.jsonschemavalidator.net/) |
| `[Return] is deprecated` | Replace with `RETURN` (already fixed in this project) |
| `HTTPError` on 4xx response | Add `expected_status=4xx` to your request keyword call |

---

## Author

**Prepared by**: Janielle Joy S. Gregorio
**LinkedIn**: [linkedin.com/in/janiellejoygregorio](https://linkedin.com/in/janiellejoygregorio)
