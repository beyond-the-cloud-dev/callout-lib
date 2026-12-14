<div align="center">
  <a href="https://callout.beyondthecloud.dev">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://callout.beyondthecloud.dev/logo.png">
      <img alt="Callout Lib logo" src="https://callout.beyondthecloud.dev/logo.png" height="98">
    </picture>
  </a>
  <h1><a href="https://callout.beyondthecloud.dev">Callout Lib</a></h1>

<a href="https://beyondthecloud.dev"><img alt="Beyond The Cloud logo" src="https://img.shields.io/badge/MADE_BY_BEYOND_THE_CLOUD-555?style=for-the-badge"></a>

<img alt="API version" src="https://img.shields.io/badge/api-v68.0-blue?style=for-the-badge">
<a href="https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-mit-green?style=for-the-badge"></a>
<img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/beyond-the-cloud-dev/callout-lib?style=for-the-badge&logo=github&color=blue">
<img alt="GitHub Release" src="https://img.shields.io/github/v/release/beyond-the-cloud-dev/callout-lib?display_name=tag&style=for-the-badge&color=blue">
<img alt="Codecov" src="https://img.shields.io/codecov/c/github/beyond-the-cloud-dev/callout-lib?style=for-the-badge">
</div>

# Getting Started

The Callout Lib provides a fluent API for HTTP callouts in Apex: one facade per external system, one small class per endpoint.

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of production-ready Salesforce libraries by [Beyond the Cloud](https://blog.beyondthecloud.dev/blog).

> **Work in progress.** Callout Lib is under development and not ready for production use. The API is not final.

**Callout**

```apex
// GET callout:FakeApi/posts/1
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

```apex
// POST callout:FakeApi/posts
FakeApiCreatePost.Request request = new FakeApiCreatePost.Request();
request.title = 'Callout Lib';

FakeApiCreatePost.Response response = FakeApiCallout.createPost(request);
```

## Facade

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Orchestrator {
    public Callout.ApiConfig config() {
        return Callout.namedCredential('FakeApi');
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId);
    }

    public static FakeApiCreatePost.Response createPost(FakeApiCreatePost.Request request) {
        return (FakeApiCreatePost.Response) Callout.send(new FakeApiCreatePost(), request);
    }
}
```

## Endpoint

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .getOn('/posts/{postId}')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .responseType(FakeApiGetPost.Response.class);
    }

    public Callout.Orchestrator partOfOrchestrator() {
        return new FakeApiCallout();
    }

    public Callout.Params adapt(Object postId) {
        return Callout.params().path('postId', postId);
    }

    public class Response {
        public Integer id;
        public String title;
        public String body;
        public String author;
    }
}
```

## Org Mocks

Scratch orgs are rarely connected to external systems. The org mock marked `asDefault()` answers there instead of the real system:

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    // config(), partOfOrchestrator() and adapt()

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}').asDefault(),
            Callout.orgMock('Not found').statusCodeNotFound().body('{"error":"Not Found"}')
        };
    }
}
```

## Deploy to Salesforce

<a href="https://githubsfdeploy.herokuapp.com?owner=beyond-the-cloud-dev&repo=callout-lib&ref=main">
  <img alt="Deploy to Salesforce"
       src="https://raw.githubusercontent.com/afawcett/githubsfdeploy/master/deploy.png">
</a>

## Documentation

Visit the [documentation](https://callout.beyondthecloud.dev) to view the full documentation.

## Features

Read about the building blocks in the [introduction](https://callout.beyondthecloud.dev/introduction).

## Contributors

<a href="https://github.com/beyond-the-cloud-dev/callout-lib/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=beyond-the-cloud-dev/callout-lib" />
</a>

## License notes

- For proper license management each repository should contain LICENSE file similar to this one.
- Each original class should contain copyright mark: Copyright (c) 2025 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
