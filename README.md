<div align="center">
  <a href="https://callout.beyondthecloud.dev/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="./website/public/logo.png">
      <img alt="Callout Lib logo" src="./website/public/logo.png" height="98">
    </picture>
  </a>
  <h1><a href="https://callout.beyondthecloud.dev">Callout Lib</a></h1>

<a href="https://beyondthecloud.dev"><img alt="Beyond The Cloud logo" src="https://img.shields.io/badge/MADE_BY_BEYOND_THE_CLOUD-555?style=for-the-badge"></a>
<a><img alt="API version" src="https://img.shields.io/badge/api-v67.0-blue?style=for-the-badge"></a>
<a href="https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-mit-green?style=for-the-badge"></a>

[![CI](https://github.com/beyond-the-cloud-dev/callout-lib/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/beyond-the-cloud-dev/callout-lib/actions/workflows/ci.yml)

</div>

# Getting Started

Fluent API for HTTP callouts in Salesforce Apex.

> **Work in progress.** Callout Lib is under development and not ready for use. The API is not final.

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of production-ready Salesforce libraries by [Beyond the Cloud](https://beyondthecloud.dev).

## Quick Start

```bash
# Clone the repository
git clone https://github.com/beyond-the-cloud-dev/callout-lib.git
cd callout-lib

# Install dependencies
npm install

# Authenticate with Dev Hub
sf org login web -d -a DevHub

# Create scratch org
sf org create scratch -f config/project-scratch-def.json -a callout-lib-dev -d 30

# Deploy the library
sf project deploy start -o callout-lib-dev
```

## Available Scripts

```bash
npm test                    # Run LWC Jest tests
npm run lint                # Lint LWC and Aura components
npm run prettier            # Format all files
npm run prettier:verify     # Check formatting
npm run docs:dev            # Run documentation locally
npm run docs:build          # Build documentation
npm run docs:archive -- 1.0.0  # Archive the docs of a released version
```

## Documentation Versions

The root of the docs site documents `LATEST_VERSION` from `website/.vitepress/versions.mjs`. Older versions are frozen in `website/versions/<version>/` and served at `/<version>/`, with a version switcher in the top navigation. When a release starts documenting the next version:

1. Raise `LATEST_VERSION` to the next version.
2. Archive the previous one: `npm run docs:archive -- <previous version>` (reads the docs at tag `v<previous version>`; pass a git ref as the second argument to use another commit).
3. Add the release notes to `website/release.md`.

## CI/CD

`.github/workflows/ci.yml` runs on every push and pull request to `main`: scratch org creation, deployment, Apex tests and coverage upload. Required repository secrets: `SFDX_AUTH_URL_DEVHUB`, optional `CODECOV_TOKEN`.

## Documentation

Documentation will be published at [callout.beyondthecloud.dev](https://callout.beyondthecloud.dev/) once the library is ready.

## Contributors

<a href="https://github.com/beyond-the-cloud-dev/callout-lib/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=beyond-the-cloud-dev/callout-lib" />
</a>

## License

MIT License

Copyright © 2025 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)

See [LICENSE](LICENSE) file for details.

## About Beyond The Cloud

Callout Lib is maintained by [Beyond The Cloud](https://beyondthecloud.dev) - experts in Salesforce development and DevOps.

- Website: [beyondthecloud.dev](https://beyondthecloud.dev)
- LinkedIn: [Beyond The Cloud](https://www.linkedin.com/company/beyondtheclouddev)
- GitHub: [@beyond-the-cloud-dev](https://github.com/beyond-the-cloud-dev)
