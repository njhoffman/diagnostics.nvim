# Changelog

All notable changes to diagnostics.nvim are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.1] - 2026-12-29

### Changed

- `make lint` prints its commands (luacheck, stylua; `.SILENT` now covers only `test` and `format`), and
  stylua's check says so when every file is formatted, so a clean lint is never silent.

## [0.1.0] - 2026-03-29

### Added

- First release: the diagnostics commands, configuration and plenary tests.
