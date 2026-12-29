---
layout: home

hero:
  name: "Callout Lib"
  text: "Salesforce Apex HTTP Callouts"
  tagline: One facade per external system, one small class per endpoint.
  actions:
    - theme: brand
      text: Get Started
      link: /introduction
    - theme: alt
      text: Callouts
      link: /callout/api
    - theme: alt
      text: Mocking
      link: /mocking/unit-tests
    - theme: alt
      text: Configuration
      link: /configuration/named-credential

features:
  - title: One Facade per System
    details: Every callout to an external system goes through its facade, such as SapCallout.
  - title: One Class per Endpoint
    details: Each endpoint is a small class with its own method, path, headers, timeout, request and response types.
  - title: Path, Query and Body
    details: Map the caller's input to the path, query, headers and body in one method. Path and query values are URL-encoded.
  - title: Typed Responses
    details: Success and error bodies are deserialized into your Apex classes.
  - title: Named Credentials
    details: Set the Named Credential once per system, and every endpoint uses it.
  - title: Org Mocks
    details: Callouts get an answer in scratch orgs and sandboxes that cannot reach the external system.
---
