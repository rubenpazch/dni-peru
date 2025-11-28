require "spec_helper"

RSpec.describe "DniPeru errors" do
  describe DniPeru::Error do
    it "is a StandardError" do
      expect(described_class.new).to be_a(StandardError)
    end

    it "accepts a message" do
      error = described_class.new("Custom error message")
      expect(error.message).to eq("Custom error message")
    end
  end

  describe DniPeru::InvalidDniError do
    it "inherits from DniPeru::Error" do
      expect(described_class.new).to be_a(DniPeru::Error)
    end

    it "can be raised with a message" do
      expect do
        raise DniPeru::InvalidDniError, "DNI must be 8 digits"
      end.to raise_error(DniPeru::InvalidDniError, "DNI must be 8 digits")
    end
  end

  describe DniPeru::InvalidProviderError do
    it "inherits from DniPeru::Error" do
      expect(described_class.new).to be_a(DniPeru::Error)
    end
  end

  describe DniPeru::ConnectionError do
    it "inherits from DniPeru::Error" do
      expect(described_class.new).to be_a(DniPeru::Error)
    end
  end

  describe DniPeru::ApiError do
    it "inherits from DniPeru::Error" do
      expect(described_class.new).to be_a(DniPeru::Error)
    end
  end

  describe DniPeru::NotFoundError do
    it "inherits from DniPeru::ApiError" do
      expect(described_class.new).to be_a(DniPeru::ApiError)
    end

    it "inherits from DniPeru::Error through ApiError" do
      expect(described_class.new).to be_a(DniPeru::Error)
    end
  end

  describe DniPeru::UnauthorizedError do
    it "inherits from DniPeru::ApiError" do
      expect(described_class.new).to be_a(DniPeru::ApiError)
    end
  end

  describe DniPeru::RateLimitError do
    it "inherits from DniPeru::ApiError" do
      expect(described_class.new).to be_a(DniPeru::ApiError)
    end
  end

  describe "error hierarchy" do
    it "allows catching all errors with DniPeru::Error" do
      errors_caught = []

      [
        DniPeru::InvalidDniError,
        DniPeru::InvalidProviderError,
        DniPeru::ConnectionError,
        DniPeru::ApiError,
        DniPeru::NotFoundError,
        DniPeru::UnauthorizedError,
        DniPeru::RateLimitError
      ].each do |error_class|
        raise error_class, "test"
      rescue DniPeru::Error => e
        errors_caught << e.class
      end

      expect(errors_caught.size).to eq(7)
    end

    it "allows catching API-specific errors with DniPeru::ApiError" do
      api_errors_caught = []

      [
        DniPeru::NotFoundError,
        DniPeru::UnauthorizedError,
        DniPeru::RateLimitError,
        DniPeru::ApiError
      ].each do |error_class|
        raise error_class, "test"
      rescue DniPeru::ApiError => e
        api_errors_caught << e.class
      end

      expect(api_errors_caught.size).to eq(4)
    end
  end
end
