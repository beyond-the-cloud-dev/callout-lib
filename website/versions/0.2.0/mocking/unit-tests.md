# Unit Tests

Mock an endpoint in Apex tests by its class. The mock answers the callout, and nothing is sent.

## How It Works

1. **Mock the endpoint** with `Callout.mock()`
2. **Execute the code** - the mock answers in place of the external system
3. **Verify** the result, or the request with `HttpMock.requestsTo()`

## Quick Example

**Class**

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

**Test**

```apex
@IsTest
private class FakeApiCalloutTest {
    @IsTest
    static void shouldReturnPost() {
        Callout.mock(FakeApiGetPost.class).body('{"title":"Callout Lib"}');

        Test.startTest();
        FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
        Test.stopTest();

        Assert.areEqual('Callout Lib', post.title, 'Post should be mocked.');
    }
}
```

## Callout.mock

**Signature**

```apex
static HttpMock.HttpStubbing mock(System.Type endpointType);
```

It returns the builder of [HTTP Mock Lib](https://httpmock.beyondthecloud.dev), so every method of that builder can follow. With nothing chained, the mock answers `200` with `{}`.

### Error Response

```apex
Callout.mock(FakeApiGetPost.class)
    .statusCodeNotFound()
    .body('{"error":"Not Found"}');
```

### No Response

Fail without a response, as with a read timeout:

```apex
Callout.mock(FakeApiGetPost.class).throwsException();
```

### Several Responses

Mock the endpoint once per response. Each callout gets the next one, and the last one repeats:

```apex
Callout.mock(FakeApiGetPost.class).statusCodeServiceUnavailable();
Callout.mock(FakeApiGetPost.class).body('{"title":"Callout Lib"}');
```

::: warning Endpoints that share responses
A mock is registered for the HTTP method and the path up to its first placeholder. Endpoints with the same method and start of the path share one list of responses, such as `GET /posts/{postId}` and `GET /posts/{postId}/comments`.
:::

## HttpMock.requestsTo

Check what was sent. It takes the endpoint of the request, with its query string.

**Signature**

```apex
static HttpMock.Requests requestsTo(String endpoint);
```

**Example**

```apex
HttpMock.Requests requests = HttpMock.requestsTo('callout:FakeApi/posts/1');
Assert.areEqual(1, requests.get(), 'One GET request should be sent.');

HttpRequest request = requests.lastGet();
Assert.areEqual('GET', request.getMethod(), 'Post should be read.');
```
