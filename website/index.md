---
layout: home

hero:
  name: "Callout Lib"
  text: "Salesforce Apex HTTP Callouts"
  tagline: One facade per external system, one small class per endpoint. Work in progress.
  actions:
    - theme: brand
      text: Get Started
      link: /getting-started
    - theme: alt
      text: Introduction
      link: /introduction
    - theme: alt
      text: View on GitHub
      link: https://github.com/beyond-the-cloud-dev/callout-lib

features:
  - title: One Facade per System
    details: Every callout to an external system goes through its facade, such as SapCallout. A reader sees where callouts happen without opening the implementation.
  - title: One Class per Endpoint
    details: Each endpoint is a small class with its own method, path, headers, timeout, request and response types.
  - title: Path, Query and Body
    details: Map the caller's input to path placeholders, query parameters, headers and the request body in one method. Values are URL-encoded for you.
  - title: Typed Responses
    details: Success and error bodies are deserialized into the types the endpoint declares, so callers work with Apex classes, not maps.
  - title: Named Credentials
    details: The facade names the Named Credential once. Every endpoint of the system sends through it.
  - title: Org Mocks
    details: Scratch orgs rarely reach external systems. Declare org mocks next to the endpoint and the default one answers in scratch orgs.
---

## Status

Callout Lib is under development and not ready for production use. The API is not final. Watch the [GitHub repository](https://github.com/beyond-the-cloud-dev/callout-lib) for updates.

## At a Glance

```apex
// The facade: one per external system
public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public static FakeApiCallout call() {
        return new FakeApiCallout();
    }

    public void config(Callout.ApiConfig config) {
        config.namedCredential('FakeApi');
    }

    public FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) send(new FakeApiGetPost(), postId).body();
    }
}

// The caller
FakeApiGetPost.Response post = FakeApiCallout.call().getPost(1);
```

The endpoint itself lives in `FakeApiGetPost`. See [Getting Started](/getting-started) for the whole example.

## Beyond The Cloud

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of open-source Salesforce libraries maintained by [Beyond The Cloud](https://beyondthecloud.dev).

**License:** MIT
**Copyright:** © 2025 Beyond The Cloud Sp. z o.o.
