# Unit Tests

`Callout.mock()` mocks an endpoint in Apex tests, by its class:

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

It returns the builder of [HTTP Mock Lib](https://httpmock.beyondthecloud.dev), so every option of that library can follow. With nothing chained, the mock answers `200` with `{}`.

## Errors

An error response:

```apex
Callout.mock(FakeApiGetPost.class).statusCodeNotFound().body('{"error":"Not Found"}');
```

A callout that fails without a response, as with a read timeout:

```apex
Callout.mock(FakeApiGetPost.class).throwsException();
```

## Several Responses

Mock the endpoint once per response. Each callout gets the next one, and the last one repeats:

```apex
Callout.mock(FakeApiGetPost.class).statusCodeServiceUnavailable();
Callout.mock(FakeApiGetPost.class).body('{"id":1,"title":"Callout Lib"}');
```

::: warning Endpoints that share responses
A mock is registered for the HTTP method and the path up to its first placeholder. Endpoints with the same method and start of the path share one list of responses, such as `GET /posts/{postId}` and `GET /posts/{postId}/comments`.
:::

## Check the Request

`HttpMock.requestsTo()` takes the endpoint of the request, with its query string, and returns what was sent:

```apex
Assert.areEqual(1, HttpMock.requestsTo('callout:FakeApi/posts/1').get(), 'One GET request should be sent.');

HttpRequest request = HttpMock.requestsTo('callout:FakeApi/posts/1').lastGet();
Assert.areEqual('application/json', request.getHeader('Accept'), 'The header should be set.');
```
