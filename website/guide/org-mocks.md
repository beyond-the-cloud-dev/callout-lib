# Org Mocks

Scratch orgs are usually not connected to external systems. An endpoint can declare org mocks, responses that stand in for the external system, and the one marked as default answers in scratch orgs instead of the real system.

::: tip Org mocks are not test mocks
Org mocks answer in scratch orgs, for people clicking through the app. They never answer in Apex tests. Tests mock callouts the usual way, see [Unit Tests](#unit-tests).
:::

## Declare Org Mocks

Implement `Callout.OrgMockable` on the [callout item](/guide/item) and return the org mocks from `orgMocks()`:

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

```apex
public with sharing class FakeApiGetPost implements Callout.Item, Callout.RequestAdapter, Callout.OrgMockable {
    // config(), partOfOrchestrator() and adapt()

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.orgMock('Found')
                .statusCodeOk()
                .body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}')
                .asDefault(),
            Callout.orgMock('Not found')
                .statusCodeNotFound()
                .body('{"error":"Not Found","message":"Post not found."}'),
            Callout.orgMock('Server error')
                .statusCodeInternalServerError()
                .body('{"error":"Server Error"}'),
            Callout.orgMock('Timeout')
                .throwsException(new CalloutException('Read timed out'))
        };
    }
}
```

Each org mock is one scenario of the endpoint. `Callout.orgMock(String name)` creates it; the name says what the scenario is.

## When an Org Mock Answers

The default org mock answers instead of the real callout when all of these are true:

1. The org is a scratch org: `Organization.IsSandbox` is `true` and `Organization.TrialExpirationDate` is set.
2. The code does not run in an Apex test.
3. The item implements `Callout.OrgMockable`, and one of its org mocks is marked with `asDefault()`.

Otherwise the real callout is made. When several org mocks are marked as default, the first one in the list answers.

The request is built as usual, but not sent. The org mock's body then goes through the same [response handling](/guide/send#the-response) as a real body, so it must be JSON that fits the response type.

## Switch Scenarios

Move `asDefault()` to another org mock and deploy:

```apex
Callout.orgMock('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}'),
Callout.orgMock('Not found').statusCodeNotFound().body('{"error":"Not Found"}').asDefault(),
```

To call the real system from a scratch org, remove `asDefault()` from every org mock of the endpoint.

## Body

`body(Object body)` takes a `String`, sent as it is, or any other value, serialized with `JSON.serialize()`:

```apex
Callout.orgMock('Created')
    .statusCodeCreated()
    .body(new Map<String, Object>{
        'success' => true,
        'message' => 'Mocked post created',
        'data' => new Map<String, Object>{ 'id' => 1001, 'title' => 'Mocked post' }
    })
    .asDefault();
```

## Exceptions

`throwsException(Exception error)` makes the org mock throw instead of answering, the way a real callout fails when the connection drops or the read times out:

```apex
Callout.orgMock('Timeout').throwsException(new CalloutException('Read timed out')).asDefault();
```

`Callout.send()` throws the exception to the caller.

## Methods

| Method                              | What it does                                               |
| ----------------------------------- | ---------------------------------------------------------- |
| `Callout.orgMock(String name)`      | Creates an org mock with status `200` and no body.         |
| `statusCode(Integer statusCode)`    | Sets the status code.                                      |
| `statusCodeOk()`                    | Status `200`.                                              |
| `statusCodeCreated()`               | Status `201`.                                              |
| `statusCodeNotFound()`              | Status `404`.                                              |
| `statusCodeInternalServerError()`   | Status `500`.                                              |
| `body(Object body)`                 | Sets the body: a `String` as it is, anything else as JSON. |
| `header(String name, String value)` | Sets a header on the mocked response.                      |
| `throwsException(Exception error)`  | Throws the exception instead of answering.                 |
| `asDefault()`                       | Makes this org mock answer in scratch orgs.                |

::: info
`Callout.send()` returns only the response body, so the status code and headers of an org mock are not visible to the caller yet. See [Send & Response](/guide/send#the-response).
:::

## Unit Tests

Org mocks never answer in Apex tests, in any org. Tests mock the HTTP callout itself, with `Test.setMock()` and an `HttpCalloutMock`, or with [HTTP Mock Lib](https://httpmock.beyondthecloud.dev):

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
