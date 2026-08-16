# frozen_string_literal: true

require_relative "lib/boundry/version"

Gem::Specification.new do |spec|
  spec.name = "boundry"
  spec.version = Boundry::VERSION
  spec.authors = ["Boundry"]
  spec.email = ["hello@boundry.dev"]
  spec.summary = "The official Ruby SDK for Boundry regional email"
  spec.description = "Send and manage regional transactional email with Boundry."
  spec.homepage = "https://boundry.dev"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.7"
  spec.metadata = {
    "source_code_uri" => "https://github.com/flindev/boundry-api/tree/main/packages/ruby",
    "documentation_uri" => "https://boundry.dev/docs/sdks/ruby",
    "bug_tracker_uri" => "https://github.com/flindev/boundry-api/issues",
    "rubygems_mfa_required" => "true"
  }
  spec.files = Dir["lib/**/*", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]
  spec.add_dependency "typhoeus", ">= 1.0.1", "< 2"
  spec.add_development_dependency "rake", ">= 13", "< 14"
  spec.add_development_dependency "rspec", ">= 3.12", "< 4"
end
