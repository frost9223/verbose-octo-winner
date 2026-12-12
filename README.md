# Ruby runtime check

Verify which Ruby implementation runs your project. The check reports the
engine, Ruby language version, engine version, and platform. It can also fail a
setup check when a different Ruby is first on `PATH`.

## Run it

Install the runtime you want to check and use its launcher from this directory.
No gems are required.

| Runtime | Installation guide | Command |
| --- | --- | --- |
| CRuby | [Ruby installation](https://www.ruby-lang.org/en/documentation/installation/) | `ruby bin/runtime-check --expect ruby` |
| JRuby | [JRuby downloads and Java requirements](https://www.jruby.org/download) | `jruby bin/runtime-check --expect jruby` |
| TruffleRuby | [TruffleRuby installation](https://www.graalvm.org/ruby/) | `/path/to/truffleruby/bin/ruby bin/runtime-check --expect truffleruby` |

If you use a version manager, select the runtime there and run
`ruby bin/runtime-check`. Add `--expect ruby`, `--expect jruby`, or
`--expect truffleruby` to verify your selection.

```text
$ ruby bin/runtime-check --expect ruby
Engine: ruby
Ruby version: 3.4.9
Engine version: 3.4.9
Platform: x86_64-linux
```

The exit status is `0` on success, `1` when the engine differs from the expected
one, and `2` for invalid arguments. Use `--help` for the command syntax.

For scripts that need the runtime details, add `--json` before or after
`--expect`. A successful check writes one JSON object to stdout. On failure,
stdout stays empty and the error goes to stderr.

```text
$ ruby bin/runtime-check --expect ruby --json
{"engine":"ruby","ruby_version":"3.4.9","engine_version":"3.4.9","platform":"x86_64-linux"}
```

## Install from a local gem

Sign in to GitHub, open a successful workflow run, and download
`ruby-runtime-check-gem` under **Artifacts**. Extract `ruby-runtime-check.gem`
from the archive. [Workflow runs](https://github.com/frost9223/verbose-octo-winner/actions/workflows/runtime-check.yml)

To build the package in a checkout, run
`gem build ruby-runtime-check.gemspec --output ruby-runtime-check.gem`.

Install the file with the Ruby runtime you want the installed command to use.

```sh
gem install --local --user-install --no-document ruby-runtime-check.gem
export PATH="$(ruby -rrubygems -e 'puts Gem.bindir(Gem.user_dir)'):$PATH"
runtime-check --json
```

You can then run `runtime-check` from any directory. The same `.gem` file can
be copied to another machine and installed with `gem install --local` there.

## Test it

Run `ruby test/runtime_check_test.rb` with each installed Ruby. If you use the
`jruby` command or a full path to a particular `ruby`, use that same launcher in
the test command. The test runs the CLI as a subprocess of the selected runtime
and checks its text and JSON reports, mismatch behavior, and usage errors.

GitHub Actions runs the same checks on all three runtimes for pull requests and
pushes to `main`. Each job also builds the gem, installs it locally, and runs
the installed command from outside the checkout. The CRuby job uploads its gem
after the installed command passes.
