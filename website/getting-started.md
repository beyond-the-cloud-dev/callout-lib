# Getting Started

This guide builds one endpoint end to end: `GET /posts/{postId}` of a public test API, called through a facade. It assumes the `Callout` class is deployed and a Named Credential named `FakeApi` exists. See [Installation](/installation).

## 1. Create the Facade

The facade is the single entry point to the external system. It implements `Callout.Api` and names the Named Credential:

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.ApiConfig.namedCredential('FakeApi');
    }
}
```

See [API](/guide/api).

## 2. Create the Endpoint

The endpoint is a small class that implements `Callout.Endpoint`. It describes the request in `config()` and names its facade in `api()`. The response type is an inner class:

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.EndpointConfig
            .getOn('/posts/{postId}')
            .description('Returns one post.')
            .timeout(20000)
            .header('Content-Type', 'application/json')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object postId) {
        return Callout.Params.path('postId', postId);
    }

    public class Response {
        public Integer id;
        public String title;
        public String body;
        public String author;
    }
}
```

`params()` comes from `Callout.Parameterized`. It puts the caller's input, the post Id, into the `{postId}` placeholder. See [Endpoint](/guide/endpoint), [Endpoint Config](/guide/endpoint-config) and [Request Params](/guide/params).

## 3. Add a Facade Method

`Callout.send()` returns a `Callout.Response`. A static method on the facade reads the body with `body()` and casts it once, so callers get a typed response:

```apex
public with sharing class FakeApiCallout extends Callout implements Callout.Api {
    public Callout.ApiConfig config() {
        return Callout.ApiConfig.namedCredential('FakeApi');
    }

    public static FakeApiGetPost.Response getPost(Integer postId) {
        return (FakeApiGetPost.Response) Callout.send(new FakeApiGetPost(), postId).body();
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

with a 20-second timeout. `body()` in the facade method deserializes the response body into `FakeApiGetPost.Response`. See [Send & Response](/guide/send).

## 5. Add Org Mocks for Scratch Orgs (Optional)

When the scratch org cannot reach the API, implement `Callout.OrgMockable` and mark one org mock as the default:

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    // config(), api() and params() as above

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock.name('Found')
                .statusCodeOk()
                .body('{"id":1,"title":"Mocked post","author":"Callout Lib"}')
                .asDefault(),
            Callout.OrgMock.name('Not found')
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
