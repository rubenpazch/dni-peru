require_relative "lib/dni_peru/version"

Gem::Specification.new do |spec|
  spec.name          = "dni_peru"
  spec.version       = DniPeru::VERSION
  spec.authors       = ["Ruben Paz"]
  spec.email         = ["rubenpazch@gmail.com"]

  spec.summary       = "Ruby gem to query DNI information from Peruvian API providers"
  spec.description   = "A flexible Ruby gem that provides a unified interface to query DNI " \
                       "(Documento Nacional de Identidad) information from multiple Peruvian API providers."
  spec.homepage      = "https://github.com/rubenpazch/dni-peru"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/rubenpazch/dni-peru"
  spec.metadata["changelog_uri"] = "https://github.com/rubenpazch/dni-peru/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject do |f|
      (f == __FILE__) || f.match(%r{\A(?:(?:bin|test|spec|features)/|\.(?:git|travis|circleci)|appveyor)})
    end
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "faraday-retry", "~> 2.0"
end
