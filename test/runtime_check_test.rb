require "json"
require "open3"
require "rbconfig"

CLI = File.expand_path("../bin/runtime-check", __dir__)
USAGE = <<~TEXT
  Usage: runtime-check [--json] [--expect ENGINE] | --help
  Engines: ruby, jruby, truffleruby
TEXT
JSON_REPORT = {
  "engine" => RUBY_ENGINE,
  "ruby_version" => RUBY_VERSION,
  "engine_version" => RUBY_ENGINE_VERSION,
  "platform" => RUBY_PLATFORM,
}
REPORT = <<~TEXT
  Engine: #{RUBY_ENGINE}
  Ruby version: #{RUBY_VERSION}
  Engine version: #{RUBY_ENGINE_VERSION}
  Platform: #{RUBY_PLATFORM}
TEXT

def check(args, stdout: "", stderr: "", exit_code: 0)
  output, errors, status = Open3.capture3(RbConfig.ruby, CLI, *args)
  output = JSON.parse(output) if stdout.is_a?(Hash)
  actual = [output, errors, status.exitstatus]
  expected = [stdout, stderr, exit_code]
  return if actual == expected

  raise "#{args.inspect}: expected #{expected.inspect}, received #{actual.inspect}"
end

other_engine = (%w[ruby jruby truffleruby] - [RUBY_ENGINE]).first
mismatch = "Expected engine #{other_engine}, found #{RUBY_ENGINE}.\n"

check([], stdout: REPORT)
check(["--expect", RUBY_ENGINE], stdout: REPORT)
check(["--expect", other_engine], stderr: mismatch, exit_code: 1)
check(["--expect"], stderr: USAGE, exit_code: 2)
check(["--expect", "unknown"], stderr: USAGE, exit_code: 2)
check(["--help"], stdout: USAGE)
check(["--json"], stdout: JSON_REPORT)
check(["--json", "--expect", RUBY_ENGINE], stdout: JSON_REPORT)
check(["--expect", RUBY_ENGINE, "--json"], stdout: JSON_REPORT)
check(["--json", "--expect", other_engine], stderr: mismatch, exit_code: 1)
check(["--expect", "--json", RUBY_ENGINE], stderr: USAGE, exit_code: 2)
check(["--json", "--json"], stderr: USAGE, exit_code: 2)
check(["--json", "--help"], stderr: USAGE, exit_code: 2)

puts "Runtime check passed on #{RUBY_ENGINE} #{RUBY_ENGINE_VERSION}."
