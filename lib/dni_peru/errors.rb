module DniPeru
  class Error < StandardError; end
  class InvalidDniError < Error; end
  class InvalidProviderError < Error; end
  class ConnectionError < Error; end
  class ApiError < Error; end
  class NotFoundError < ApiError; end
  class UnauthorizedError < ApiError; end
  class RateLimitError < ApiError; end
end
