# Getting Started

This guide builds one endpoint end to end: `GET /posts/{postId}` of a public test API. It assumes that Callout Lib is [installed](/installation) and that a Named Credential named `FakeApi` [exists](/installation#named-credentials).

::: info
The code uses the source version. With the unlocked package, see [Use the Package](/installation#use-the-package).
:::

## 1. Create the Facade

The facade is the single entry point to the external system. It names the Named Credential and has one static method per endpoint:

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

`Callout.send()` sends the endpoint, and `body()` returns the response body. The method casts it once, so callers get a typed response. See [API](/guide/api).

## 2. Create the Endpoint

The endpoint describes the request in `config()` and names its facade in `api()`. The response type is an inner class:

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized {
    public Callout.EndpointConfig config() {
        return Callout.GetOn('/posts/{postId}')
            .timeout(20000)
            .header('Accept', 'application/json')
            .successResponseType(FakeApiGetPost.Response.class);
    }

    public Callout.Api api() {
        return new FakeApiCallout();
    }

    public Callout.Params params(Object postId) {
        return Callout.Params().path('postId', postId);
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

The two classes name each other, so deploy them together.

## 3. Make the Callout

```apex
FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
System.debug(post.title);
```

Callout Lib sends:

```http
GET callout:FakeApi/posts/1
Accept: application/json
```

A status code of `400` or above throws `Callout.ErrorResponseException`. See [Send & Response](/guide/send).

## 4. Test It

```apex
@IsTest
private class FakeApiCalloutTest {
    @IsTest
    static void getPost() {
        Callout.mock(FakeApiGetPost.class).body('{"id":1,"title":"Callout Lib"}');

        Test.startTest();
        FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
        Test.stopTest();

        Assert.areEqual('Callout Lib', post.title, 'The mocked post should be returned.');
    }
}
```

See [Unit Tests](/guide/unit-tests).

## 5. Mock It in Scratch Orgs (Optional)

When a scratch org cannot reach the API, implement `Callout.OrgMockable` and mark one org mock as the default:

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    // config(), api(), params() and Response as above

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock().name('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}').asDefault(),
            Callout.OrgMock().name('Not found').statusCodeNotFound().body('{"error":"Not Found"}')
        };
    }
}
```

In a scratch org, `FakeApiCallout.getPost(1)` now returns the `Found` org mock. Sandboxes and production still make the real callout. See [Org Mocks](/guide/org-mocks).

## Next Steps

- [Examples](/examples): query parameters, request bodies, PUT and DELETE.
- [API Reference](/api/reference): every interface and method.
