# Mocking

Scratch orgs are usually not connected to external systems. An endpoint can declare mock responses, and the one marked as default answers in scratch orgs instead of the real system. Apex tests mock callouts the usual way, see [Unit Tests](#unit-tests).

## Declare Mocks

Implement `Callout.Mockable` on the [callout item](/guide/item) and return the mock responses from `mocks()`:

```apex
public interface Mockable {
    List<Mock> mocks();
}
```

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.Mockable {
    // config(), partOfOrchestrator() and adapt()

    public List<Callout.Mock> mocks() {
        return new List<Callout.Mock>{
            Callout.mock('Found')
                .statusCodeOk()
                .body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}')
                .asDefault(),
            Callout.mock('Not found')
                .statusCodeNotFound()
                .body('{"error":"Not Found","message":"Post not found."}'),
            Callout.mock('Server error')
                .statusCodeInternalServerError()
                .body('{"error":"Server Error"}'),
            Callout.mock('Timeout')
                .throwsException(new CalloutException('Read timed out'))
        };
    }
}
```

Each mock is one scenario of the endpoint. `Callout.mock(String name)` creates it; the name says what the scenario is.

## When a Mock Answers

The default mock answers instead of the real callout when all of these are true:

1. The org is a scratch org: `Organization.IsSandbox` is `true` and `Organization.TrialExpirationDate` is set.
2. The code does not run in an Apex test.
3. The item implements `Callout.Mockable`, and one of its mocks is marked with `asDefault()`.

Otherwise the real callout is made. When several mocks are marked as default, the first one in the list answers.

The request is built as usual, but not sent. The mock's body then goes through the same [response handling](/guide/send#the-response) as a real body, so it must be JSON that fits the response type.

## Switch Scenarios

Move `asDefault()` to another mock and deploy:

```apex
Callout.mock('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}'),
Callout.mock('Not found').statusCodeNotFound().body('{"error":"Not Found"}').asDefault(),
```

To call the real system from a scratch org, remove `asDefault()` from every mock of the endpoint.

## Body

`body(Object body)` takes a `String`, sent as it is, or any other value, serialized with `JSON.serialize()`:

```apex
Callout.mock('Created')
    .statusCodeCreated()
    .body(new Map<String, Object>{
        'success' => true,
        'message' => 'Mocked post created',
        'data' => new Map<String, Object>{ 'id' => 1001, 'title' => 'Mocked post' }
    })
    .asDefault();
```

## Exceptions

`throwsException(Exception error)` makes the mock throw instead of answering, the way a real callout fails when the connection drops or the read times out:

```apex
Callout.mock('Timeout').throwsException(new CalloutException('Read timed out')).asDefault();
```

`Callout.send()` throws the exception to the caller.

## Methods

| Method                              | What it does                                               |
| ----------------------------------- | ---------------------------------------------------------- |
| `Callout.mock(String name)`         | Creates a mock with status `200` and no body.              |
| `statusCode(Integer statusCode)`    | Sets the status code.                                      |
| `statusCodeOk()`                    | Status `200`.                                              |
| `statusCodeCreated()`               | Status `201`.                                              |
| `statusCodeNotFound()`              | Status `404`.                                              |
| `statusCodeInternalServerError()`   | Status `500`.                                              |
| `body(Object body)`                 | Sets the body: a `String` as it is, anything else as JSON. |
| `header(String name, String value)` | Sets a header on the mocked response.                      |
| `throwsException(Exception error)`  | Throws the exception instead of answering.                 |
| `asDefault()`                       | Makes this mock answer in scratch orgs.                    |

::: info
`Callout.send()` returns only the response body, so the status code and headers of a mock are not visible to the caller yet. See [Send & Response](/guide/send#the-response).
:::

## Unit Tests

Mocks never answer in Apex tests, in any org. Tests mock the HTTP callout itself, with `Test.setMock()` and an `HttpCalloutMock`, or with [HTTP Mock Lib](https://httpmock.beyondthecloud.dev):

```apex
@IsTest
private class FakeApiCalloutTest {
    @IsTest
    static void getPostReturnsThePost() {
        new HttpMock()
            .whenGetOn('/posts/1')
            .body('{"id":1,"title":"Hello"}')
            .statusCodeOk()
            .mock();

        Test.startTest();
        FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
        Test.stopTest();

        Assert.areEqual('Hello', post.title, 'Title should come from the response body');
    }
}
```

HTTP Mock Lib matches a request whose endpoint contains the mocked path, so `/posts/1` matches `callout:FakeApi/posts/1`.
