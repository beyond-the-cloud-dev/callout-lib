# Org Mocks

Scratch orgs are usually not connected to external systems. An endpoint can declare org mocks, responses that stand in for the external system, and the one marked as default answers in scratch orgs instead of the real system.

::: tip Org mocks are not test mocks
Org mocks answer in scratch orgs, for people clicking through the app. They never answer in Apex tests. Tests mock endpoints with `Callout.mock()`, see [Unit Tests](#unit-tests).
:::

## Declare Org Mocks

Implement `Callout.OrgMockable` on the [endpoint](/guide/endpoint) and return the org mocks from `orgMocks()`:

```apex
public interface OrgMockable {
    List<OrgMock> orgMocks();
}
```

```apex
public with sharing class FakeApiGetPost implements Callout.Endpoint, Callout.Parameterized, Callout.OrgMockable {
    // config(), api() and params()

    public List<Callout.OrgMock> orgMocks() {
        return new List<Callout.OrgMock>{
            Callout.OrgMock().name('Found')
                .statusCodeOk()
                .body('{"id":1,"title":"Mocked post","author":"Callout Lib","created_at":"2026-12-13T10:00:00Z"}')
                .asDefault(),
            Callout.OrgMock().name('Not found')
                .statusCodeNotFound()
                .body('{"error":"Not Found","message":"Post not found."}'),
            Callout.OrgMock().name('Server error')
                .statusCodeInternalServerError()
                .body('{"error":"Server Error"}'),
            Callout.OrgMock().name('Timeout')
                .throwsException(new CalloutException('Read timed out'))
        };
    }
}
```

Each org mock is one scenario of the endpoint. `Callout.OrgMock()` creates a new one, and `name()` says what the scenario is.

## When an Org Mock Answers

The default org mock answers instead of the real callout when all of these are true:

1. The org is a scratch org: `Organization.IsSandbox` is `true` and `Organization.TrialExpirationDate` is set.
2. The code does not run in an Apex test.
3. The endpoint implements `Callout.OrgMockable`, and one of its org mocks is marked with `asDefault()`.

Otherwise the real callout is made, also when `orgMocks()` returns `null`. When several org mocks are marked as default, the first one in the list answers; a `null` in the list is skipped.

The request is built as usual, but not sent, and not [logged](/guide/logging). The org mock's body then goes through the same [response handling](/guide/send#the-response) as a real body, so it must be JSON that fits the response type of its status code. An org mock with a status code of `400` or above throws `Callout.ErrorResponseException`, like a real error response.

::: warning DML before the callout
Salesforce allows no callout after uncommitted DML in the same transaction. An org mock does not check this: the code works in a scratch org and fails with `You have uncommitted work pending` against the real system. Test the order of DML and callouts in a sandbox.
:::

## Switch Scenarios

Move `asDefault()` to another org mock and deploy:

```apex
Callout.OrgMock().name('Found').statusCodeOk().body('{"id":1,"title":"Mocked post"}'),
Callout.OrgMock().name('Not found').statusCodeNotFound().body('{"error":"Not Found"}').asDefault(),
```

To call the real system from a scratch org, remove `asDefault()` from every org mock of the endpoint.

## Body

`body(Object body)` takes a `String`, sent as it is, or any other value, serialized with `JSON.serialize()`:

```apex
Callout.OrgMock().name('Created')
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
Callout.OrgMock().name('Timeout').throwsException(new CalloutException('Read timed out')).asDefault();
```

`Callout.send()` throws the exception to the caller. A `CalloutException` returns an empty response instead when the endpoint or its API [mutes exceptions](/guide/send#mute-exceptions).

## Methods

| Method                              | What it does                                               |
| ----------------------------------- | ---------------------------------------------------------- |
| `Callout.OrgMock()`                 | Creates an org mock with status `200` and no body.         |
| `name(String name)`                 | Names the scenario.                                        |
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
The caller sees the status code and headers of the org mock as if they came from the external system: below `400` through `httpResponse()` of the `Callout.Response`, `400` and above through `response()` of `Callout.ErrorResponseException`. See [Send & Response](/guide/send#the-response).
:::

## Unit Tests

Org mocks never answer in Apex tests, in any org. Tests mock the endpoint with `Callout.mock()`, which registers an [HTTP Mock Lib](https://httpmock.beyondthecloud.dev) mock for the endpoint's HTTP method and path:

```apex
@IsTest
private class FakeApiCalloutTest {
    @IsTest
    static void getPostReturnsThePost() {
        Callout.mock(FakeApiGetPost.class).body('{"id":1,"title":"Hello"}');

        Test.startTest();
        FakeApiGetPost.Response post = FakeApiCallout.getPost(1);
        Test.stopTest();

        Assert.areEqual('Hello', post.title, 'Title should come from the response body');
    }
}
```

`Callout.mock()` returns HTTP Mock Lib's builder. It shares its method names with org mocks, such as `body()`, `statusCodeNotFound()`, `header()` and `throwsException()`, and adds the rest of HTTP Mock Lib's options. With nothing chained, the mock answers `200` with `{}`.

```apex
Callout.mock(FakeApiGetPost.class).statusCodeNotFound().body('{"error":"Not Found"}');
Callout.mock(FakeApiGetPost.class).throwsException();
```

HTTP Mock Lib matches a request whose endpoint contains the mocked path. `Callout.mock()` mocks the path up to its first placeholder, so `FakeApiGetPost` (`/posts/{postId}`) is mocked as `/posts/` and matches `callout:FakeApi/posts/1`.

::: warning
Endpoints with the same HTTP method and path share one list of mocked responses. `FakeApiGetPosts` and `FakeApiSearchPosts` are both `GET /posts`, so when a test mocks both, each call gets the next response in the list, whichever endpoint sends it.
:::
