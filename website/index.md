---
layout: home

hero:
  name: "Callout Lib"
  text: "Salesforce Apex HTTP Callouts"
  tagline: Fluent API for HTTP callouts in Salesforce Apex. Work in progress.
  actions:
    - theme: brand
      text: Get Started
      link: /introduction
    - theme: alt
      text: View on GitHub
      link: https://github.com/beyond-the-cloud-dev/callout-lib
---

## Status

Callout Lib is under development and not ready for use. The API is not final. Watch the [GitHub repository](https://github.com/beyond-the-cloud-dev/callout-lib) for updates.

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
sf org create scratch -f config/project-scratch-def.json -a callout-lib-dev

# Deploy source
sf project deploy start -o callout-lib-dev
```

## Beyond The Cloud

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of open-source Salesforce libraries maintained by [Beyond The Cloud](https://beyondthecloud.dev).

**License:** MIT
**Copyright:** © 2025 Beyond The Cloud Sp. z o.o.
