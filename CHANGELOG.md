# Changelog

All notable changes to avocado-ext-grow-var are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0]

### Added
- Initial release. `avocado-grow-var` and `avocado-grow-var.service` move here from
  `avocado-ext-dev` 0.2.0 unchanged, so a runtime can grow `/var` on first boot
  without the development tools that `avocado-ext-dev` also carries.
- CI via the shared `avocado-linux/actions` reusable workflows: PR build check
  (`test.yml`) and tag-driven package + publish to the Avocado feed (`release.yml`).
