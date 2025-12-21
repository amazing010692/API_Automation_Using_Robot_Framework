import os
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# Environment URLs
DEV_BASE_URL = os.getenv('DEV_BASE_URL', 'https://jsonplaceholder.typicode.com')
STAGING_BASE_URL = os.getenv('STAGING_BASE_URL', 'https://jsonplaceholder.typicode.com')
PROD_BASE_URL = os.getenv('PROD_BASE_URL', 'https://jsonplaceholder.typicode.com')
REQRES_BASE_URL = os.getenv('REQRES_BASE_URL', 'https://reqres.in/api')

# Authentication
API_TOKEN = os.getenv('API_TOKEN', '')
API_KEY = os.getenv('API_KEY', '')

# Test Configuration
DEFAULT_TIMEOUT = int(os.getenv('DEFAULT_TIMEOUT', '30'))
RETRY_COUNT = int(os.getenv('RETRY_COUNT', '3'))

# Environment selection
ENVIRONMENT = os.getenv('ENVIRONMENT', 'dev').lower()

BASE_URL_MAP = {
    'dev': DEV_BASE_URL,
    'staging': STAGING_BASE_URL,
    'prod': PROD_BASE_URL
}

BASE_URL = BASE_URL_MAP.get(ENVIRONMENT, DEV_BASE_URL)