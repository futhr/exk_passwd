# Contributing to ExkPasswd

## Development Setup

Use the versions in [`.tool-versions`](https://github.com/futhr/exk_passwd/blob/main/.tool-versions)
for the full development toolchain. The library supports Elixir 1.16 and
later. Compatibility jobs set `MIX_ENV=test` to omit development tools.

```bash
git clone https://github.com/futhr/exk_passwd.git
cd exk_passwd
mix setup
mix test
```

Open the [contributor notebook](notebooks/contributing.livemd) from your
checkout in Livebook to explore the local code and add a custom transform.

## Issues and pull requests

For a bug report, include the Elixir and OTP versions, a minimal configuration
and the expected and observed behavior. Use synthetic data. Leave generated
passwords, selected words and random buffers out of reports.

For a feature request, describe the use case and show how the proposed API
would handle it. Branch from `main`, include a regression test with each fix
and run `mix check --no-retry` before opening a pull request.

## Development Workflow

### Running Tests

```bash
# Run all tests
mix test

# Run tests with coverage
mix coveralls.html

# Run tests in watch mode
mix test.watch

# Run specific test file
mix test test/exk_passwd/password_test.exs
```

### Code Quality

```bash
# Format code
mix format

# Run Credo for style consistency
mix credo --strict

# Run Dialyzer for type checking
mix dialyzer

# Run the complete required gate, including coverage and documentation warnings
mix check
```

### Minimum padding

The [padding laws](verification/README.md) check the arithmetic used by
both generation paths. Run them after changing the copy limit or stop
condition. Run the native tests as well. They cover grapheme boundaries
and check that the renderer measures the actual output.

### Building Documentation

```bash
# Generate docs
mix docs

# View docs
open doc/index.html
```

## Project Structure

| Area | Modules under `ExkPasswd` |
| --- | --- |
| Configuration and presets | `Config`, `Config.Schema`, `Config.Presets`, `Validator` |
| Word lookup and transformations | `Dictionary`, `Transform` and the implementations in `transform/` |
| Composition | `Password`, `Batch`, `Token` |
| Random choices | `Random`, `Random.Source`, `Random.CryptoSource`, `Buffer` |
| Analysis | `Entropy`, `Strength` |

## Testing Guidelines

Exercise the public call with a valid input and a nearby failure. For example,
registering a new name alone cannot reveal duplicate names in `Presets.list/0`.
Use a name shared by the registry and a built-in preset.

```elixir
test "overlapping names appear once" do
  start_supervised!(ExkPasswd.Config.Presets)
  :ok = ExkPasswd.Config.Presets.register(:default, ExkPasswd.Config.new!(num_words: 10))

  assert Enum.count(ExkPasswd.Config.Presets.list(), &(&1 == :default)) == 1
end
```

Run registry tests synchronously because the Agent has a global name. For
repeatable generation tests, use the existing test-only source fixture.
A sample of distinct outputs cannot establish that every call is unique.

## Coding Style

### Elixir Style Guide

* Use pattern matching over conditionals when possible
* Keep functions focused on one responsibility
* Use descriptive variable and function names
* Write `@moduledoc` and `@doc` documentation for every public module and function
* Include doctests in documentation
* Prefer pipelines over nested calls

### Commit Messages

We follow conventional commits:

* `feat:` New feature
* `fix:` Bug fix
* `docs:` Documentation changes
* `style:` Formatting, missing semicolons, etc.
* `refactor:` Code restructuring
* `test:` Adding tests
* `chore:` Maintenance tasks

Examples:
```
feat: add passphrase generation
fix: handle edge case in strength checker
docs: update README with examples
test: add integration tests for validator
```

## Project Principles

ExkPasswd follows these core principles:

### 1. Security First
- **Always use cryptographically secure randomness** (`:crypto.strong_rand_bytes/1`)
- **Never use** `Enum.random/1` or `:rand` module for password generation
- Test randomness and uniqueness thoroughly

### 2. Zero Runtime Dependencies
- Only use Elixir stdlib and `:crypto`
- Dev/test dependencies are acceptable
- No external dependencies for core functionality

### 3. Well-Tested
- Maintain 95%+ overall test coverage
- 100% coverage for security-critical code
- All public API functions must be tested

### 4. Performance Matters
- Common EFF ranges use precomputed tuples. Measure custom ranges separately.
- Batch generation uses buffered random bytes
- Run benchmarks to verify performance

## Documentation

* All public modules must have `@moduledoc`
* All public functions must have `@doc` with examples
* Include doctests where appropriate
* Update README.md for user-facing changes
* Update CHANGELOG.md following Keep a Changelog format

## Release Process

Releases are managed by maintainers using git_ops:

1. Ensure the complete quality gate passes: `mix check`
2. Run `mix release` (alias for `mix git_ops.release`) — updates changelog, bumps version, commits, and tags
3. Push with tags: `git push --follow-tags`
4. CI verifies the exact version tag and tagged commit, reruns `mix check`, and
   exposes the Hex API key only to the publish step

## Resources

### Documentation
- [README](README.md) - Project overview
- [AGENTS.md](https://github.com/futhr/exk_passwd/blob/main/AGENTS.md) - Canonical repository contract for coding agents
- [Hex Docs](https://hexdocs.pm/exk_passwd) - Published documentation

### Interactive Notebooks
- [Quick Start](notebooks/quickstart.livemd) - Basic usage
- [Advanced Usage](notebooks/advanced.livemd) - Custom configurations
- [Security Analysis](notebooks/security.livemd) - Entropy and strength
- [Benchmarks](notebooks/benchmarks.livemd) - Performance testing
- [Contributing](notebooks/contributing.livemd) - **Interactive developer guide**

### References
- [EFF Large Wordlist](https://www.eff.org/deeplinks/2016/07/new-wordlists-random-passphrases)
- [Original Perl Implementation](https://github.com/bbusschots/hsxkpasswd)
- [XKCD Comic #936](https://xkcd.com/936/)
