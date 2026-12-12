Gem::Specification.new do |spec|
  spec.name = "ruby-runtime-check"
  spec.version = "0.1.0"
  spec.summary = "Check which Ruby runtime is active"
  spec.description = "Report the active Ruby implementation, versions, and platform in text or JSON."
  spec.authors = ["Ruby Runtime Check contributors"]
  spec.homepage = "https://github.com/frost9223/verbose-octo-winner"
  spec.license = "Apache-2.0"
  spec.required_ruby_version = ">= 2.3"

  spec.files = %w[LICENSE README.md bin/runtime-check]
  spec.bindir = "bin"
  spec.executables = ["runtime-check"]
end
