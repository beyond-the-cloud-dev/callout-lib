# Getting Started

This guide builds one endpoint end to end: `GET /posts/{postId}` of a public test API, called through a facade. It assumes the `Callout` class is deployed and a Named Credential named `FakeApi` exists. See [Installation](/installation).

## 1. Create the Facade

The facade is the single entry point to the external system. It implements `Callout.Orchestrator` and names the Named Credential:

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Orchestrator {
    public Callout.ApiConfig config() {
        return Callout.namedCredential('FakeApi');
    }
}
```

See [Orchestrator](/guide/orchestrator).

## 2. Create the Endpoint

The endpoint is a small class that implements `Callout.Item`. It describes the request in `config()` and names its facade in `partOfOrchestrator()`. The response type is an inner class:

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .getOn('/posts/{postId}')
            .description('Returns one post.')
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

`adapt()` comes from `Callout.RequestAdapter`. It puts the caller's input, the post Id, into the `{postId}` placeholder. See [Callout Item](/guide/item), [Endpoint Config](/guide/endpoint-config) and [Request Params](/guide/params).

## 3. Add a Facade Method

`Callout.send()` returns `Object`. A static method on the facade does the cast once, so callers get a typed response:

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Orchestrator {
    public Callout.ApiConfig config() {
        return Callout.namedCredential('FakeApi');
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId);
    }
}
```

## 4. Make the Callout

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
System.debug(post.title);
```

Callout Lib sends:

```http
GET callout:FakeApi/posts/1
Content-Type: application/json
```

with a 20-second timeout, and deserializes the response body into `FakeApiGetPost.Response`. See [Send & Response](/guide/send).

## 5. Add Org Mocks for Scratch Orgs (Optional)

When the scratch org cannot reach the API, implement `Callout.OrgMockable` and mark one org mock as the default:

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    // config(), partOfOrchestrator() and adapt() as above

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Found')
                .statusCodeOk()
                .body('{"id":1,"title":"Mocked post","author":"Callout Lib"}')
                .asDefault(),
            Callout.orgMock('Not found')
                .statusCodeNotFound()
                .body('{"error":"Not Found"}')
        };
    }
}
```

In a scratch org, `FakeApiCallout.getPost(1)` now returns the `Found` org mock. In sandboxes, production and Apex tests the real callout is made. See [Org Mocks](/guide/org-mocks).

## Next Steps

- [Examples](/examples): query parameters, request bodies, PUT and DELETE.
- [API Reference](/api/reference): every interface and method.
