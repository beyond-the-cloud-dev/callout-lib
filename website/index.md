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
    details: Every callout to an external system goes through its facade, such as SapCallout. A reader sees where callouts happen without opening the implementation.
  - title: One Class per Endpoint
    details: Each endpoint is a small class with its own method, path, headers, timeout, request and response types.
  - title: Path, Query and Body
    details: Map the caller's input to path placeholders, query parameters, headers and the request body in one method. Path and query values are URL-encoded for you.
  - title: Typed Responses
    details: Success and error bodies are deserialized into the types the endpoint declares, so callers work with Apex classes, not maps.
  - title: Named Credentials
    details: The facade names the Named Credential once. Every endpoint of the system sends through it.
  - title: Org Mocks
    details: Scratch orgs rarely reach external systems. Declare org mocks next to the endpoint and the default one answers in scratch orgs, and in sandboxes if you turn it on.
---
