## [Unreleased]

## [0.1.0] - 2025-11-28

### Added
- Initial release
- Support for multiple API providers
- Built-in providers: Decolecta (decolecta.com) and ApiPeruDev (apiperu.dev)
- Decolecta as default provider (official RENIEC data source)
- Configuration system with API key management
- Comprehensive error handling
- Response normalization across providers
- DNI validation (8-digit format)
- Configurable timeouts and automatic retries
- Full documentation and usage examples
- RSpec test suite with WebMock
- Rails integration guide

### Security
- HTTPS-only connections
- Bearer token authentication
- API key validation
- Backend-only access (CORS disabled)
