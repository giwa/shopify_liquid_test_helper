Gem::Specification.new do |spec|
  spec.name          = "shopify_liquid_test_helper"
  spec.version       = "0.2.0"
  spec.authors       = ["Ken Takagiwa"]
  spec.email         = ["ugw.gi.world@gmail.com"]

  spec.summary       = "A helper for testing Shopify Liquid templates"
  spec.description   = "This gem provides helper methods and custom tags for testing Shopify Liquid templates"
  spec.homepage      = "https://github.com/giwa/shopify_liquid_test_helper"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 3.1"

  spec.files         = Dir.glob("{lib,spec}/**/*") + %w(README.md Rakefile)
  spec.require_paths = ["lib"]

  spec.add_dependency "liquid", "~> 5.6"
  spec.add_dependency "shopify_liquid_simulator", "~> 0.1", ">= 0.1.2"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
