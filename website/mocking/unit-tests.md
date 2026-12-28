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
static Callout.Mock mock(System.Type endpointType);
```

The endpoint class gives the HTTP method, the Named Credential and the path, and the mock works at once, so you only describe the response. With nothing chained, the mock answers `200` with `{}`.

**Available Methods**

```apex
// Body
Mock body(Object body);
Mock body(String body);
Mock body(Blob body);
Mock staticResource(String staticResourceName);

// Content Type
Mock contentTypePlainText();
Mock contentTypeHtml();
Mock contentTypeCsv();
Mock contentTypeJson();
Mock contentTypeXml();
Mock contentTypePdf();
Mock contentTypeFormUrlencoded();
Mock contentType(String contentType);

// Status Code
Mock statusCodeOk();
Mock statusCodeCreated();
Mock statusCodeAccepted();
Mock statusCodeNoContent();
Mock statusCodeBadRequest();
Mock statusCodeUnauthorized();
Mock statusCodeForbidden();
Mock statusCodeNotFound();
Mock statusCodeMethodNotAllowed();
Mock statusCodeInternalServerError();
Mock statusCodeNotImplemented();
Mock statusCodeBadGateway();
Mock statusCodeServiceUnavailable();
Mock statusCodeGatewayTimeout();
Mock statusCode(Integer statusCode);
Mock status(String status);

// Header
Mock header(String name, String value);

// Exception
Mock throwsException();
Mock throwsException(Exception error);
```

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
A mock is registered for the HTTP method, the Named Credential and the path up to its first placeholder. Endpoints of one system with the same method and start of the path share one list of responses, such as `GET /posts/{postId}` and `GET /posts/{postId}/comments`.
:::

## HttpMock.requestsTo

Check what was sent, with [HTTP Mock Lib](https://httpmock.beyondthecloud.dev). It takes the endpoint of the request, with its query string.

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
