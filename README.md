<div align="center">
  <a href="https://callout.beyondthecloud.dev">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://callout.beyondthecloud.dev/logo.png">
      <img alt="Callout Lib logo" src="https://callout.beyondthecloud.dev/logo.png" height="98">
    </picture>
  </a>
  <h1><a href="https://callout.beyondthecloud.dev">Callout Lib (Beta)</a></h1>

<a href="https://beyondthecloud.dev"><img alt="Beyond The Cloud logo" src="https://img.shields.io/badge/MADE_BY_BEYOND_THE_CLOUD-555?style=for-the-badge"></a>

<img alt="API version" src="https://img.shields.io/badge/api-v68.0-blue?style=for-the-badge">
<a href="https://github.com/beyond-the-cloud-dev/callout-lib/blob/main/LICENSE"><img alt="License" src="https://img.shields.io/badge/license-mit-green?style=for-the-badge"></a>
<img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/beyond-the-cloud-dev/callout-lib?style=for-the-badge&logo=github&color=blue">
<img alt="GitHub Release" src="https://img.shields.io/github/v/release/beyond-the-cloud-dev/callout-lib?display_name=tag&style=for-the-badge&color=blue">
<img alt="Codecov" src="https://img.shields.io/codecov/c/github/beyond-the-cloud-dev/callout-lib?style=for-the-badge">
</div>

# Getting Started

The Callout Lib provides a fluent API for HTTP callouts in Apex.

Callout Lib is part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of production-ready Salesforce libraries by [Beyond the Cloud](https://blog.beyondthecloud.dev/blog).

```apex
// GET callout:FakeApi/posts/1
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
```

## Api

One class per external system.

```apex
public with sharing class FakeApiCallout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.NamedCredential('FakeApi');
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
    }
}
```

## Endpoint

One class per endpoint.

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts/{postId}')
            .timeout(20000)
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Endpoint.Params params(Object postId) {
        return Endpoint.Params().path('postId', postId);
    }

    public class Response {
        public Integer id;
        public String title;
    }
}
```

## Unit Tests

```apex
@IsTest
private class FakeApiCalloutTest {
    @IsTest
    static void getPost() {
        Callout.mock(FakeApiGetPost.class).body('{ "id": 1, "title": "Callout Lib" }').statusCodeOk();

        Test.startTest();
        FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
        Test.stopTest();

        Assert.areEqual('Callout Lib', post.title, 'The mocked post should be returned.');
    }
}
```

## Deploy to Salesforce

<a href="https://githubsfdeploy.herokuapp.com?owner=beyond-the-cloud-dev&repo=callout-lib&ref=main">
  <img alt="Deploy to Salesforce"
       src="https://raw.githubusercontent.com/afawcett/githubsfdeploy/master/deploy.png">
</a>

## AI Skills

A skill that teaches AI coding agents (Claude Code, Cursor, Codex, GitHub Copilot) how to call external systems, handle failures and test callouts:

```bash
npx skills add beyond-the-cloud-dev/callout-lib
```

The files are in [`skills/callout-lib`](./skills/callout-lib). Read more in the [documentation](https://callout.beyondthecloud.dev/ai-skills).

## Documentation

Visit the [documentation](https://callout.beyondthecloud.dev) to view the full documentation.

## Features

Read about the features in the [introduction](https://callout.beyondthecloud.dev/introduction).

## Contributors

<a href="https://github.com/beyond-the-cloud-dev/callout-lib/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=beyond-the-cloud-dev/callout-lib&max=100" />
</a>

## License notes

- For proper license management each repository should contain LICENSE file similar to this one.
- Each original class should contain copyright mark: Copyright (c) 2027 Beyond The Cloud Sp. z o.o. (BeyondTheCloud.Dev)
