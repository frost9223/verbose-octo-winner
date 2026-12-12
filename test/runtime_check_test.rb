require "open3"
require "rbconfig"

CLI = File.expand_path("../bin/runtime-check", __dir__)
USAGE = <<~TEXT
  Usage: runtime-check [--expect ENGINE | --help]
  Engines: ruby, jruby, truffleruby
TEXT
REPORT = <<~TEXT
  Engine: #{RUBY_ENGINE}
  Ruby version: #{RUBY_VERSION}
  Engine version: #{RUBY_ENGINE_VERSION}
  Platform: #{RUBY_PLATFORM}
TEXT

def check(args, stdout: "", stderr: "", exit_code: 0)
  output, errors, status = Open3.capture3(RbConfig.ruby, CLI, *args)
  actual = [output, errors, status.exitstatus]
  expected = [stdout, stderr, exit_code]
  return if actual == expected

  raise "#{args.inspect}: expected #{expected.inspect}, received #{actual.inspect}"
end

other_engine = (%w[ruby jruby truffleruby] - [RUBY_ENGINE]).first

check([], stdout: REPORT)
check(["--expect", RUBY_ENGINE], stdout: REPORT)
check(["--expect", other_engine], stderr: "Expected engine #{other_engine}, found #{RUBY_ENGINE}.\n", exit_code: 1)
check(["--expect"], stderr: USAGE, exit_code: 2)
check(["--expect", "unknown"], stderr: USAGE, exit_code: 2)
check(["--help"], stdout: USAGE)

puts "Runtime check passed on #{RUBY_ENGINE} #{RUBY_ENGINE_VERSION}."
