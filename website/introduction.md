# Introduction

Callout Lib is an Apex library for HTTP callouts with a fluent API. Each external system gets one facade class, and each endpoint of that system gets one small class.

It is open source under the MIT License and part of [Apex Fluently](https://apexfluently.beyondthecloud.dev/), a suite of production-ready Salesforce libraries by [Beyond the Cloud](https://beyondthecloud.dev).

## Why Callout Lib?

- **One Facade per System** - `SapCallout.createUser(request)` tells a reader that the line calls SAP
- **One Class per Endpoint** - Path, headers, timeout and types of an endpoint live in one small class
- **Shared Configuration** - Named Credential, headers and timeout are set once for the whole system
- **Typed Responses** - Success and error bodies are deserialized into your Apex classes
- **Testability** - Mock an endpoint by its class in unit tests
- **Org Mocks** - Callouts get an answer in scratch orgs and sandboxes that cannot reach the external system

## Quick Example

**API**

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

**Endpoint**

```apex
public with sharing class FakeApiGetPost implements Endpoint.Definition, Endpoint.Parameterized {
    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Endpoint.Config config() {
        return Endpoint.GetOn('/posts/{postId}')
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

**Callout**

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);

// GET callout:FakeApi/posts/1
```
