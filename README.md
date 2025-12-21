# API Automation Using Robot Framework

Industry-standard API test automation framework built with Robot Framework, designed for reusability and scalability across projects.

## Project Structure

```
API_Automation_Using_Robot_Framework/
├── config/                    # Configuration files
│   ├── env.template          # Environment variables template
│   └── test_config.py        # Test configuration loader
├── keywords/                  # Reusable custom keywords
│   └── api_keywords.robot    # Common API operations
├── resources/                 # Shared resources
│   └── common.robot          # Common settings and imports
├── tests/                     # Test suites
│   ├── weather_api_tests.robot      # Weather API tests
│   ├── auth_tests.robot             # Authentication tests (ReqRes API)
│   ├── crud_api_tests.robot         # CRUD operations (JSONPlaceholder)
│   ├── data_validation_tests.robot  # Data validation tests
│   ├── performance_tests.robot      # Performance and load tests
│   └── data_driven_tests.robot      # Data-driven test scenarios
├── test_data/                 # Test data files
│   ├── users.json            # Sample user data
│   └── invalid_users.json    # Invalid data for negative tests
├── results/                   # Test execution results
├── .gitignore                # Git ignore rules
├── requirements.txt          # Python dependencies
├── run_tests.bat             # Windows test runner script
├── run_tests.sh              # Linux/Mac test runner script
└── README.md                 # This file
```

## Prerequisites

- Python 3.8+
- pip (Python package manager)

## Public APIs Used for Demo

This framework uses publicly available APIs for demonstration:
- **JSONPlaceholder** (https://jsonplaceholder.typicode.com) - CRUD operations, validation, performance tests
- **ReqRes** (https://reqres.in) - Authentication and user management tests
- **DemoQA Weather API** (http://restapi.demoqa.com) - Weather information tests

No API keys required for basic testing!

## Setup

### 1. Clone the repository
```bash
git clone <repository-url>
cd API_Automation_Using_Robot_Framework
```

### 2. Create virtual environment (recommended)
```bash
# Windows
python -m venv venv
venv\Scripts\activate

# Linux/Mac
python3 -m venv venv
source venv/bin/activate
```

### 3. Install dependencies
```bash
pip install -r requirements.txt
```

### 4. Configure environment
```bash
# Copy the template
cp config/env.template .env

# Edit .env with your actual values
# Never commit .env to version control
```

### 5. Set environment variables (alternative to .env)
```bash
# Windows
set ENVIRONMENT=dev
set API_TOKEN=your_token_here

# Linux/Mac
export ENVIRONMENT=dev
export API_TOKEN=your_token_here
```

## Running Tests

### Quick Start (Recommended)
```bash
# Windows
run_tests.bat

# Linux/Mac
chmod +x run_tests.sh
./run_tests.sh
```

### Manual Execution

#### Run all tests
```bash
robot --outputdir results tests/
```

#### Run specific test suite
```bash
robot --outputdir results tests/weather_api_tests.robot
```

#### Run tests by tags
```bash
# Run smoke tests only
robot --outputdir results --include smoke tests/

# Run authentication tests
robot --outputdir results --include auth tests/

# Run CRUD operation tests
robot --outputdir results --include crud tests/

# Run performance tests
robot --outputdir results --include performance tests/

# Run validation tests
robot --outputdir results --include validation tests/

# Run data-driven tests
robot --outputdir results --include data-driven tests/

# Exclude negative tests
robot --outputdir results --exclude negative tests/
```

#### Run tests for specific environment
```bash
# Windows
set ENVIRONMENT=staging
robot --outputdir results tests/

# Linux/Mac
ENVIRONMENT=staging robot --outputdir results tests/
```

## Test Reports

After execution, view reports in the `results/` directory:
- `report.html` - High-level test report with pass/fail summary
- `log.html` - Detailed execution log with step-by-step information
- `output.xml` - Machine-readable results for CI/CD integration

**Note**: These files are automatically generated and should not be committed to version control.

## Writing New Tests

### 1. Create a new test file in `tests/`
```robot
*** Settings ***
Documentation    Your test suite description
Resource         ../resources/common.robot
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Test Cases ***
Your Test Case
    [Documentation]    Test description
    [Tags]    your-tags
    
    ${response}=    Send GET Request    /your-endpoint
    Validate Response Status    ${response}    200
```

### 2. Add custom keywords in `keywords/`
```robot
*** Keywords ***
Your Custom Keyword
    [Documentation]    Keyword description
    [Arguments]    ${arg1}    ${arg2}
    # Your implementation
```

## Best Practices

1. **Security**: Never hardcode credentials in test files
   - Use environment variables or secrets manager
   - Add `.env` to `.gitignore`

2. **Reusability**: Use keywords for common operations
   - Keep test cases readable and maintainable
   - Abstract API calls into keywords

3. **Organization**: Follow the directory structure
   - Tests in `tests/`
   - Keywords in `keywords/`
   - Config in `config/`

4. **Tagging**: Use meaningful tags
   - `smoke`, `regression`, `auth`, `crud`, `performance`, `validation`, `data-driven`
   - `get`, `post`, `put`, `delete` for HTTP methods
   - `negative` for error scenarios
   - Enables selective test execution

5. **Data-Driven Testing**: Use external data files
   - JSON files in `test_data/` directory
   - Separate valid and invalid test data
   - Bulk operations and validation

6. **Documentation**: Document all test cases and keywords
   - Use `[Documentation]` setting
   - Explain purpose and expected behavior

## CI/CD Integration

### GitHub Actions Example
```yaml
name: API Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-python@v2
        with:
          python-version: '3.9'
      - run: pip install -r requirements.txt
      - run: robot --outputdir results tests/
      - uses: actions/upload-artifact@v2
        if: always()
        with:
          name: test-results
          path: results/
```

## Troubleshooting

### Common Issues

**Import Error**: Ensure all dependencies are installed
```bash
pip install -r requirements.txt
```

**Session Error**: Check base URL configuration
```bash
# Verify .env file or environment variables
```

**Authentication Error**: Verify API tokens are set correctly
```bash
# Check API_TOKEN in .env or environment
```

## Contributing

1. Create feature branch
2. Follow existing code structure
3. Add tests for new features
4. Update documentation
5. Submit pull request

## Author

**Prepared by**: Janielle Joy S. Gregorio  
**LinkedIn**: [linkedin.com/in/janiellejoygregorio](https://linkedin.com/in/janiellejoygregorio)