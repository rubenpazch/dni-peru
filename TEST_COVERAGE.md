# Test Coverage Report

## Test Suite Structure

```
spec/
├── client_spec.rb              # Client initialization and query logic
├── configuration_spec.rb       # Configuration and API key management
├── dni_peru_spec.rb           # Main module interface
├── errors_spec.rb             # Error classes and hierarchy
├── response_spec.rb           # Response parsing and formatting
└── providers/
    ├── base_spec.rb           # Base provider functionality
    ├── decolecta_spec.rb      # Decolecta provider integration
    └── api_peru_dev_spec.rb   # ApiPeruDev provider integration
```

## Coverage Areas

### ✅ Core Functionality
- [x] **DniPeru Module** - Main interface and delegation
- [x] **Configuration** - Default settings, API key storage
- [x] **Client** - Provider selection, DNI validation, error wrapping
- [x] **Response** - Data parsing, normalization, full name generation
- [x] **Errors** - All error types and hierarchy

### ✅ Providers
- [x] **Base Provider** - Connection setup, response parsing, error handling
- [x] **Decolecta** - API integration, authentication, data normalization
- [x] **ApiPeruDev** - API integration, nested data handling

### ✅ Test Scenarios

#### Configuration Tests
- Default provider and timeout settings
- API key storage and retrieval
- Multiple provider support
- Key overwriting

#### Client Tests  
- Provider initialization
- DNI format validation (empty, short, invalid characters)
- Integer to string conversion
- Provider delegation
- Faraday error wrapping
- Default configuration fallback

#### Provider Tests
- API authentication (with/without keys)
- Successful responses (200)
- Error responses (401, 404, 429, 500)
- Data normalization
- Connection configuration
- Response building

#### Response Tests
- Symbol and string key parsing
- Different key formats (camelCase, snake_case)
- Full name generation
- Success validation
- Hash conversion
- Raw data preservation

#### Error Tests
- Error inheritance hierarchy
- Custom error messages
- Error catching patterns
- API vs non-API error distinction

## Running Tests

### Run all tests
```bash
bundle exec rspec
```

### Run with coverage
```bash
COVERAGE=true bundle exec rspec
```

### Run specific test file
```bash
bundle exec rspec spec/client_spec.rb
```

### Run specific test
```bash
bundle exec rspec spec/client_spec.rb:15
```

### Run with documentation format
```bash
bundle exec rspec --format documentation
```

## Expected Coverage

With the comprehensive test suite, we should achieve:

- **Overall Coverage**: ~95-100%
- **Core Classes**: 100%
- **Providers**: ~95% (some edge cases may be hard to simulate)
- **Error Handling**: 100%

## Key Test Dependencies

- **RSpec** - Testing framework
- **WebMock** - HTTP request stubbing
- **SimpleCov** - Coverage reporting

## Coverage Report Location

After running tests with `COVERAGE=true`, view the report at:
```
coverage/index.html
```

Open in browser:
```bash
open coverage/index.html
```
